import Law.Common

/-!
# Portaria n.º 174/2020 (medida Emprego Interior MAIS) — batch 007

Articles formalized (context `corpo`): 2, 3, 3-A, 4, 5, 6, 7, 8, 12. Nothing triaged
(`results/triage/Portaria_174_2020_007.jsonl` is empty).

## Modelling choices and readings
* Periods in "dias consecutivos" are `Date.addDays trigger n`; in "dias úteis" they are `addBusinessDays holiday
  trigger n` (Monday–Friday and not a holiday; the holiday calendar is a parameter). The trigger day is not counted.
  "N meses" / "N anos" are `addMonths` / `addYears` (same day, clamped to the end of a shorter month).
* Money: the IAS is a parameter in cents. Art. 4 amounts are computed exactly in hundredths of a cent
  (`Int`): 7 or 5 IAS, plus 20 % per accompanying household member (n.º 4), plus 1,5 IAS (n.º 2). With these
  units the 60 %/40 % split of art. 7 n.º 1 is exact.
* "Território do interior" (art. 1 n.º 5 refers to Portaria 208/2017) is a `Bool` input per place; distances are
  `Nat` km inputs, computed "nos termos do regulamento" (art. 12 n.º 2), which is outside the text.
* Judgements ("a título permanente", "motivo justificativo que seja aceite", observance of the RMMG and of the IRCT,
  regularised tax/contribution situation, "simulação") are `Bool` inputs.
* Art. 3 n.º 2 d): the move is within 180 consecutive days before or after the start (both ends included).
* Art. 3 n.º 5: for a qualifying young person the move is not required, provided n.º 6 holds (residence in the
  interior or ≤ 50 km to work); if there is a move, only n.º 2 c) (with the n.º 4 waiver) and e) still apply.
* Art. 7 n.º 1 b) "no décimo terceiro mês": the month running from `addMonths start 12` (inclusive) to
  `addMonths start 13` (exclusive).
* Art. 8 "restituição proporcional" is not defined in the text; it is read as proportional to the part of the
  12-month duty (art. 6 a)/b)) left unfulfilled: `received * (12 - monthsKept) / 12` (floor). This is a reading.
* Art. 8 n.º 1 "eventualmente, a restituição": the cases of restitution are those of n.º 2 to 8; n.º 1 itself is
  encoded only as the immediate cessation of the support.
* Bursary holders (art. 2 n.º 2 b), art. 3 n.º 8): art. 4 n.º 1 gives amounts only for employment contracts
  "por tempo indeterminado" / "a termo resolutivo" and for business or self-employment creation. A bursary contract
  is none of these; `bracket (.bursary m)` is `none` and `bursary_eligible_without_bracket` records it. Under the
  reading that the "equiparação" of art. 2 n.º 2 extends to the bursary contract as a fixed-term contract, the
  bracket would be 5 IAS (bursaries of ≥ 12 months, art. 3 n.º 8). Noted, not claimed as a finding.
* Art. 3 n.º 7 lifts the 180-day window for ex-trainees, but art. 5 n.º 2 still requires the application within
  180 days of the start and art. 5 n.º 3 d) the proof of the move with it, so in practice the relief matters for
  moves made more than 180 days before the start (the trainee who moved for the internship). Noted.
* Art. 8 n.º 4 (a fixed-term rescue contract must last at least the remaining part of the 12 months) is implied by
  the art. 3 n.º 9 b)/c) requirement (≥ 12 months) that n.º 3 already imposes: `rescue_term_rule_redundant`. Note,
  not a finding.
* Art. 12: the entry-into-force date of the portaria is a parameter (not in the batch text).

## Findings
None.

## Other properties proved
* `second_tranche_after_maintenance`: the 40 % tranche (art. 7 n.º 1 b)) falls due only after the 12-month
  maintenance period (art. 6 a)), so what art. 8 n.º 2 makes the worker repay for a breach within that period
  is at most the 60 % tranche plus the complement (`repay_before_12_le_first_payment`).
* `majoracao_unbounded`: art. 4 n.º 4 has no ceiling on the 20 % increases.
* `interior_to_interior_needs_100km`: outside the young-person regime, a move between two interior residences
  is eligible only at ≥ 100 km (art. 3 n.º 2 b) with n.º 3).
* `permanent_minus_fixed`: 7 IAS against 5 IAS — a 2 IAS gap between the two brackets of art. 4 n.º 1.

