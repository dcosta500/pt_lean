import Law.Common

/-!
# Portaria 148/1984 (model EDP / municipal electricity distribution concession contract), batch 007

## Articles formalized
[anexo] art. 4 (public roads: 30-day prior request, emergency exception, pavement restoration, relocation of lines
without compensation, exclusion of large works), 9 (220/380 V ± 8 %, 50 Hz ± 1 %), 18 (60-day tacit favourable
opinion), 26 (rural electrification: conditions and the municipal contribution 25 % / 75 %), 28 (network extension:
6 consumers per hectometre, linear share 0 %–50 %), 32 (public lighting cost split 85 % / 15 % and its variants),
37 (service interruptions: Sundays, at most 18 a year, 5–15 h, 36-hour notice), 38 (grounds imputable to the consumer),
43 (penalties in kWh at the full-hours LV energy rate), 48 (one-year and three-month deadlines for the settlement of
accounts; reference date), 58 (90-day deadline for granting benefits to transferred workers).

## Modelling choices and readings
* Money in cents; rates in milli-percent (`Law.Rate`). Voltages in tenths of a volt, frequency in hundredths of a hertz,
  durations in minutes, network length in metres (1 hm = 100 m).
* Art. 4 n.º 2 and art. 37 n.º 4 count the notice backwards from the start of the works; "30 dias" are calendar days.
  Whether a case is an "avaria ou força maior" (art. 4) or a "trabalho inadiável por motivos de segurança" (art. 37 n.º 3),
  and whether notice was "possível" (art. 37 n.º 4), are `Bool` inputs.
* Art. 28 n.º 3: the share is read as a percentage of the cost of the extension, `50 % · (6 − d) / 6` with
  `d = consumers / hectometres`; computed exactly and floored to the cent only in `art28_payment` (the text gives no
  rounding).
* Art. 32: the split is computed for one item of cost, tagged by kind; the "excesso de custo" of n.º 3 is the difference
  between the cost of the chosen type and that of the standard type.
* Art. 37 n.º 6: in tourist zones the EDP may change the days and hours of n.º 2 after hearing the câmara; this is an
  input that switches off the Sunday / 5–15 h test (the 18-per-year ceiling is kept, n.º 6 only names "dias e horas").
* Art. 43 n.º 1 b): billed hours = full hours + 1 if the remaining fraction exceeds 15 minutes.
* Art. 48: months are added with day clamping (`addMonths`), a modelling choice.

## Findings
* Art. 26 n.º 1: the percentages cover "menos de 50 e mais de 25 habitantes" (25 %) and "menos de 25 habitantes" (75 %).
  A locality of exactly 25 inhabitants is in neither class, so the condition on which the EDP's obligation depends has no
  percentage (`art26_gap_at_25`).

## Notes (not findings)
* Art. 26 n.º 1 gives no percentage to localities of 50 or more inhabitants (`art26_none_from_50`).
  This is not a finding: the scale stops there, which may be a choice of the portaria. Art. 25 a)
  does not restrict rural works by size.
* Art. 28: the share is continuous at the threshold: at exactly 6 consumers per hm n.º 2 applies (EDP pays all) and the
  n.º 3 formula would also give 0 (`art28_continuous_at_6`); it never exceeds half the cost (`art28_share_le_half`) and
  falls as consumers increase (`art28_antitone_consumers`).
* Art. 43: an interruption of up to 15 minutes carries no penalty (`art43_short_interruption_free`); a day's alteration
  of characteristics (1000 kWh) equals four billed hours of interruption outside the sede (`art43_day_eq_four_hours`).
* Art. 9 n.º 2: tolerance bands are 202,4–237,6 V and 349,6–410,4 V (`art9_band_220`).
* Art. 4 n.º 2 has the typo "antecedências"; art. 48 is a template ("à data de ...") followed by the stray line "Apenas
  para os casos em que o serviço não esteja já a cargo da EDP" (a footnote of the model contract); neither changes a rule.
* Art. 38 n.º 2 (civil and criminal liability unaffected) has nothing to compute.

## Left out
Art. 4 n.os 1, 3 (term agreed case by case) and 8 (duty to hear the EDP); art. 9 n.º 1 (form of supply, refers to art. 420.º of
the safety regulation); art. 18 n.º 1 (duty to submit projects); art. 28 n.º 1 (route by agreement); art. 32 n.os 1 and 5
beyond the initiative tag; art. 37 n.os 1 and 5; art. 43 n.º 2 (payment on notice, municipal revenue).
-/

