import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 75-B/2020 (Orçamento do Estado para 2021), batch 049

## Articles formalized
Art. 420 (payment in instalments of overdue social-security contributions: who may request, outside tax enforcement,
access to the art. 190 n.º 7 CRCSPSS regime with dispensation of n.os 2-4, 30-day response, tacit approval).
Art. 444 (the start of effects of art. 13 n.º 2 of DL 137/2014, set by its art. 86, is postponed to
1 January 2022).

## Modelling choices and readings
* Art. 420 n.º 1 requires that the voluntary payment period has expired and that the contribuinte requests it; n.º 2
  removes any requirement that the debt be in processo de execução fiscal. Both are Bool inputs.
* Art. 420 n.º 3 lets the requester use art. 190 n.º 7 of the Código dos Regimes Contributivos (Lei 110/2009 [anexo],
  read from the DB, vigor 2019-10-01) and dispenses with its n.os 2, 3 and 4. The art. 190 n.º 7 cases (a: debt for
  limited periods and not participated for execução fiscal; b: annual-assessment contribution and inability to pay at
  once) are encoded locally. The art. 190 n.º 2 requirements (indispensable for economic viability, one of the
  situations a)-d)) and n.º 4 (individual cannot pay at once) are inputs that the n.º 3 route ignores
  (`art420_route_ignores_art190_n2_n4`).
* Art. 420 n.os 4-5: the article does not say how the 30 days are counted. Lei 110/2009 art. 3
  applies «a) Quanto à relação jurídica contributiva, a Lei Geral Tributária» and «c) Quanto à
  matéria procedimental, o Código do Procedimento Administrativo». Answering a request is read as
  procedure: working days (CPA art. 87, `fimDiasUteis`), in the national calendar. The other
  reading: consecutive days, by the Lei Geral Tributária, as for the AT debts of art. 419.
  A response on the last day is in time. Until that day has passed the request is pending; then,
  with no answer, it is approved, and a later answer does not undo it.
* The approval decision itself (granted or refused) when answered in time is an input: the article does not state
  grounds for refusal (left to the portaria of n.º 7).
* Note (not a finding): art. 190 n.º 7 a) requires the debt not to have been participated for execução fiscal, while
  art. 420 n.º 2 only says the request "pode" be made outside enforcement; it does not extend the n.º 7 route to debts
  already in enforcement, and n.º 6 preserves the enforcement rules. The n.º 3 route is therefore modelled as
  available only in the n.º 7 cases.
* Art. 444: art. 86 of DL 137/2014 says "produz efeitos a partir de 1 de janeiro de 2016", so to
  extend that "produção de efeitos" to 1 January 2022 is to postpone its start, and not to end it.
  The budget for 2020 had put it on 1 January 2021 (Lei 2/2020, art. 429), and later budgets
  postponed it again (Lei 12/2022, art. 337, to 2023; Lei 24-D/2022, art. 283, to 2024).

## Findings
None.

## Left out
* Art. 420 n.º 6 (enforcement rules unaffected) and n.º 7 (portaria) have no decidable content.
-/

namespace Law.Acts.Lei_75_B_2020.P049
open Law (Date)
open Law.Prazos (fimDiasUteis)

/-- Source: Lei 110/2009 [anexo] art. 190 n.º 7 (vigor 2019-10-01). Cases in which the ISS may conclude a voluntary
debt-regularisation agreement. -/
structure Art190N7Case where
  /-- a) debt refers to limited periods -/
  limitedPeriods : Bool
  /-- a) debt has been participated for execução fiscal -/
  participatedForEnforcement : Bool
  /-- b) annual-assessment contribution -/
  annualAssessment : Bool
  /-- b) contributor's economic situation prevents paying at once -/
  cannotPayAtOnce : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 110/2009 [anexo] art. 190 n.º 7 (vigor 2019-10-01). Whether one of the cases a) or b) applies. -/