## Left out
Art. 3 n.º 15 is folded into the "workplace in the interior" input; art. 5 n.º 3 and n.º 5 c) (lists of documents)
are encoded only through the document flags that the deadlines and the lapse rule use; art. 7 n.º 4 (means of
proof) and art. 12 n.º 1 are organisational.
-/

namespace Law.Acts.Portaria_174_2020.P007

open Law

/-! ## Calendar helpers -/

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- First business day strictly after `t` (searching the next 31 days). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Date :=
  ((List.range 31).map (fun k => t.addDays (k + 1))).find? (isBusinessDay holiday) |>.getD (t.addDays 31)

/-- The `n`-th business day after `t` (the day `t` itself not counted). -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay holiday (addBusinessDays holiday t n)

/-- Same day `n` months later, clamped to the last day of a shorter month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.m - 1 + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `n` years later, clamped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- An act done on `act` is on time for `deadline` (the deadline day counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-! ## Art. 2 — Destinatários -/

/-- Facts about a candidate relevant to art. 2. -/
structure Person where
  unemployedRegistered : Bool          -- n.º 1 a)
  employedJobSeekerRegistered : Bool   -- n.º 1 b)
  noContributionsPrevMonth : Bool      -- n.º 1 c)
  emigrationDate : Option Date         -- n.º 1 d): date of departure from Portugal, if an emigrant
  monthsAbroad : Nat                   -- n.º 1 d)
  lawfulNationalOrResident : Bool      -- n.º 1 e): EU/CH/EEA national, or third-country national lawfully staying
  employee : Bool                      -- n.º 1 f)
  selfEmployed : Bool                  -- n.º 1 g)
  paidBoardMember : Bool               -- n.º 2 a)
  bursaryHolder : Bool                 -- n.º 2 b) (Lei 40/2004)
  taxRegular : Bool                    -- n.º 3 a)
  socialSecurityRegular : Bool         -- n.º 3 a)
  inDefaultWithIEFP : Bool             -- n.º 3 b)

/-- Source: Portaria 174/2020 [corpo] art. 2 n.º 1 d) (vigor 1900-01-01). Emigrant who left Portugal after
31-12-2015 and lived abroad for at least one year. -/
def qualifyingEmigrant (p : Person) : Bool :=
  match p.emigrationDate with
  | some d => decide ((⟨2015, 12, 31⟩ : Date) < d) && 12 ≤ p.monthsAbroad
  | none => false

/-- Source: Portaria 174/2020 [corpo] art. 2 (vigor 1900-01-01). A recipient: in one of the categories of n.º 1
(paid board members and bursary holders count as employees, n.º 2) and, cumulatively, with a regularised tax and
contribution situation and not in default on IEFP support (n.º 3). -/
def isRecipient (p : Person) : Bool :=
  (p.unemployedRegistered || p.employedJobSeekerRegistered || p.noContributionsPrevMonth ||
    qualifyingEmigrant p || p.lawfulNationalOrResident || p.employee || p.selfEmployed ||
    p.paidBoardMember || p.bursaryHolder) &&
  p.taxRegular && p.socialSecurityRegular && !p.inDefaultWithIEFP

/-! ## Art. 3 — Nova atividade -/

/-- Modalities of work (art. 3 n.º 9), plus bursary contracts (n.º 8). Durations in months. -/
inductive Modality
  | permanent                       -- n.º 9 a) contrato sem termo
  | fixedTerm (months : Nat)        -- n.º 9 b) termo certo, initial duration
  | uncertainTerm (months : Nat)    -- n.º 9 c) termo incerto, expected duration
  | smallCompany (posts : Nat)      -- n.º 9 d) small company
  | ownJob                          -- n.º 9 e) criação do próprio emprego
  | bursary (months : Nat)          -- n.º 8 contrato de bolsa
  deriving DecidableEq, Repr

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 9 (vigor 1900-01-01). Eligible modalities: open-ended contract;
fixed-term or uncertain-term contract of (expected) initial duration ≥ 12 months; small company with at most 10
posts; own job. Bursaries are governed by n.º 8 (`bursaryEligible`). -/
def modalityEligible : Modality → Bool
  | .permanent => true
  | .fixedTerm m => 12 ≤ m
  | .uncertainTerm m => 12 ≤ m
  | .smallCompany n => n ≤ 10
  | .ownJob => true
  | .bursary m => 12 ≤ m