namespace Law.Acts.Portaria_148_1984.P007

open Law

/-! ## Art. 4 — use of public roads -/

/-- Source: Portaria 148/1984 [anexo] art. 4 n.º 2 (vigor 1984-05-31). Works on the public road need an authorization
request 30 days before the works start, except works due to breakdowns or force majeure (communicated as soon as
possible). -/
def art4_requestInTime (request worksStart : Date) (breakdownOrForceMajeure : Bool) : Bool :=
  breakdownOrForceMajeure || decide (request.addDays 30 ≤ worksStart)

/-- Who bears the cost of the works of relocating installations (art. 4 n.os 5 to 7). -/
inductive RelocationCost | edpNoCompensation | byPriorAgreement
  deriving DecidableEq, Repr

/-- Source: Portaria 148/1984 [anexo] art. 4 n.os 5, 6 e 7 (vigor 1984-05-31). Relocation of lines (n.º 5) or of LV
supports (n.º 6) for works of general public interest is done by the EDP without compensation, unless the works interfere
with large works (viaducts, metro, traffic signalling, water catchment), where the split is agreed beforehand (n.º 7). -/
def art4_relocationCost (largeWorks : Bool) : RelocationCost :=
  if largeWorks then .byPriorAgreement else .edpNoCompensation

/-- Source: Portaria 148/1984 [anexo] art. 4 n.os 5 e 6 (vigor 1984-05-31). The EDP must be warned (n.º 5) / the request
made (n.º 6) 30 days in advance. -/
def art4_relocationNoticeOk (notice worksStart : Date) : Bool :=
  decide (notice.addDays 30 ≤ worksStart)

/-- Source: Portaria 148/1984 [anexo] art. 4 n.º 4 (vigor 1984-05-31). If the EDP has not restored the pavement within
the agreed term, the câmara may do the work and bill the EDP. In a relocation under n.º 5 the restoration is on the
câmara alone. -/
def art4_camaraMayRestoreAndBill (agreedDeadline today : Date) (restored relocationUnderN5 : Bool) : Bool :=
  !relocationUnderN5 && !restored && decide (agreedDeadline < today)

/-! ## Art. 9 — technical characteristics -/

/-- Source: Portaria 148/1984 [anexo] art. 9 n.º 2 (vigor 1984-05-31). Voltage `v` (tenths of a volt) within
`nominal` ± 8 %; nominal 220 V or 380 V. -/
def art9_voltageOk (nominal v : Nat) : Bool :=
  (nominal == 2200 || nominal == 3800) && v * 100 ≥ nominal * 92 && v * 100 ≤ nominal * 108

/-- Source: Portaria 148/1984 [anexo] art. 9 n.º 3 (vigor 1984-05-31). Frequency (hundredths of Hz) within 50 Hz ± 1 %. -/
def art9_frequencyOk (f : Nat) : Bool := 4950 ≤ f && f ≤ 5050

theorem art9_band_220 :
    (∀ v, art9_voltageOk 2200 v = true ↔ 2024 ≤ v ∧ v ≤ 2376) ∧
    (∀ v, art9_voltageOk 3800 v = true ↔ 3496 ≤ v ∧ v ≤ 4104) := by
  refine ⟨fun v => ?_, fun v => ?_⟩ <;> simp [art9_voltageOk] <;> omega

/-! ## Art. 18 — opinions on projects -/

/-- Source: Portaria 148/1984 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The EDP's opinion is deemed favourable if not
given within 60 days, unless another legal term applies (`otherLegalTerm`). Returns whether a tacit favourable opinion
exists at `today`. -/
def art18_tacitFavourable (submitted today : Date) (opinionGiven : Bool) (otherLegalTerm : Option Nat) : Bool :=
  !opinionGiven && decide (submitted.addDays (otherLegalTerm.getD 60) < today)

/-! ## Art. 26 — rural electrification -/

/-- Source: Portaria 148/1984 [anexo] art. 26 n.º 1 a) b) (vigor 1900-01-01). Municipal contribution to first-
establishment costs, milli-percent; `none` where the text gives no percentage. -/
def art26_contribution (inhabitants : Nat) : Option Rate :=
  if 25 < inhabitants ∧ inhabitants < 50 then some 25000
  else if inhabitants < 25 then some 75000
  else none