def art190N7Applies (c : Art190N7Case) : Bool :=
  (c.limitedPeriods && !c.participatedForEnforcement) || (c.annualAssessment && c.cannotPayAtOnce)

/-- Requirements of art. 190 n.os 2 and 4 CRCSPSS, which art. 420 n.º 3 dispenses. -/
structure Art190N2N4 where
  /-- n.º 2: instalments indispensable for the contributor's economic viability -/
  indispensableForViability : Bool
  /-- n.º 2 a)-d): insolvency/recovery/PER, extrajudicial conciliation, consolidation contract, MBO -/
  inSpecialSituation : Bool
  /-- n.º 4: individual unable to pay the debt at once -/
  individualCannotPayAtOnce : Bool
  deriving DecidableEq, Repr

/-- Facts of an instalment request under art. 420. -/
structure Request where
  /-- n.º 1: voluntary payment period of the contributions has expired -/
  voluntaryPeriodExpired : Bool
  /-- n.º 1: requested by the contribuinte -/
  requestedByContributor : Bool
  /-- n.º 2: debt is in processo de execução fiscal (irrelevant to admissibility) -/
  inEnforcement : Bool
  /-- n.º 4: the date of the request -/
  requested : Date
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 420 n.º 1 (vigor 1900-01-01). Instalment request is admissible: overdue
contributions and request by the contribuinte.
Source: Lei 75-B/2020 [decreto] art. 420 n.º 2 (vigor 1900-01-01). Admissible whether or not the debt is in execução
fiscal (the `inEnforcement` field is not consulted). -/
def admissible (r : Request) : Bool :=
  r.voluntaryPeriodExpired && r.requestedByContributor

/-- Source: Lei 75-B/2020 [decreto] art. 420 n.º 3 (vigor 1900-01-01). The contributor may use art. 190 n.º 7
CRCSPSS, dispensed from n.os 2, 3 and 4: only admissibility and an n.º 7 case are required. -/
def art190Route (r : Request) (c : Art190N7Case) (_req : Art190N2N4) : Bool :=
  admissible r && art190N7Applies c

/-- Source: Lei 75-B/2020 [decreto] art. 420 n.º 4 (vigor 1900-01-01). Response period of social
security, days. -/
def responseDays : Nat := 30

/-- Last day to answer: the 30th working day after the request, the answer being a matter of
procedure (Lei 110/2009 art. 3 c): Código do Procedimento Administrativo).

Source: Lei 75-B/2020 [decreto] art. 420 n.º 4 (vigor 1900-01-01). -/
def responseDeadline (requested : Date) : Date := fimDiasUteis requested responseDays

/-- Outcome of an instalment request. -/
inductive Outcome where
  | inadmissible
  | pending
  | granted
  | refused
  | tacitlyGranted
  deriving DecidableEq, Repr

/-- The outcome on `today`. `answer = some (granted?, date)` is the express answer. Only an answer
of a date up to `today` and within the period counts; tacit approval arises after the last day, and
a later answer does not undo it.

Source: Lei 75-B/2020 [decreto] art. 420 n.º 4, n.º 5 (vigor 1900-01-01). -/
def outcome (r : Request) (answer : Option (Bool × Date)) (today : Date) : Outcome :=
  if !admissible r then .inadmissible
  else match answer.filter (fun a =>
      decide (a.2 ≤ responseDeadline r.requested) && decide (a.2 ≤ today)) with
    | some (g, _) => if g then .granted else .refused
    | none => if responseDeadline r.requested < today then .tacitlyGranted else .pending

/-- Request of 1 March 2021: the last day is 13 April (2 April is Good Friday). -/
example :
    let r : Request := ⟨true, true, false, ⟨2021, 3, 1⟩⟩
    [⟨2021, 3, 1⟩, ⟨2021, 4, 13⟩, ⟨2021, 4, 14⟩].map (outcome r none) =
      [.pending, .pending, .tacitlyGranted] ∧
    outcome r (some (false, ⟨2021, 4, 13⟩)) ⟨2021, 4, 20⟩ = .refused ∧
    outcome r (some (false, ⟨2021, 4, 14⟩)) ⟨2021, 4, 20⟩ = .tacitlyGranted := by
  decide +kernel

