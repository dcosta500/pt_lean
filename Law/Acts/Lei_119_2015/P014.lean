import Law.Common
import Law.Prazos.Counting

/-!
# Lei 119/2015 (Código Cooperativo), batch 014: arts. 91, 109, 112, 113, 116, 121

## Articles formalized
* art. 91 — títulos de investimento: fixed part of the n.º 2 a) remuneration, convertibility condition
  (n.º 2 d)), redemption of n.º 2 a) titles (n.º 3), subscription and preference (n.º 4), acquisition of
  own titles (n.º 5).
* art. 109 — fusão: two-thirds majority (n.º 4) and the judicial fusion by incorporation on request of a
  higher-grade cooperative (n.º 5).
* art. 112 — causes of dissolution (n.º 1) and how each operates (n.º 2 immediate, n.º 3 administrative
  procedure on request, n.º 4 administrative procedure ex officio).
* art. 113 — which liquidation regime applies to each cause (n.os 2–6), ex officio liquidation (n.º 4),
  five-year retention of books (n.º 8).
* art. 116 — documents to send to CEJURE within 30 days of the respective trigger.
* art. 121 — coima frames (n.º 1: € 250–25 000 for art. 15 n.º 2; n.º 2: € 250–2 500 for art. 116) and the
  40 % / 60 % split of the proceeds (n.º 4).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`).
* "superior a 12 meses" (109 n.º 5 a)) and "há mais de doze meses" (112 n.º 1 d)) run from the day
  the situation began to the day of assessment, date to date (DL 47344/1966 [anexo] art. 279 c)).
* Art. 112 n.º 1 a) bundles three different causes; n.os 2 and 3 treat them differently, so they are three
  constructors (`exhaustion`, `impossibility`, `mismatch`).
* "dois terços dos votos dos cooperadores presentes ou representados" (109 n.º 4) is read as
  `3 * favour ≥ 2 * votes present or represented`; votes, not heads (plural voting may apply).
* The 30-day periods of art. 116 are counted as consecutive calendar days from the trigger date; the article
  says nothing about suspension, so another counting rule would only change `deadline116`.
* Judgment-laden facts (whether a reduction of members is "temporária ou ocasional", whether activities
  are "alheias ao objeto", the variable part of the remuneration) are `Bool`/parameter inputs.
* Art. 112 n.º 3 is "sem prejuízo do disposto no n.º 2 do artigo 118.º"; that number (read from the DB) lets
  CEJURE request the administrative procedure for the mismatch cause, so CEJURE is added as initiator
  only for that cause.

## Findings
None.

## Notes (not findings)
* Art. 112 n.os 2–4 say nothing about g) and h): there the dissolution is itself the final court decision,
  so they are modelled as `byJudgment`; `mode_total` shows every cause gets exactly one mode.
* Art. 113 n.º 3 sends dissolution by fusão/cisão integral (112 n.º 1 e)) to administrative liquidation,
  while art. 109 n.os 2–3 transfer all rights and obligations of the merged cooperatives to the resulting
  one, so that liquidation has nothing left to liquidate. Harmless drafting overlap.
* Dissolution by assembly decision (112 n.º 1 f)) is the only cause not assigned a regime in 113 n.os 3, 5, 6;
  n.º 2 covers it (the assembly elects the comissão liquidatária). `regime_f_only_assembly`.
* Art. 15 n.º 2 (read from the DB) says the misuse of «cooperativa» is "punido ao abrigo da legislação
  aplicável"; art. 121 n.º 1 supplies that frame.

## Left out
The forms of titles in 91 n.º 2 b), c), e) (no computable content), 91 n.º 6 (cross-reference to
company bonds), 109 n.os 1–3 (definitions, only the universal succession is noted), 113 n.º 7 (accounts),
121 n.º 3 (competence).
-/

namespace Law.Acts.Lei_119_2015.P014

open Law

/-! ## Art. 91 — títulos de investimento -/

/-- Source: Lei 119/2015 [corpo] art. 91 n.º 2 a) (vigor 1900-01-01). Fixed part of the annual remuneration:
a predetermined rate (fixed or tied to an index, given as `rate`) applied to a fraction `num/den` of the
nominal value; exact, in units of 10⁻⁵ cent per `den`. -/
def fixedPartTimesDen (nominal : Cents) (num : Nat) (rate : Rate) : Int :=
  scaled (nominal * num) rate

/-- Source: Lei 119/2015 [corpo] art. 91 n.º 2 a) (vigor 1900-01-01). Annual remuneration = fixed part plus
a variable part depending on results/turnover (an input). Units of 10⁻⁵ cent; `den > 0`. -/
def remuneration (nominal : Cents) (num den : Nat) (rate : Rate) (variablePart : Int) : Int :=
  fixedPartTimesDen nominal num rate / den + variablePart

/-- Source: Lei 119/2015 [corpo] art. 91 n.º 2 d) (vigor 1900-01-01). A convertible title may be converted
into capital titles only if the holder meets the admission conditions for producer or user members. -/
def mayConvert (convertible meetsAdmissionConditions : Bool) : Bool :=
  convertible && meetsAdmissionConditions

/-- Source: Lei 119/2015 [corpo] art. 91 n.º 3 (vigor 1900-01-01). Titles of n.º 2 a) are redeemable only
(i) in liquidation, after all other creditors are paid, or (ii) if the cooperative so decides, at least five
years after their realisation, under the conditions fixed at issue. -/
def redeemableA (inLiquidation otherCreditorsPaid coopDecides : Bool) (yearsSinceRealisation : Nat) : Bool :=
  (inLiquidation && otherCreditorsPaid) || (coopDecides && 5 ≤ yearsSinceRealisation)

/-- Source: Lei 119/2015 [corpo] art. 91 n.º 4 (vigor 1900-01-01). Anyone, member or not, may subscribe;
members have a right of preference only in convertible titles. -/
def memberPreference (isMember convertible : Bool) : Bool := isMember && convertible

/-- Source: Lei 119/2015 [corpo] art. 91 n.º 5 (vigor 1900-01-01). A cooperative may acquire its own
investment titles only free of charge. -/
def mayAcquireOwn (priceCents : Nat) : Bool := priceCents == 0

/-- Without liquidation, an n.º 2 a) title is never redeemable before five years, whatever is decided. -/
theorem no_early_redemption (paid d : Bool) (y : Nat) (h : y < 5) :
    redeemableA false paid d y = false := by
  cases d <;> simp [redeemableA] <;> omega

/-- In liquidation, any unpaid creditor blocks redemption unless the five-year route is open. -/
theorem liquidation_subordinated (d : Bool) (y : Nat) :
    redeemableA true false d y = (d && decide (5 ≤ y)) := by
  simp [redeemableA]

/-! ## Art. 109 — fusão -/

/-- Source: Lei 119/2015 [corpo] art. 109 n.º 4 (vigor 2026-07-29). Fusion requires at least two thirds of
the votes of the cooperators present or represented, in an extraordinary general assembly called for it. -/
def fusionApproved (extraordinaryCalledForIt : Bool) (votesPresent favour : Nat) : Bool :=
  extraordinaryCalledForIt && decide (2 * votesPresent ≤ 3 * favour)

/-- Source: Lei 119/2015 [corpo] art. 109 n.º 5 (vigor 2026-07-29). A higher-grade cooperative may ask the
court for fusion by incorporation into a third cooperative, after a favourable CEJURE opinion, when (a) the
governing bodies have been missing or inactive since a day more than 12 months before `today` and
cannot be elected, or (b)
activities foreign to the object are repeatedly carried on. -/
def judicialFusionAllowed (requesterHigherGrade cejureFavourable : Bool)
    (bodiesInactiveSince : Option Date) (today : Date)
    (impossibleToElect repeatedForeignActivities : Bool) : Bool :=
  requesterHigherGrade && cejureFavourable &&
    (((bodiesInactiveSince.any fun d => decide (Law.Prazos.addMonths d 12 < today)) &&
      impossibleToElect) || repeatedForeignActivities)

/-- Up to the last day of the 12 months, inactivity is not enough under 109 n.º 5 a) ("superior a
12 meses"). -/
theorem twelve_months_not_enough (since today : Date)
    (h : ¬ Law.Prazos.addMonths since 12 < today) :
    judicialFusionAllowed true true (some since) today true false = false := by
  simp [judicialFusionAllowed, h]

/-- Inactive since 10 January 2025: more than twelve months from 11 January 2026 on. -/
example : [10, 11].map (fun d => judicialFusionAllowed true true (some ⟨2025, 1, 10⟩)
    ⟨2026, 1, d⟩ true false) = [false, true] := by decide

/-- Abstentions count against: with 9 votes present, 6 in favour suffice, 5 do not. -/
theorem fusion_threshold_example :
    fusionApproved true 9 6 = true ∧ fusionApproved true 9 5 = false := by decide

/-! ## Art. 112 — dissolução -/

/-- Causes of art. 112 n.º 1, with a) split into its three distinct causes. -/
inductive Cause
  | exhaustion      -- a) esgotamento do objeto
  | impossibility   -- a) impossibilidade insuperável
  | mismatch        -- a) falta de coincidência entre objeto real e estatutário
  | term            -- b)
  | statutory       -- c)
  | members         -- d)
  | fusion          -- e)
  | assembly        -- f)
  | insolvency      -- g)
  | judicial        -- h)
  | noTaxReturn     -- i)
  | noActivity      -- j)
  | taxCessation    -- k)
  deriving DecidableEq, Repr

def Cause.all : List Cause :=
  [.exhaustion, .impossibility, .mismatch, .term, .statutory, .members, .fusion, .assembly,
   .insolvency, .judicial, .noTaxReturn, .noActivity, .taxCessation]

/-- Source: Lei 119/2015 [corpo] art. 112 n.º 1 d) (vigor 2017-08-10). Members below the legal minimum for
more than twelve months, the reduction not being temporary or occasional. -/
def membersCause (belowMinimumSince : Option Date) (today : Date)
    (temporaryOrOccasional : Bool) : Bool :=
  (belowMinimumSince.any fun d => decide (Law.Prazos.addMonths d 12 < today)) &&
    !temporaryOrOccasional

/-- Below the minimum since 10 January 2025: a cause from 11 January 2026 on. -/
example : [10, 11].map (fun d => membersCause (some ⟨2025, 1, 10⟩) ⟨2026, 1, d⟩ false) =
    [false, true] := by decide

/-- Source: Lei 119/2015 [corpo] art. 112 n.º 1 i) (vigor 2017-08-10). Tax return missing for two
consecutive years, communicated by the tax administration to the registry. -/
def noTaxReturnCause (consecutiveYearsMissing : Nat) (communicated : Bool) : Bool :=
  decide (2 ≤ consecutiveYearsMissing) && communicated

inductive Mode
  | immediate        -- n.º 2
  | adminOnRequest   -- n.º 3
  | adminExOfficio   -- n.º 4
  | byJudgment       -- g), h): the cause is itself a final court decision
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 112 n.os 2, 3, 4 (vigor 2017-08-10). How each cause operates. -/
def mode : Cause → Mode
  | .exhaustion | .term | .statutory | .fusion | .assembly => .immediate
  | .impossibility | .mismatch | .members => .adminOnRequest
  | .noTaxReturn | .noActivity | .taxCessation => .adminExOfficio
  | .insolvency | .judicial => .byJudgment

inductive Initiator | cooperative | cooperator | successor | cejure | registry
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 112 n.º 3 (vigor 2017-08-10). Who may start the administrative
procedure on request: the cooperative, any cooperator or successor; plus CEJURE for the mismatch cause. -/
def mayInitiate (c : Cause) (i : Initiator) : Bool :=
  match mode c, i with
  | .adminOnRequest, .cooperative | .adminOnRequest, .cooperator | .adminOnRequest, .successor => true
  | .adminOnRequest, .cejure => cejureMismatch c
  | .adminExOfficio, .registry => true
  | _, _ => false
where
  /-- Source: Lei 119/2015 [corpo] art. 118 n.º 2 (vigor 2026-07-29). CEJURE must request the administrative
  dissolution procedure of cooperatives whose activity does not match the statutory object. -/
  cejureMismatch : Cause → Bool
    | .mismatch => true
    | _ => false

/-- Every cause has one and only one mode (n.os 2–4 plus the judicial causes are a partition). -/
theorem mode_total : ∀ c ∈ Cause.all, (mode c = .immediate ∨ mode c = .adminOnRequest ∨
    mode c = .adminExOfficio ∨ mode c = .byJudgment) := by decide

/-- Ex officio procedures are started only by the registry; nobody else may start them. -/
theorem exOfficio_only_registry (c : Cause) (i : Initiator) (h : mode c = .adminExOfficio) :
    mayInitiate c i = true ↔ i = .registry := by
  cases c <;> cases i <;> simp_all [mode, mayInitiate]

/-! ## Art. 113 — liquidação e partilha -/

inductive Regime
  | administrative   -- n.º 3: regime of administrative liquidation of commercial entities
  | insolvencyCode   -- n.º 5: CIRE
  | judicialCPC      -- n.º 6: judicial liquidation of companies (CPC)
  | assemblyCommission -- n.º 2: commission elected by the assembly
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 113 n.os 2, 3, 5, 6 (vigor 1900-01-01). Liquidation regime by cause. -/
def regime : Cause → Regime
  | .insolvency => .insolvencyCode
  | .judicial => .judicialCPC
  | .assembly => .assemblyCommission
  | _ => .administrative

/-- Source: Lei 119/2015 [corpo] art. 113 n.º 4 (vigor 1900-01-01). After an ex officio administrative
dissolution, liquidation is also promoted ex officio by the registry. -/
def liquidationExOfficio (c : Cause) : Bool := mode c == .adminExOfficio

/-- Source: Lei 119/2015 [corpo] art. 113 n.º 8 (vigor 1900-01-01). Books and documents are kept for five
years by the designated depositary; `yearsSinceDeposit` years after deposit they must still be kept iff < 5. -/
def mustStillKeepBooks (yearsSinceDeposit : Nat) : Bool := yearsSinceDeposit < 5

/-- 113 n.º 4 is consistent with n.º 3: every ex officio liquidation falls under the administrative regime. -/
theorem exOfficio_is_administrative (c : Cause) (h : liquidationExOfficio c = true) :
    regime c = .administrative := by
  cases c <;> simp_all [liquidationExOfficio, mode, regime]

/-- f) is the only cause left outside 113 n.os 3, 5, 6 (covered by n.º 2). -/
theorem regime_f_only_assembly (c : Cause) : regime c = .assemblyCommission ↔ c = .assembly := by
  cases c <;> simp [regime]

/-! ## Art. 116 — comunicação ao CEJURE -/

inductive Doc | statutes | annualReport | socialBalance
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 116 (vigor 2026-07-29). Each document must reach CEJURE within 30 days
of its trigger: registration (a), approval (b), preparation, when legally required (c). -/
def deadline116 (_d : Doc) (trigger : Date) : Date := trigger.addDays 30

/-- Source: Lei 119/2015 [corpo] art. 116 c) (vigor 2026-07-29). The social balance must be sent only when
its preparation is legally mandatory. -/
def mustSend (d : Doc) (socialBalanceMandatory : Bool) : Bool :=
  match d with
  | .socialBalance => socialBalanceMandatory
  | _ => true

/-- Source: Lei 119/2015 [corpo] art. 116 (vigor 2026-07-29). Breach: an obligated document not sent by the
deadline (`sent = none` means never sent). -/
def breach116 (d : Doc) (mandatory : Bool) (trigger : Date) (sent : Option Date) : Bool :=
  mustSend d mandatory &&
    match sent with
    | none => true
    | some s => decide (deadline116 d trigger < s)

/-! ## Art. 121 — contraordenações -/

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 119/2015 [corpo] art. 121 n.º 1 (vigor 2026-07-29). Misuse of «cooperativa»/«coop» (art. 15
n.º 2): coima € 250 to € 25 000. -/
def frameName : Frame := ⟨25000, 2500000⟩

/-- Source: Lei 119/2015 [corpo] art. 121 n.º 2 (vigor 2026-07-29). Breach of art. 116: coima € 250 to
€ 2 500. -/
def frameComm : Frame := ⟨25000, 250000⟩

/-- Coima frame for an art. 116 breach, if any. -/
def coima116 (d : Doc) (mandatory : Bool) (trigger : Date) (sent : Option Date) : Option Frame :=
  if breach116 d mandatory trigger sent then some frameComm else none

/-- Source: Lei 119/2015 [corpo] art. 121 n.º 4 (vigor 2026-07-29). Split of the proceeds: 40 % to CEJURE,
60 % to the State (exact, units of 10⁻⁵ cent). -/
def shareCejure (x : Cents) : Int := scaled x 40000
def shareState (x : Cents) : Int := scaled x 60000

theorem shares_exhaust (x : Cents) : shareCejure x + shareState x = scaled x 100000 := by
  simp [shareCejure, shareState, scaled]; omega

/-- The art. 116 frame is nested in the art. 15 n.º 2 frame: same minimum, maximum ten times lower. -/
theorem comm_frame_nested :
    frameComm.lo = frameName.lo ∧ 10 * frameComm.hi = frameName.hi := by decide

/-- Sending on day 30 is on time; day 31 is a breach (mandatory document). -/
theorem day30_ok_day31_breach :
    coima116 .annualReport true ⟨2027, 3, 31⟩ (some ⟨2027, 4, 30⟩) = none ∧
    coima116 .annualReport true ⟨2027, 3, 31⟩ (some ⟨2027, 5, 1⟩) = some frameComm := by decide

/-- A social balance that is not legally mandatory never gives rise to the coima. -/
theorem socialBalance_optional_no_coima (t : Date) (s : Option Date) :
    coima116 .socialBalance false t s = none := by
  simp [coima116, breach116, mustSend]

end Law.Acts.Lei_119_2015.P014