/-- Source: Portaria 148/1984 [anexo] art. 26 n.º 1 (vigor 1900-01-01). The EDP must carry out rural works included in
the government-approved annual plan if the câmara (or an entity it names) contributes at least the percentage; with no
percentage the condition cannot be met. -/
def art26_edpBound (inPlan : Bool) (inhabitants : Nat) (contribution : Rate) : Bool :=
  inPlan && match art26_contribution inhabitants with
    | some p => decide (p ≤ contribution)
    | none => false

/-- Source: Portaria 148/1984 [anexo] art. 26 n.º 2 (vigor 1900-01-01). The câmara may require works earlier than the
plan if it bears the costs in full and in advance, except for a change of priority within the plan. -/
def art26_anticipationOk (priorityChangeWithinPlan paidFullyInAdvance : Bool) : Bool :=
  priorityChangeWithinPlan || paidFullyInAdvance

/-- Finding: with exactly 25 inhabitants there is no percentage, so the condition of the EDP's
obligation can never be met. -/
theorem art26_gap_at_25 : art26_contribution 25 = none ∧ ∀ c, art26_edpBound true 25 c = false := by
  refine ⟨by decide, fun c => ?_⟩; simp [art26_edpBound, art26_contribution]

/-- The scale of art. 26 n.º 1 stops at 50 inhabitants. Not a finding: it may be a choice of the
portaria. -/
theorem art26_none_from_50 (n : Nat) (h : 50 ≤ n) : art26_contribution n = none := by
  unfold art26_contribution
  rw [if_neg (by omega), if_neg (by omega)]

/-! ## Art. 28 — extension of existing networks -/

/-- Source: Portaria 148/1984 [anexo] art. 28 n.º 2 (vigor 1900-01-01). The EDP bears the whole cost if the average
number of consumers is at least 6 per hectometre of extension (`lengthM` metres). -/
def art28_edpPaysAll (consumers lengthM : Nat) : Bool := decide (6 * lengthM ≤ 100 * consumers)

/-- Source: Portaria 148/1984 [anexo] art. 28 n.º 3 (vigor 1900-01-01). Share payable by the interested parties, as the
exact fraction `num / den` of the cost: 50 % · (6 − d)/6, i.e. (6·L − 100·n) / (12·L); zero when n.º 2 applies. -/
def art28_share (consumers lengthM : Nat) : Nat × Nat :=
  if art28_edpPaysAll consumers lengthM then (0, 1)
  else (6 * lengthM - 100 * consumers, 12 * lengthM)

/-- Source: Portaria 148/1984 [anexo] art. 28 n.º 3 (vigor 1900-01-01). Amount due, floored to the cent. -/
def art28_payment (cost : Nat) (consumers lengthM : Nat) : Nat :=
  let s := art28_share consumers lengthM
  cost * s.1 / s.2

theorem art28_continuous_at_6 (L : Nat) (n : Nat) (h : 100 * n = 6 * L) :
    art28_edpPaysAll n L = true ∧ 6 * L - 100 * n = 0 := by
  simp [art28_edpPaysAll]; omega

theorem art28_share_le_half (n L : Nat) : 2 * (art28_share n L).1 ≤ (art28_share n L).2 := by
  unfold art28_share; split <;> simp <;> omega

theorem art28_antitone_consumers (cost n m L : Nat) (h : n ≤ m) :
    art28_payment cost m L ≤ art28_payment cost n L := by
  unfold art28_payment art28_share art28_edpPaysAll
  by_cases hm : 6 * L ≤ 100 * m <;> by_cases hn : 6 * L ≤ 100 * n <;> simp [hm, hn]
  · omega
  · apply Nat.div_le_div_right; apply Nat.mul_le_mul_left; omega

/-! ## Art. 32 — public lighting -/

/-- Initiative of public-lighting works (art. 32 n.os 2, 4, 5, 6). -/
inductive LightingWork | camaraNewOrExpansion | edpInitiative | camaraRemodelling
  deriving DecidableEq, Repr

/-- Items of cost in a lighting work. -/
inductive LightingItem
  | standardFixture            -- focos luminosos de tipo corrente
  | standardLamp               -- lâmpadas de tipo corrente
  | supportOnNetworkPole       -- suportes em apoios da rede
  | supportNotOnNetworkPole    -- suportes que não constituem apoios da rede
  | labourOnNetworkPole        -- instalação, ligação e desmontagem (em apoios da rede)
  | labourNotOnNetworkPole
  deriving DecidableEq, Repr