/-- Admissibility never depends on whether the debt is in execução fiscal (n.º 2). -/
theorem art420_enforcement_irrelevant (r : Request) (b : Bool) :
    admissible { r with inEnforcement := b } = admissible r := rfl

/-- The n.º 3 route does not depend on the art. 190 n.os 2 and 4 requirements. -/
theorem art420_route_ignores_art190_n2_n4 (r : Request) (c : Art190N7Case) (q q' : Art190N2N4) :
    art190Route r c q = art190Route r c q' := rfl

/-- Case a) of art. 190 n.º 7 is closed to debts already participated for enforcement, so a debt in enforcement
can use the n.º 3 route only through case b). -/
theorem art190Route_participated_needs_case_b (r : Request) (c : Art190N7Case) (q : Art190N2N4)
    (h : c.participatedForEnforcement = true) (hr : art190Route r c q = true) :
    c.annualAssessment = true ∧ c.cannotPayAtOnce = true := by
  cases r; cases c; simp_all [art190Route, art190N7Applies, admissible]

/-- Tacit approval exists only after the last day of the period. -/
theorem tacit_only_after_deadline (r : Request) (a : Option (Bool × Date)) (today : Date)
    (h : outcome r a today = .tacitlyGranted) : responseDeadline r.requested < today := by
  unfold outcome at h
  split at h
  · cases h
  · split at h
    · split at h <;> cases h
    · split at h
      · assumption
      · cases h

/-- A refusal after the last day has no effect once that day has passed. -/
theorem late_refusal_is_tacit_grant (r : Request) (answered today : Date)
    (ha : admissible r = true) (hl : responseDeadline r.requested < answered)
    (ht : responseDeadline r.requested < today) :
    outcome r (some (false, answered)) today = .tacitlyGranted := by
  have : ¬ answered ≤ responseDeadline r.requested := by
    intro h
    have h1 : answered.key ≤ (responseDeadline r.requested).key := h
    have h2 : (responseDeadline r.requested).key < answered.key := hl
    omega
  simp [outcome, ha, Option.filter, this, ht]

/-- A request is refused only by an answer of a date within the period. -/
theorem refused_only_in_time (r : Request) (a : Option (Bool × Date)) (today : Date)
    (h : outcome r a today = .refused) :
    ∃ d, d ≤ responseDeadline r.requested ∧ d ≤ today ∧ a = some (false, d) := by
  unfold outcome at h
  split at h
  · cases h
  cases a with
  | none =>
    simp only [Option.filter] at h
    split at h <;> cases h
  | some p =>
    obtain ⟨g, d⟩ := p
    by_cases hd : d ≤ responseDeadline r.requested ∧ d ≤ today
    · refine ⟨d, hd.1, hd.2, ?_⟩
      cases g
      · rfl
      · simp [Option.filter, hd.1, hd.2] at h
    · simp [Option.filter, hd] at h
      split at h <;> cases h

/-! ### Art. 444 -/

/-- First day of the effects of art. 13 n.º 2 of DL 137/2014, which its art. 86 had set for 1
January 2016. Source: Lei 75-B/2020 [decreto] art. 444 (vigor 1900-01-01).
Source: DL 137/2014 [corpo] art. 86 (vigor 1900-01-01). -/
def effectsFrom : Date := ⟨2022, 1, 1⟩

/-- Art. 13 n.º 2 of DL 137/2014 produces effects on `d`.
Source: Lei 75-B/2020 [decreto] art. 444 (vigor 1900-01-01). -/
def art13n2Effective (d : Date) : Bool := decide (effectsFrom ≤ d)

example : [⟨2021, 6, 1⟩, ⟨2021, 12, 31⟩, ⟨2022, 1, 1⟩].map art13n2Effective =
    [false, false, true] := by decide

end Law.Acts.Lei_75_B_2020.P049
