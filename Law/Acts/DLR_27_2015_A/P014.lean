import Law.Common

/-!
# DLR 27/2015/A (Azores public contracts), batch 014: extra services, release and reduction of the caução,
paper procedures, statistics and regulation deadlines

## Articles formalized
* art. 79 (serviços a mais): the three cumulative conditions of n.º 1, the exclusion of errors and omissions (n.º 3),
  the cumulative 20 % ceiling (n.º 2), the fallback to a new contract (n.º 4) and the ban in the partnership for
  innovation (n.º 5).
* art. 81 (when the caução is released): mandatory full release within 30 days (n.º 1), optional release after one year
  from completion or provisional reception (n.º 2), conditioned on there being no outstanding defects unless the
  contracting entity waives minor ones (n.º 3).
* art. 82 (release procedure): request window (n.º 1), 30 working days to decide (n.º 2), inspection or other checks
  (n.º 3), 5 working days written notice and inspection in the contractor's unjustified absence (n.º 4).
* art. 90 (transitional reduction of the caução to 2 % of the contract price).
* art. 93 (copies of the procedure documents in paper procedures: 5 days, extension of at least the delay).
* art. 94 (public act: next working day, up to 5 days later for a justified reason, not in ajuste direto; who may
  attend and who may intervene).
* art. 99 n.º 2 (statistical data due by 1 March of each year).
* art. 101 (regulation within 60 days of entry into force; 90 days for the labels decree of art. 32 n.º 1).

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`), compared exactly (no rounding).
* Calendar periods use `Date.toDays`; periods "em dias úteis" take the number of working days elapsed as an input (no
  holiday calendar). Art. 93 n.º 1 "cinco dias" and art. 94 n.º 2 "cinco dias subsequentes" are taken as a count of days
  given as input, since the act does not say here whether they are working days.
* Art. 81 n.º 2 "decorrido o prazo de um ano" is read as reached on the anniversary date (`Date` order is by key, so a
  29 February start is reached on 1 March of a non-leap year, the key of 29 February being above 28 February).
* Art. 82 n.º 4 says nothing about a justified absence at the inspection; `inspectionGoesAhead` returns `none` there.
* Art. 79 n.º 3: errors and omissions are "não são considerados serviços a mais", so they leave the article altogether
  (route `notExtraService`); n.º 4's new-contract route applies only to the failure of an n.º 1 or n.º 2 condition.
* Art. 87 and art. 86 are triaged (organisational).

## Notes (not findings)
* Art. 79 n.º 5 justifies the ban "Nos termos do disposto no n.º 5 do artigo 22.º", but art. 22 n.º 5 (read in the DB)
  only requires that the innovation objectives be reachable without exceeding the base price; it does not itself
  mention extra services. Art. 79 n.º 5 states the ban in its own words, so the cross-reference changes nothing.
* Art. 82 n.º 1 lets the request be filed up to 30 days before the one-year term, while art. 81 n.º 2 allows the release
  only once the term is reached (`early_request_not_grantable_yet`); the early filing just gives the 30 working days of
  n.º 2 a head start. Harmless.
* Art. 90 n.º 1: "pode ser reduzida para 2 %" is read as a ceiling on the caução after reduction; a caução already at or
  below 2 % stays unchanged (`reducedCaucao_le`).

## Left out
* The content of the statistical model (art. 99 n.º 2 is a despacho), the duty to register requesters (art. 93 n.º 2),
  the notification of a changed public-act date (art. 94 n.º 3) and the right to examine documents (art. 94 n.º 5,
  which points to art. 95).
-/

namespace Law.Acts.DLR_27_2015_A.P014

open Law

/-! ## Art. 79 — serviços a mais -/

/-- Facts about a proposed extra service. -/
structure ExtraServiceFacts where
  /-- species or quantity not foreseen in the contract -/
  notInContract : Bool
  /-- became necessary following an unforeseen circumstance (n.º 1 a)) -/
  unforeseenNecessity : Bool
  /-- cannot be technically or economically separated without serious inconvenience (n.º 1 b)) -/
  inseparable : Bool
  /-- needed to make good errors or omissions, whoever is responsible (n.º 3) -/
  forErrorsOmissions : Bool
  /-- the contract came from a partnership-for-innovation procedure (n.º 5) -/
  innovationPartnership : Bool
  deriving Repr

/-- Source: DLR 27/2015/A [corpo] art. 79 n.º 1 (vigor 1900-01-01). The definition of serviços a mais: not foreseen,
made necessary by an unforeseen circumstance and inseparable; n.º 3 removes errors and omissions. -/
def isExtraService (f : ExtraServiceFacts) : Bool :=
  f.notInContract && f.unforeseenNecessity && f.inseparable && !f.forErrorsOmissions

/-- Source: DLR 27/2015/A [corpo] art. 79 n.º 2 (vigor 1900-01-01). «não excede 20 % do preço contratual inicial»:
this order plus all earlier extra services, compared with 20 % of the initial price (exact, `Rate` 20000). -/
def withinExtraCap (initialPrice previousExtras price : Cents) : Bool :=
  decide ((previousExtras + price) * 100000 ≤ scaled initialPrice 20000)

/-- What may happen to a proposed extra service. -/
inductive ExtraRoute
  | orderAsExtra      -- may be ordered under the existing contract
  | newContract       -- n.º 4: a new contract after a CCP procedure
  | notAdmitted       -- n.º 5: partnership for innovation
  | notExtraService   -- n.º 3: errors and omissions, outside the article
  deriving DecidableEq, Repr

/-- Source: DLR 27/2015/A [corpo] art. 79 n.º 1–5 (vigor 1900-01-01). Routing: errors/omissions are not extra services
(n.º 3); in a partnership for innovation none are admitted (n.º 5); otherwise ordered when n.º 1 and n.º 2 hold, a new
contract when any of them fails (n.º 4). -/
def extraRoute (f : ExtraServiceFacts) (initialPrice previousExtras price : Cents) : ExtraRoute :=
  if f.forErrorsOmissions then .notExtraService
  else if f.innovationPartnership then .notAdmitted
  else if isExtraService f && withinExtraCap initialPrice previousExtras price then .orderAsExtra
  else .newContract

/-- Ordering extra services one after another, each checked against the cumulative sum of the earlier ones. -/
def allOrdersPass (initialPrice : Cents) : Cents → List Cents → Bool
  | _, [] => true
  | prev, p :: ps => withinExtraCap initialPrice prev p && allOrdersPass initialPrice (prev + p) ps

/-- Sum of a list of order prices. -/
def sumOrders : List Cents → Cents
  | [] => 0
  | p :: ps => p + sumOrders ps

/-- The cumulative test of n.º 2 cannot be beaten by splitting: if every successive order passes, all of them together
stay within 20 % of the initial price. -/
theorem split_orders_stay_under_cap (P prev : Cents) (ps : List Cents) (hprev : prev * 100000 ≤ P * 20000)
    (h : allOrdersPass P prev ps = true) : (prev + sumOrders ps) * 100000 ≤ P * 20000 := by
  induction ps generalizing prev with
  | nil => simpa [sumOrders] using hprev
  | cons p ps ih =>
    simp only [allOrdersPass, withinExtraCap, scaled, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih (prev + p) h.1 h.2
    simp only [sumOrders]
    rw [← Int.add_assoc]; exact this

/-- An extra service is never ordered under the contract in a partnership for innovation, nor for errors/omissions. -/
theorem no_extra_in_partnership_or_errors (f : ExtraServiceFacts) (P q p : Cents)
    (h : f.innovationPartnership = true ∨ f.forErrorsOmissions = true) :
    extraRoute f P q p ≠ .orderAsExtra := by
  unfold extraRoute
  rcases h with h | h
  · split <;> simp_all
  · simp [h]

/-! ## Art. 81 — when the caução is released -/

/-- Source: DLR 27/2015/A [corpo] art. 81 n.º 1 (vigor 1900-01-01). No defect-correction obligations: the full
release must be promoted within thirty days after the contractor has fulfilled all obligations. -/
def mandatoryReleaseOnTime (fulfilled released : Date) : Bool :=
  decide (fulfilled.toDays ≤ released.toDays ∧ released.toDays ≤ fulfilled.toDays + 30)

/-- Source: DLR 27/2015/A [corpo] art. 81 n.º 2 (vigor 1900-01-01). The start of the one-year period: provisional
reception for public works contracts, full completion of the contract otherwise. -/
def releaseStart (publicWorks : Bool) (completion provisionalReception : Date) : Date :=
  if publicWorks then provisionalReception else completion

/-- Source: DLR 27/2015/A [corpo] art. 81 n.º 2 (vigor 1900-01-01). «decorrido o prazo de um ano»: the anniversary. -/
def oneYearTerm (start : Date) : Date := ⟨start.y + 1, start.m, start.d⟩

/-- Source: DLR 27/2015/A [corpo] art. 81 n.º 2 e 3 (vigor 1900-01-01). With defect-correction obligations the
contracting entity may authorise full release once a year has run, provided no defect is outstanding, unless it decides
the uncorrected defects are minor and do not justify withholding (`waiveMinorDefects`, a judgment). -/
def mayAuthoriseRelease (start today : Date) (outstandingDefects waiveMinorDefects : Bool) : Bool :=
  decide (oneYearTerm start ≤ today) && (!outstandingDefects || waiveMinorDefects)

/-! ## Art. 82 — release procedure -/

/-- Source: DLR 27/2015/A [corpo] art. 82 n.º 1 (vigor 1900-01-01). The written request is timely in the thirty days
immediately before the one-year term of art. 81 n.º 2 or at any moment after it. -/
def requestTimely (start request : Date) : Bool :=
  decide ((oneYearTerm start).toDays ≤ request.toDays + 30)

/-- Source: DLR 27/2015/A [corpo] art. 82 n.º 2 (vigor 1900-01-01). Decision within thirty working days from receipt
(working days elapsed given as input). -/
def decisionOnTime (workingDaysSinceReceipt : Nat) : Bool := decide (workingDaysSinceReceipt ≤ 30)

/-- The check the contracting entity must carry out. -/
inductive ReleaseCheck | inspection | adequateDiligences
  deriving DecidableEq, Repr

/-- Source: DLR 27/2015/A [corpo] art. 82 n.º 3 a) e b) (vigor 1900-01-01). An inspection (vistoria) for public works,
adequate diligences for other contracts. -/
def releaseCheck (publicWorks : Bool) : ReleaseCheck :=
  if publicWorks then .inspection else .adequateDiligences

/-- Source: DLR 27/2015/A [corpo] art. 82 n.º 4 (vigor 1900-01-01). The contractor must be summoned in writing at least
five working days ahead. -/
def summonsValid (written : Bool) (workingDaysNotice : Nat) : Bool := written && decide (5 ≤ workingDaysNotice)

/-- Source: DLR 27/2015/A [corpo] art. 82 n.º 4 (vigor 1900-01-01). With a valid summons the inspection takes place,
with the contractor if he attends, without him if he neither attends nor justifies his absence; a justified absence is
not settled by the text (`none`). -/
def inspectionGoesAhead (written : Bool) (workingDaysNotice : Nat) (attends justified : Bool) : Option Bool :=
  if !summonsValid written workingDaysNotice then some false
  else if attends then some true
  else if justified then none
  else some true

/-- A request filed early in the window of art. 82 n.º 1 cannot yet be granted under art. 81 n.º 2. -/
theorem early_request_not_grantable_yet (start req : Date) (d w : Bool)
    (h : req < oneYearTerm start) : mayAuthoriseRelease start req d w = false := by
  unfold mayAuthoriseRelease
  have : ¬ (oneYearTerm start ≤ req) := by
    show ¬ ((oneYearTerm start).key ≤ req.key)
    have : req.key < (oneYearTerm start).key := h
    omega
  simp [this]

/-! ## Art. 90 — transitional reduction of the caução to 2 % -/

/-- Contract kinds covered by art. 90 (n.º 2 adds public works subcontracts). -/
inductive Kind90 | works | goods | services | worksSubcontract | other
  deriving DecidableEq, Repr

/-- Source: DLR 27/2015/A [corpo] art. 90 n.º 1 e 2 (vigor 1900-01-01). Reduction is possible for contracts of the
listed kinds in execution at the entry into force, after provisional reception or the start of the guarantee period,
on the contractor's request, when nothing allows or will foreseeably allow the caução to be executed. -/
def reductionAllowed (k : Kind90) (inExecutionAtEntry receptionOrGuarantee requested executionRisk : Bool) : Bool :=
  k != .other && inExecutionAtEntry && receptionOrGuarantee && requested && !executionRisk

/-- Source: DLR 27/2015/A [corpo] art. 90 n.º 1 (vigor 1900-01-01). The caução after reduction, in units of 10⁻⁵ cent:
2 % of the contract price (`Rate` 2000), or the current value if already lower. -/
def reducedCaucao (current price : Cents) : Int :=
  min (current * 100000) (scaled price 2000)

theorem reducedCaucao_le (current price : Cents) :
    reducedCaucao current price ≤ current * 100000 ∧ reducedCaucao current price ≤ price * 2000 := by
  unfold reducedCaucao scaled; omega

/-! ## Art. 93 — copies of the procedure documents -/

/-- Source: DLR 27/2015/A [corpo] art. 93 n.º 1 (vigor 1900-01-01). In paper procedures (art. 92), copies requested
and paid at reproduction cost must be delivered within five days from receipt of the request. -/
def copiesOnTime (daysToDelivery : Nat) : Bool := decide (daysToDelivery ≤ 5)

/-- Source: DLR 27/2015/A [corpo] art. 93 n.º 3 (vigor 1900-01-01). On the requester's demand, the deadline for
proposals is extended by at least the delay. -/
def minExtension (daysToDelivery : Nat) : Nat := daysToDelivery - 5

theorem extension_iff_late (n : Nat) : 0 < minExtension n ↔ copiesOnTime n = false := by
  unfold minExtension copiesOnTime; simp; omega

/-! ## Art. 94 — public act -/

/-- Source: DLR 27/2015/A [corpo] art. 94 n.º 1 (vigor 1900-01-01). A public act is held when the documents are
submitted on paper, in every procedure except ajuste direto. -/
def publicActRequired (paper ajusteDireto : Bool) : Bool := paper && !ajusteDireto

/-- Source: DLR 27/2015/A [corpo] art. 94 n.º 1 e 2 (vigor 1900-01-01). `delay` = days after the working day following
the end of the submission period: 0 by default, 1 to 5 for a justified reason fixed by the competent organ. -/
def publicActDateValid (delay : Nat) (justifiedReason : Bool) : Bool :=
  delay == 0 || (justifiedReason && decide (delay ≤ 5))

/-- Persons at the public act. -/
inductive Attendee | bidder | accreditedRepresentative | uncredentialedRepresentative | publicMember
  deriving DecidableEq, Repr

/-- Source: DLR 27/2015/A [corpo] art. 94 n.º 4 (vigor 1900-01-01). Anyone may attend; only bidders/candidates and
their duly accredited representatives may intervene. -/
def mayIntervene : Attendee → Bool
  | .bidder | .accreditedRepresentative => true
  | _ => false

/-! ## Art. 99 and art. 101 — deadlines -/

/-- Source: DLR 27/2015/A [corpo] art. 99 n.º 2 (vigor 1900-01-01). Statistical data reach the regional department by
1 March of each year. -/
def statisticsOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 3, 1⟩)

/-- Source: DLR 27/2015/A [corpo] art. 101 n.º 1 e 2 (vigor 1900-01-01). The regulation is approved within sixty days
of the entry into force (a parameter); the labels decree of art. 32 n.º 1 within ninety. -/
def regulationDeadlineDays (labelsDecree : Bool) : Nat := if labelsDecree then 90 else 60

def regulationOnTime (entry approved : Date) (labelsDecree : Bool) : Bool :=
  decide (approved.toDays ≤ entry.toDays + regulationDeadlineDays labelsDecree)

/-- Anything on time under the general 60-day deadline is on time for the labels decree too. -/
theorem labels_deadline_longer (entry approved : Date)
    (h : regulationOnTime entry approved false = true) : regulationOnTime entry approved true = true := by
  unfold regulationOnTime regulationDeadlineDays at *
  simp at *; omega

end Law.Acts.DLR_27_2015_A.P014