/-- Whether the modality is an employment contract (n.º 9 a)–c)). -/
def isEmploymentContract : Modality → Bool
  | .permanent | .fixedTerm _ | .uncertainTerm _ => true
  | _ => false

/-- Whether the modality is a creation of business or own job (n.º 9 d)–e)). -/
def isCreation : Modality → Bool
  | .smallCompany _ | .ownJob => true
  | _ => false

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 8 (vigor 1900-01-01). Bursary contracts starting on or after
1-1-2022, lasting ≥ 12 months, with the host entity (or where the activity is carried out) in the interior. -/
def bursaryEligible (start : Date) (months : Nat) (hostInterior : Bool) : Bool :=
  decide ((⟨2022, 1, 1⟩ : Date) ≤ start) && 12 ≤ months && hostInterior

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 10 (vigor 1900-01-01). Employment contracts: start on or after
1-1-2020 (a), respect the RMMG / IRCT and legal conditions (b), place of work in the interior (d); c) is revoked. -/
def contractEligible (start : Date) (respectsPayAndConditions workplaceInterior : Bool) : Bool :=
  decide ((⟨2020, 1, 1⟩ : Date) ≤ start) && respectsPayAndConditions && workplaceInterior

/-- Forms of business / self-employment creation (n.º 11). -/
inductive CreationKind
  | independent        -- a) trabalhador independente
  | forProfitEntity    -- b) entidade privada com fins lucrativos
  | cooperative        -- c) cooperativa
  | acquisition        -- d) aquisição/cessão de estabelecimento ou de capital (aumento de capital)
  deriving DecidableEq, Repr

/-- Facts on a creation (n.º 11–14). Percentages in whole per cent. -/
structure Creation where
  kind : CreationKind
  date : Date
  createsOwnFullTimePost : Bool        -- n.º 13
  capitalPct : Nat                     -- n.º 13: destinatário's share of capital
  votingPct : Nat                      -- n.º 13: destinatário's share of votes
  relatedPartyPct : Nat                -- n.º 12: held by spouse/partner/relative to 2nd degree
  relatedCompanyPct : Nat              -- n.º 12: held by a company in which they hold ≥ 25 %

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 11 (vigor 1900-01-01). Creation eligible under n.º 11–14:
for acquisitions, the transferor/target may not be held ≥ 25 % by close relatives or by a company they hold ≥ 25 %
(n.º 12); the destinatário creates at least his own full-time post and, for b) and d), holds more than 50 % of capital
and votes (n.º 13); created on or after 1-1-2020 (n.º 14). -/
def creationEligible (c : Creation) : Bool :=
  let relatedOk := c.kind != .acquisition || (c.relatedPartyPct < 25 && c.relatedCompanyPct < 25)
  let controlOk := (c.kind != .forProfitEntity && c.kind != .acquisition) || (50 < c.capitalPct && 50 < c.votingPct)
  relatedOk && c.createsOwnFullTimePost && controlOk && decide ((⟨2020, 1, 1⟩ : Date) ≤ c.date)

/-- Facts on the change of residence. -/
structure Move where
  permanent : Bool                     -- n.º 2 a)
  prevResidenceInterior : Bool         -- n.º 2 b)
  newResidenceInterior : Bool          -- n.º 2 c)
  date : Date                          -- n.º 2 d)
  distancePrevNewKm : Nat              -- n.º 3
  distanceResidenceWorkKm : Nat        -- n.º 4

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 2 d) (vigor 1900-01-01). The move takes place within the 180
consecutive days before or after the start (contract, own job or business). -/
def within180 (start move : Date) : Bool :=
  decide (start.toDays ≤ move.toDays + 180) && decide (move.toDays ≤ start.toDays + 180)

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 7 (vigor 1900-01-01). Ex-trainee whose internship was in the
interior and who starts within 12 months of its end: the window of n.º 2 d) does not apply. -/
def exTraineeRelief (internshipInterior : Bool) (internshipEnd : Option Date) (start : Date) : Bool :=
  match internshipEnd with
  | some e => internshipInterior && decide (start ≤ addMonths e 12)
  | none => false

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Eligible move: permanent (a); previous
residence not in the interior, waivable at ≥ 100 km (b, n.º 3); new residence in the interior, waivable with the
workplace in the interior at ≤ 50 km from home (c, n.º 4); within 180 days of the start unless the ex-trainee rule
applies (d, n.º 7); new workplace in the interior (e). -/
def moveEligible (start : Date) (workplaceInterior exTrainee : Bool) (mv : Move) : Bool :=
  mv.permanent &&
  (!mv.prevResidenceInterior || decide (100 ≤ mv.distancePrevNewKm)) &&
  (mv.newResidenceInterior || (workplaceInterior && decide (mv.distanceResidenceWorkKm ≤ 50))) &&
  (exTrainee || within180 start mv.date) &&
  workplaceInterior

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 4 (vigor 1900-01-01). The c) waiver alone: workplace in the
interior and home at most 50 km from it. -/
def newResidenceTestMet (workplaceInterior : Bool) (mv : Move) : Bool :=
  mv.newResidenceInterior || (workplaceInterior && decide (mv.distanceResidenceWorkKm ≤ 50))