/-- Source: Portaria 148/1984 [anexo] art. 32 n.os 2, 3 e 6 (vigor 1992-02-15). EDP's share (milli-percent) of an item:
85 % for standard fixtures and lamps, supports on network poles and their labour in câmara-initiated new or expanded
networks; 0 % for supports not on network poles and their labour; 0 % in câmara-initiated remodelling (n.º 6). Source: Portaria 148/1984 [anexo] art. 32 n.º 4 (vigor 1992-02-15).
EDP-initiated works: the EDP bears all of the standard lamps and the labour (read as covering installation labour of
both pole kinds); the other items follow "o enquadramento estabelecido neste capítulo", not fixed here (`none`). -/
def art32_edpRate (w : LightingWork) (i : LightingItem) : Option Rate :=
  match w, i with
  | .camaraRemodelling, _ => some 0
  | .camaraNewOrExpansion, .supportNotOnNetworkPole => some 0
  | .camaraNewOrExpansion, .labourNotOnNetworkPole => some 0
  | .camaraNewOrExpansion, _ => some 85000
  | .edpInitiative, .standardLamp => some 100000
  | .edpInitiative, .labourOnNetworkPole => some 100000
  | .edpInitiative, .labourNotOnNetworkPole => some 100000
  | .edpInitiative, _ => none  -- "enquadramento estabelecido neste capítulo": not fixed here

/-- Source: Portaria 148/1984 [anexo] art. 32 n.º 3 (vigor 1992-02-15). With a non-standard type chosen by the câmara,
the EDP pays its rate on the standard-type cost only; the excess is the câmara's. Returns the EDP's charge in units of
10⁻⁵ cent. -/
def art32_edpChargeNonStandard (standardCost chosenCost : Cents) : Int :=
  scaled (min standardCost chosenCost) 85000

/-- The câmara's 15 % and the EDP's 85 % (art. 32 n.º 2) add up to the whole cost. -/
theorem art32_split_sums (c : Cents) : scaled c 85000 + scaled c 15000 = scaled c 100000 := by
  unfold scaled; omega

theorem art32_nonstandard_capped (s c : Cents) :
    art32_edpChargeNonStandard s c ≤ scaled s 85000 := by
  unfold art32_edpChargeNonStandard scaled; omega

/-! ## Art. 37 — interruptions for service reasons -/

/-- Source: Portaria 148/1984 [anexo] art. 37 n.os 2, 3 e 6 (vigor 1984-05-31). Interruption for connection, extension
or maintenance work: on a Sunday, between 5 h and 15 h, and at most 18 per year per consumer (`priorThisYear` already
made). In tourist zones (n.º 6) days and hours may be altered after hearing the câmara. Urgent safety work (n.º 3) is
always allowed. Hours are minutes since midnight. -/
def art37_serviceInterruptionOk (day : Date) (startMin endMin priorThisYear : Nat)
    (touristZoneAltered urgentSafety : Bool) : Bool :=
  urgentSafety ||
  ((touristZoneAltered || (day.weekday == 6 && 5 * 60 ≤ startMin && endMin ≤ 15 * 60 && startMin ≤ endMin))
    && priorThisYear < 18)

/-- Source: Portaria 148/1984 [anexo] art. 37 n.º 4 (vigor 1984-05-31). Notice at least 36 hours before, whenever
possible (`hoursBefore` = hours between the notice and the interruption). -/
def art37_noticeOk (hoursBefore : Nat) (possible : Bool) : Bool := !possible || 36 ≤ hoursBefore

theorem art37_nineteenth_refused (d : Date) (s e k : Nat) (t : Bool) (hk : 18 ≤ k) :
    art37_serviceInterruptionOk d s e k t false = false := by
  simp [art37_serviceInterruptionOk]; intro _; omega

/-! ## Art. 38 — grounds imputable to the consumer -/

/-- Facts of art. 38 n.º 1 a) to f). -/
structure ConsumerFacts where
  disturbanceOrSafetyBreach : Bool  -- a)
  meterUnreadable : Bool           -- b)
  refusedInspection : Bool          -- c) (between 10 h and 18 h)
  unpaid : Bool                     -- d)
  resupplyToThirdParties : Bool     -- e)
  fraudOrTampering : Bool           -- f)