/-- Facts for the young first-job seeker regime (art. 3 n.º 5–6). -/
structure Young where
  age : Nat
  firstJobSeeker : Bool
  /-- n.º 5 a): residence was in the interior, moved temporarily to study and got QNQ ≥ 5 outside the interior. -/
  studiedOutsideFromInterior : Bool
  /-- n.º 5 b): QNQ ≥ 5 obtained at an institution in the interior. -/
  qualifiedInInterior : Bool

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Young first-job seeker, aged ≤ 35, meeting
condition a) or b). -/
def youngRegime (y : Young) : Bool :=
  y.firstJobSeeker && decide (y.age ≤ 35) && (y.studiedOutsideFromInterior || y.qualifiedInInterior)

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Without a move, the young-person waiver
applies only if the residence is in the interior or at most 50 km from the workplace. -/
def youngNoMoveOk (residenceInterior : Bool) (distanceResidenceWorkKm : Nat) : Bool :=
  residenceInterior || decide (distanceResidenceWorkKm ≤ 50)

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The residence condition: an eligible move
(n.º 2–4, 7); or, under the young-person regime (n.º 5–6), no move with residence in the interior / ≤ 50 km, or a
move meeting only n.º 2 c) (with n.º 4) and e). -/
def residenceConditionMet (start : Date) (workplaceInterior exTrainee : Bool) (young : Option Young)
    (move : Option Move) (residenceInterior : Bool) (distanceResidenceWorkKm : Nat) : Bool :=
  let yr := match young with | some y => youngRegime y | none => false
  match move with
  | some mv =>
    moveEligible start workplaceInterior exTrainee mv ||
    (yr && newResidenceTestMet workplaceInterior mv && workplaceInterior)
  | none => yr && workplaceInterior && youngNoMoveOk residenceInterior distanceResidenceWorkKm

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 16 (vigor 1900-01-01). For the destinatários of art. 2 n.º 1 e),
contracts with entities without registered activity in mainland Portugal are eligible if they comply with
Portuguese law. -/
def employerOk (employerRegisteredMainland foreignNationalRecipient compliesPortugueseLaw : Bool) : Bool :=
  employerRegisteredMainland || (foreignNationalRecipient && compliesPortugueseLaw)

/-- Source: Portaria 174/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). New activity eligible (art. 1 n.º 2 a)):
eligible modality (n.º 8–9) with its own conditions (n.º 10 for contracts, n.º 11–14 for creations), workplace in the
interior (n.º 1, 15) and the residence condition. -/
def newActivityEligible (start : Date) (mod : Modality) (workplaceInterior respectsPay : Bool)
    (creation : Option Creation) (employerIsOk : Bool) (exTrainee : Bool) (young : Option Young)
    (move : Option Move) (residenceInterior : Bool) (distanceResidenceWorkKm : Nat) : Bool :=
  let modOk : Bool := match mod with
    | .bursary m => bursaryEligible start m workplaceInterior
    | _ =>
      modalityEligible mod &&
      (!isEmploymentContract mod || (contractEligible start respectsPay workplaceInterior && employerIsOk)) &&
      (!isCreation mod || (match creation with | some c => creationEligible c | none => false))
  modOk && workplaceInterior &&
    residenceConditionMet start workplaceInterior exTrainee young move residenceInterior distanceResidenceWorkKm

theorem interior_to_interior_needs_100km (start : Date) (wi ex : Bool) (mv : Move)
    (hprev : mv.prevResidenceInterior = true) (h : moveEligible start wi ex mv = true) :
    100 ≤ mv.distancePrevNewKm := by
  simp only [moveEligible, hprev, Bool.not_true, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨_, hb⟩, _⟩, _⟩, _⟩ := h
  exact hb

/-! ## Art. 3-A — Atividade existente (transferência) -/

/-- Source: Portaria 174/2020 [corpo] art. 3-A (vigor 1900-01-01). Transfer of the workplace to the interior with a
move: the move meets art. 3 n.º 2 a)–c) (with the waivers of art. 3 n.º 3–4, applied by n.º 3) within 180 days of
the start at the new workplace (n.º 2); the transfer happens on or after 1-1-2022, within an art. 3 n.º 9 modality,
with RMMG/legal conditions for employees, and, for fixed-term contracts, a remaining duration of ≥ 12 months
(n.º 4). -/
def transferEligible (transferStart : Date) (mod : Modality) (employee respectsPay workplaceInterior : Bool)
    (remainingMonths : Nat) (mv : Move) : Bool :=
  let isTerm : Bool := match mod with | .fixedTerm _ | .uncertainTerm _ => true | _ => false
  let modOk : Bool := match mod with
    | .bursary _ => false
    | .fixedTerm _ | .uncertainTerm _ => true
    | _ => modalityEligible mod
  workplaceInterior &&
  mv.permanent &&
  (!mv.prevResidenceInterior || decide (100 ≤ mv.distancePrevNewKm)) &&
  newResidenceTestMet workplaceInterior mv &&
  within180 transferStart mv.date &&
  decide ((⟨2022, 1, 1⟩ : Date) ≤ transferStart) &&
  modOk &&
  (!employee || respectsPay) &&
  (!isTerm || decide (12 ≤ remainingMonths))

/-! ## Art. 4 — Apoio financeiro -/

/-- The two amount brackets of art. 4 n.º 1. -/
inductive Bracket
  | sevenIAS
  | fiveIAS
  deriving DecidableEq, Repr

/-- Source: Portaria 174/2020 [corpo] art. 4 n.º 1 (vigor 2023-03-03). Bracket: 7 IAS for open-ended contracts and
creation of a business or own job (a); 5 IAS for fixed-term / uncertain-term contracts of ≥ 12 months (b). No bracket
is stated for bursary contracts. -/
def bracket : Modality → Option Bracket
  | .permanent | .smallCompany _ | .ownJob => some .sevenIAS
  | .fixedTerm m | .uncertainTerm m => if 12 ≤ m then some .fiveIAS else none
  | .bursary _ => none

def Bracket.multiple : Bracket → Int
  | .sevenIAS => 7
  | .fiveIAS => 5

/-- Source: Portaria 174/2020 [corpo] art. 4 n.º 1 (vigor 2023-03-03). Base support, in hundredths of a cent. -/
def baseSupport (ias : Int) (b : Bracket) : Int := 100 * b.multiple * ias

/-- Source: Portaria 174/2020 [corpo] art. 4 n.º 4 (vigor 2023-03-03). +20 % of the n.º 1 support per household
member (DL 70/2010 art. 4 concept, n.º 5) accompanying the move; only once per household (n.º 6). -/
def increase (ias : Int) (b : Bracket) (members : Nat) (householdAlreadyBenefited : Bool) : Int :=
  if householdAlreadyBenefited then 0 else 20 * b.multiple * ias * members  -- 20 % of `baseSupport`, exact

/-- Source: Portaria 174/2020 [corpo] art. 4 n.º 2 (vigor 2023-03-03). Complement for transport of goods: 1,5 IAS,
only once per household (n.º 6). -/
def complement (ias : Int) (householdAlreadyBenefited : Bool) : Int :=
  if householdAlreadyBenefited then 0 else 150 * ias

/-- Source: Portaria 174/2020 [corpo] art. 4 n.º 1 (vigor 2023-03-03). The approved n.º 1 support (base plus the
n.º 4 increase); zero if the destinatário already received it (n.º 7) or the modality has no bracket. -/
def approvedSupport (ias : Int) (mod : Modality) (members : Nat) (householdAlreadyBenefited alreadyReceived : Bool) : Int :=
  if alreadyReceived then 0 else
  match bracket mod with
  | some b => baseSupport ias b + increase ias b members householdAlreadyBenefited
  | none => 0

/-- Source: Portaria 174/2020 [corpo] art. 4 n.º 2 (vigor 2023-03-03). Complement payable alongside an approved
support. -/
def approvedComplement (ias : Int) (mod : Modality) (householdAlreadyBenefited alreadyReceived : Bool) : Int :=
  if alreadyReceived || (bracket mod).isNone then 0 else complement ias householdAlreadyBenefited