/-- Source: Portaria 148/1984 [anexo] art. 38 n.º 1 (vigor 1900-01-01). The EDP may cut supply if any fact a)–f) occurs;
for c) only a refusal of an inspection scheduled between 10 h and 18 h counts (`inspectionHour`). -/
def art38_mayInterrupt (f : ConsumerFacts) (inspectionHour : Nat) : Bool :=
  f.disturbanceOrSafetyBreach || f.meterUnreadable ||
  (f.refusedInspection && 10 ≤ inspectionHour && inspectionHour ≤ 18) ||
  f.unpaid || f.resupplyToThirdParties || f.fraudOrTampering

/-! ## Art. 43 — penalties -/

/-- Source: Portaria 148/1984 [anexo] art. 43 n.º 1 a) (vigor 1984-05-31). Fine for altering the characteristics of
art. 9 for more than 15 consecutive minutes: 1000 kWh at the full-hours LV energy rate (`rate`, cents per kWh) per day
with an alteration (`days` counts only such days). -/
def art43_alterationFine (rate : Cents) (days : Nat) : Cents := 1000 * rate * days

/-- Source: Portaria 148/1984 [anexo] art. 43 n.º 1 a) (vigor 1984-05-31). A day counts if the alteration lasted more
than 15 consecutive minutes. -/
def art43_dayCounts (longestConsecutiveMin : Nat) : Bool := 15 < longestConsecutiveMin

/-- Source: Portaria 148/1984 [anexo] art. 43 n.º 1 b) (vigor 1984-05-31). Billed hours: each hour, or fraction over
15 minutes. -/
def art43_billedHours (minutes : Nat) : Nat := minutes / 60 + (if 15 < minutes % 60 then 1 else 0)

/-- Source: Portaria 148/1984 [anexo] art. 43 n.º 1 b) (vigor 1984-05-31). Fine for an interruption not covered by
art. 37 or 41: 250 kWh (500 kWh in the sede do concelho) per billed hour and per supplying transformer station. -/
def art43_interruptionFine (rate : Cents) (minutes stations : Nat) (excused sede : Bool) : Cents :=
  if excused then 0 else (if sede then 500 else 250) * rate * art43_billedHours minutes * stations

theorem art43_short_interruption_free (r : Cents) (m k : Nat) (e s : Bool) (h : m ≤ 15) :
    art43_interruptionFine r m k e s = 0 := by
  have : art43_billedHours m = 0 := by
    unfold art43_billedHours; rw [if_neg (by omega)]; omega
  simp [art43_interruptionFine, this]

theorem art43_billedHours_mono (a b : Nat) (h : a ≤ b) : art43_billedHours a ≤ art43_billedHours b := by
  unfold art43_billedHours; split <;> split <;> omega

theorem art43_day_eq_four_hours (r : Cents) :
    art43_alterationFine r 1 = art43_interruptionFine r 240 1 false false := by
  simp [art43_alterationFine, art43_interruptionFine, art43_billedHours]
  rw [Int.mul_comm 1000 r, Int.mul_comm 250 r, Int.mul_assoc]; rfl

/-! ## Art. 48 — settlement of accounts -/

/-- Add `k` months, clamping the day to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 148/1984 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Reference date of the balance: the integration
date for cases after 30 June 1976; 1 September 1982 where the câmara had granted distribution to a company nationalised
on 16 April 1975. -/
def art48_referenceDate (integration : Date) (grantedToNationalised : Bool) : Option Date :=
  if grantedToNationalised then some ⟨1982, 9, 1⟩
  else if decide ((⟨1976, 6, 30⟩ : Date) < integration) then some integration
  else none

/-- Source: Portaria 148/1984 [anexo] art. 48 n.º 1 (vigor 1900-01-01). The balance is determined at the latest one year
after signature of the contract. -/
def art48_balanceDeadline (signature : Date) : Date := addMonths signature 12

/-- Source: Portaria 148/1984 [anexo] art. 48 n.º 2 (vigor 1900-01-01). The form of settlement is agreed at the latest
three months after the balance is determined. -/
def art48_settlementDeadline (balanceDetermined : Date) : Date := addMonths balanceDetermined 3

/-! ## Art. 58 — transferred workers -/

/-- Source: Portaria 148/1984 [anexo] art. 58 (vigor 1900-01-01). Benefits generalised in the EDP must be granted to
transferred workers from a date no later than 90 days after the start of the concession. -/
def art58_benefitsDateOk (concessionStart benefitsFrom : Date) : Bool :=
  decide (benefitsFrom ≤ concessionStart.addDays 90)

end Law.Acts.Portaria_148_1984.P007