theorem permanent_minus_fixed (ias : Int) (m : Nat) (hm : 12 ≤ m) :
    approvedSupport ias .permanent 0 false false - approvedSupport ias (.fixedTerm m) 0 false false = 200 * ias := by
  simp only [approvedSupport, bracket, if_pos hm, baseSupport, Bracket.multiple, increase]
  simp
  omega

theorem majoracao_unbounded (ias : Int) (hias : 0 < ias) (bound : Int) :
    ∃ n : Nat, bound < approvedSupport ias .permanent n false false := by
  refine ⟨bound.toNat, ?_⟩
  simp only [approvedSupport, bracket, increase, baseSupport, Bracket.multiple]
  simp only [Bool.false_eq_true, if_false]
  have hb : bound ≤ (bound.toNat : Int) := Int.self_le_toNat bound
  have hn : 0 ≤ (bound.toNat : Int) := Int.natCast_nonneg _
  have h1 : (bound.toNat : Int) ≤ 20 * 7 * ias * bound.toNat := by
    have := Int.mul_le_mul_of_nonneg_right (show (1 : Int) ≤ 20 * 7 * ias by omega) hn
    simpa using this
  omega

theorem bursary_eligible_without_bracket (start : Date) (m : Nat) (hostInterior : Bool)
    (_h : bursaryEligible start m hostInterior = true) :
    bracket (.bursary m) = none ∧ approvedSupport 1 (.bursary m) 0 false false = 0 := by
  simp [bracket, approvedSupport]

/-! ## Art. 5 — Regime de acesso -/

/-- Source: Portaria 174/2020 [corpo] art. 5 n.º 1 (vigor 2023-03-03). Applications are approved up to the budget
fixed (application periods are set by the IEFP board): a request fits if the amount already committed plus it does
not exceed the budget. -/
def withinBudget (committed request budget : Int) : Bool := decide (committed + request ≤ budget)

/-- Source: Portaria 174/2020 [corpo] art. 5 n.º 2 (vigor 2023-03-03). Application deadline: 180 consecutive days
after the start of the contract, own job or business, or of the transfer of workplace. -/
def applicationDeadline (start : Date) : Date := start.addDays 180

/-- Source: Portaria 174/2020 [corpo] art. 5 n.º 4 (vigor 2023-03-03). The IEFP decides within 20 business days of
the application. -/
def decisionDeadline (holiday : Date → Bool) (application : Date) : Date := addBusinessDays holiday application 20

/-- Source: Portaria 174/2020 [corpo] art. 5 n.º 5 a) (vigor 2023-03-03). Acceptance form within 10 business days
of notification of approval. -/
def acceptanceDeadline (holiday : Date → Bool) (notification : Date) : Date := addBusinessDays holiday notification 10

/-- Source: Portaria 174/2020 [corpo] art. 5 n.º 6 (vigor 2023-03-03). If the contract, creation or transfer was
not made before the application, the n.º 3 a)–c) documents are due within 30 business days of the notification. -/
def lateDocumentsDeadline (holiday : Date → Bool) (notification : Date) : Date := addBusinessDays holiday notification 30

/-- Source: Portaria 174/2020 [corpo] art. 5 n.º 7 (vigor 2023-03-03). The approval lapses if the acceptance form
(n.º 5 a)) or the n.º 6 documents (when due) are missing or late, unless a justification is accepted. -/
def approvalLapses (holiday : Date → Bool) (notification : Date) (acceptanceSent : Option Date)
    (eventBeforeApplication : Bool) (documentsSent : Option Date) (justificationAccepted : Bool) : Bool :=
  let accOk := match acceptanceSent with
    | some d => onTime (acceptanceDeadline holiday notification) d
    | none => false
  let docsOk := eventBeforeApplication ||
    (match documentsSent with
     | some d => onTime (lateDocumentsDeadline holiday notification) d
     | none => false)
  !(accOk && docsOk) && !justificationAccepted

/-! ## Art. 6 — Termo de aceitação -/

/-- Source: Portaria 174/2020 [corpo] art. 6 a) (vigor 2023-03-03). Minimum period (months) for keeping the
contract/activity and the post in eligible territory (a) for employees, b) for creations and independents). -/
def maintenanceMonths : Nat := 12

/-- Source: Portaria 174/2020 [corpo] art. 6 b) (vigor 2023-03-03). Duty of maintenance met: the contract or
activity, the post in eligible territory, and the art. 2 n.º 3 conditions (c) held from the start for 12 months;
for own job / creation also the legal, tax and contribution duties (d, e). -/
def maintenanceMet (start lastDayKept : Date) (postInEligibleTerritory art2n3Held legalDutiesMet : Bool) : Bool :=
  decide (addMonths start maintenanceMonths ≤ lastDayKept) && postInEligibleTerritory && art2n3Held && legalDutiesMet

/-- Source: Portaria 174/2020 [corpo] art. 6 g) (vigor 2023-03-03). Changes (residence, workplace, cessation of
contract or activity) must be communicated in writing within 10 business days of the fact. -/
def communicationDeadline (holiday : Date → Bool) (fact : Date) : Date := addBusinessDays holiday fact 10

/-! ## Art. 7 — Pagamento -/

/-- Source: Portaria 174/2020 [corpo] art. 7 n.º 1 a) (vigor 2023-03-03). First payment: 60 % of the approved
n.º 1 support, plus the complement (n.º 2). -/
def firstPayment (support comp : Int) : Int := support * 60 / 100 + comp

/-- Source: Portaria 174/2020 [corpo] art. 7 n.º 1 b) (vigor 2023-03-03). Second payment: the remaining 40 %. -/
def secondPayment (support : Int) : Int := support - support * 60 / 100

/-- Source: Portaria 174/2020 [corpo] art. 7 n.º 1 a) (vigor 2023-03-03). The first payment is due within 10
business days of delivery of the acceptance form and of the art. 5 n.º 5–6 documents (the later delivery). -/
def firstPaymentDeadline (holiday : Date → Bool) (lastDelivery : Date) : Date := addBusinessDays holiday lastDelivery 10

/-- Source: Portaria 174/2020 [corpo] art. 7 n.º 1 b) (vigor 2023-03-03). The second payment is in the 13th month
after the start: the month from `addMonths start 12` (inclusive) to `addMonths start 13` (exclusive). -/
def inThirteenthMonth (start t : Date) : Bool :=
  decide (addMonths start 12 ≤ t) && decide (t < addMonths start 13)

/-- Source: Portaria 174/2020 [corpo] art. 7 n.º 3 (vigor 2023-03-03). A payment is made only if the conditions of
art. 6 a)–c) and duties d)–e) are kept; for self-employment the activity must still be effective at the payment date
(art. 4 n.º 8). -/
def paymentReleased (conditionsKept selfEmployment activityEffective : Bool) : Bool :=
  conditionsKept && (!selfEmployment || activityEffective)

theorem second_tranche_after_maintenance (start t : Date) (h : inThirteenthMonth start t = true) :
    addMonths start maintenanceMonths ≤ t := by
  simp [inThirteenthMonth] at h
  exact h.1

/-! ## Art. 8 — Incumprimento -/

/-- Grounds of breach of art. 8. -/
inductive Breach
  | resignation              -- n.º 2 a) denúncia pelo trabalhador
  | mutualAgreement          -- n.º 2 b)
  | dismissalForCause        -- n.º 2 c)
  | trialPeriodByEmployer    -- n.º 7 c)
  | residenceOrWorkplace     -- n.º 7 a)
  | art2n3ConditionsLost     -- n.º 7 b)
  | activityCeased           -- n.º 6 (art. 6 b))
  | simulation               -- n.º 8
  deriving DecidableEq, Repr

/-- Source: Portaria 174/2020 [corpo] art. 8 n.º 3 (vigor 2023-03-03). Rescue: a new contract / creation submitted
within 60 business days of the cessation and meeting art. 3. -/
def rescueOnTime (holiday : Date → Bool) (cessation submitted : Date) : Bool :=
  onTime (addBusinessDays holiday cessation 60) submitted

/-- Source: Portaria 174/2020 [corpo] art. 8 n.º 4 (vigor 2023-03-03). A fixed-term or uncertain-term rescue contract
must last at least the remainder of the 12-month maintenance duty. -/
def rescueTermOk (mod : Modality) (monthsKept : Nat) : Bool :=
  match mod with
  | .fixedTerm m | .uncertainTerm m => decide (maintenanceMonths - monthsKept ≤ m)
  | _ => true

theorem rescue_term_rule_redundant (mod : Modality) (k : Nat) (h : modalityEligible mod = true) :
    rescueTermOk mod k = true := by
  cases mod <;> simp_all [rescueTermOk, modalityEligible, maintenanceMonths] <;> omega

/-- Source: Portaria 174/2020 [corpo] art. 8 n.º 7 (vigor 2023-03-03). Proportional restitution (reading): the
share of the 12-month duty left unfulfilled. -/
def proportional (received : Int) (monthsKept : Nat) : Int :=
  received * ((maintenanceMonths - monthsKept : Nat) : Int) / (maintenanceMonths : Int)

/-- Source: Portaria 174/2020 [corpo] art. 8 n.º 2 (vigor 2023-03-03). Amount to repay for a breach before the end
of the 12-month duty. `receivedAll` is everything received under art. 4 n.º 1–2; `receivedN1` the n.º 1 part.
n.º 2–3: resignation / mutual agreement → all, unless rescued; dismissal for cause → all (n.º 5 only suspends the
time limits). n.º 6: cessation of the activity → proportional n.º 1 part, unless death / permanent incapacity,
non-culpable insolvency, or a rescue under art. 3 n.º 9. n.º 7: proportional; trial-period termination by the
employer can be rescued (n.º 3). n.º 8: simulation → all. -/
def restitution (b : Breach) (receivedAll receivedN1 : Int) (monthsKept : Nat)
    (rescued deathOrIncapacity nonCulpableInsolvency : Bool) : Int :=
  match b with
  | .resignation | .mutualAgreement => if rescued then 0 else receivedAll
  | .dismissalForCause => receivedAll
  | .trialPeriodByEmployer => if rescued then 0 else proportional receivedAll monthsKept
  | .residenceOrWorkplace | .art2n3ConditionsLost => proportional receivedAll monthsKept
  | .activityCeased =>
    if deathOrIncapacity || nonCulpableInsolvency || rescued then 0 else proportional receivedN1 monthsKept
  | .simulation => receivedAll

/-- Source: Portaria 174/2020 [corpo] art. 8 n.º 5 (vigor 2023-03-03). The time limits for repayment after a
dismissal for cause are suspended while the worker's court action against the employer is pending. -/
def repaymentSuspended (b : Breach) (actionPending : Bool) : Bool := b == .dismissalForCause && actionPending

/-- Source: Portaria 174/2020 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Any breach of the obligations ends the
support immediately (no further payments). -/
def supportCeases (anyBreach : Bool) : Bool := anyBreach

theorem proportional_le (x : Int) (k : Nat) (hx : 0 ≤ x) : proportional x k ≤ x := by
  simp only [proportional, maintenanceMonths]
  have hle : ((12 - k : Nat) : Int) ≤ 12 := by omega
  have h1 : x * ((12 - k : Nat) : Int) ≤ x * 12 := Int.mul_le_mul_of_nonneg_left hle hx
  have h2 := Int.ediv_le_ediv (by decide : (0:Int) < 12) h1
  rw [Int.mul_ediv_cancel _ (by decide)] at h2
  exact h2

theorem repay_before_12_le_first_payment (b : Breach) (support comp : Int) (k : Nat)
    (r d i : Bool) (hs : 0 ≤ support) (hc : 0 ≤ comp) :
    restitution b (firstPayment support comp) (support * 60 / 100) k r d i ≤ firstPayment support comp := by
  have h60 : 0 ≤ support * 60 / 100 := Int.ediv_nonneg (Int.mul_nonneg hs (by decide)) (by decide)
  have hfp : 0 ≤ firstPayment support comp := by simp only [firstPayment]; omega
  have p1 := proportional_le _ k hfp
  have p2 := proportional_le _ k h60
  cases b <;> simp only [restitution] <;> (try split) <;> simp only [firstPayment] at * <;> omega

/-! ## Art. 12 — Execução, regulamentação e avaliação -/

/-- Source: Portaria 174/2020 [corpo] art. 12 n.º 2 (vigor 2023-03-03). The IEFP's technical regulation is due within
20 business days of the entry into force of the portaria (a parameter), subject to ministerial approval. -/
def regulationDeadline (holiday : Date → Bool) (entryIntoForce : Date) : Date :=
  addBusinessDays holiday entryIntoForce 20

/-- Source: Portaria 174/2020 [corpo] art. 12 n.º 3 (vigor 2023-03-03). Evaluation in the Comissão Permanente de
Concertação Social within two years of entry into force. -/
def evaluationDeadline (entryIntoForce : Date) : Date := addYears entryIntoForce 2

end Law.Acts.Portaria_174_2020.P007
