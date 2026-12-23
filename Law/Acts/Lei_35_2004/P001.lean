import Law.Common
import Law.Prazos.Counting

/-!
# Lei 35/2004, Capítulo XXV (falta de pagamento pontual de retribuições): arts. 301, 302, 303, 306, 308, 310, 311, 312, 314

## Validity
Lei 7/2009 [decreto] art. 12 n.º 1 b) revoked Lei 35/2004. This module formalizes the text before
the revocation.
* Arts. 301, 302, 303 and 308: from 2009-02-17, the 5th day after the publication of 2009-02-12 (Lei
  74/1998 art. 2 n.º 2; art. 14 of Lei 7/2009 fixes no general day).
* Arts. 306 and 310 to 314: only from the entry into force of the act on the same matter (art. 12
  n.º 6 n)). Lei 105/2009, arts. 25 to 30, covers that matter, in force since 2009-09-15 (art. 37).

## Articles formalized
301 (acts forbidden to an employer in arrears; lifting by two thirds of the workers), 302 (annulment of acts of
disposal), 303 (suspension of the contract: threshold, notice, declaration of the arrears), 306 (unemployment benefit),
308 (resolution of the contract), 310 (stay of tax enforcement), 311 (stay of sale of seized or pledged goods),
312 (stay of eviction judgment), 314 (end of the stay).

## Modelling choices and readings
* Days are plain `Nat` day counts (nominal, last day = trigger + n; the general counting rules of `Law.Prazos.Counting`
  are not applied). Where the statute speaks of months or a year, `Law.Prazos.addMonths` is used.
* Art. 301 n.º 1: an `Act301` is the act already described with its own qualifier (b: pay above the workers' percentage;
  i: for purposes foreign to the business). The d) exception ("impedir a paralisação") is the input `preventsParalysis`.
  Art. 301 n.º 2, "concordância escrita e expressa de dois terços": read as at least two thirds of all the workers.
* Art. 302: "nos seis meses anteriores" is read as the six months before the arrears began; a
  disposal is in the window if it is made during the arrears or at most six months before their
  start, counted back from it (`mesesAntes`). Who may ask for annulment is
  the Bool `legitimate` (any interested person or the workers' representative structure).
* Art. 303 n.º 1: "se prolongue por período de 15 dias sobre a data do vencimento" is read as: the suspension may start
  on or after due date + 15; the eight days' notice runs from the communication to the start of the suspension, and the
  communication may precede the 15th day. `suspender_leituras` shows the case where the stricter reading (communication
  only after 15 days) differs. The communication must go to both the employer and the Inspecção-Geral do Trabalho.
* Art. 303 n.º 3 and 306 n.º 2: the employer's refusal (or silence) is the input `employerDeclared`; the IGT declaration
  then replaces it.
* Art. 306 n.º 2: "um subsídio por cada três retribuições mensais não recebidas" is read as one whole monthly benefit for
  each complete group of three months (floor). The proportional reading (benefit × months / 3) is `cap306Proportional`;
  `cap306_leituras` shows where they differ. The monthly benefit is a parameter.
* Art. 306 n.º 4 and 308 n.º 4: the guarantee periods and the other conditions of the unemployment regime are the input
  `regimeConditionsMet`.
* Art. 308 n.º 3: the compensation is that of art. 443 CT (not in this batch); only the entitlement is recorded.
* Art. 310 / 311 / 312: "prove" is the Bool `proved`; the causal link is part of what is proved.
* Art. 310 n.º 2: the stay lasts until the end of the day two months (`addMonths`) after regularisation; execution
  renews after that.
* Art. 314: `StayEnd` returns the date on which the stay ends (`none` = still running or not regulated). Art. 314 n.º 1
  applies when the unemployment entity has not secured the payments and the worker has received the arrears. When the
  entity did secure them the text gives no end date, so the function returns `none` for that case.

## Findings
None.

## Left out
Art. 301 n.º 1 a)-i) content beyond the classification of the act; sanctions (not in these articles); art. 314 n.º 3
beyond the 10-day deadline.
-/

namespace Law.Acts.Lei_35_2004.P001

open Law.Prazos

/-! ## Art. 301 -/

/-- The nine kinds of act listed in art. 301 n.º 1 a) to i). -/
inductive Act301 where
  | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: Lei 35/2004 [corpo] art. 301 n.º 2 (vigor 1900-01-01). The prohibition lifts for d), e), f), g) only. -/
def liftable301 : Act301 → Bool
  | .d | .e | .f | .g => true
  | _ => false

/-- Source: Lei 35/2004 [corpo] art. 301 n.º 2 (vigor 1900-01-01). Written and express agreement of two thirds of the workers. -/
def twoThirds301 (agreeing total : Nat) (writtenExpress : Bool) : Bool :=
  writtenExpress && decide (3 * agreeing ≥ 2 * total)

/-- Source: Lei 35/2004 [corpo] art. 301 n.º 1 a) to i) and n.º 2 (vigor 1900-01-01).
An employer in arrears may not do the act, unless it is d) done to prevent paralysis of the business, or the act is
d), e), f) or g) and two thirds of the workers agree. -/
def forbidden301 (act : Act301) (inArrears preventsParalysis consent : Bool) : Bool :=
  inArrears && !(liftable301 act && consent) && !(act == .d && preventsParalysis)

/-- Without arrears nothing is forbidden. -/
theorem forbidden301_needs_arrears (act : Act301) (p c : Bool) : forbidden301 act false p c = false := by
  simp [forbidden301]

/-- Consent lifts exactly the four acts d), e), f), g`; for the other five it changes nothing. -/
theorem consent301_lifts_exactly :
    ∀ act : Act301, (forbidden301 act true false true = false ↔ act ∈ [Act301.d, .e, .f, .g]) := by
  intro act; cases act <;> decide

/-- The d) exception for payments that prevent paralysis does not extend to e), f), g). -/
theorem paralysis301_only_d :
    ∀ act : Act301, forbidden301 act true true false = false ↔ act = .d := by
  intro act; cases act <;> decide

/-! ## Art. 302 -/

/-- A disposal of the firm's assets. -/
structure Disposal where
  date : Law.Date
  onerous : Bool
  /-- For a disposal for value: it reduces the patrimonial guarantee of the workers' credits. -/
  reducesGuarantee : Bool

/-- Source: Lei 35/2004 [corpo] art. 302 n.º 1 e 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The disposal is made during the arrears or in the six
months before their start. `arrearsEnd = none`: still running. -/
def inWindow302 (arrearsStart : Law.Date) (arrearsEnd : Option Law.Date) (t : Law.Date) : Bool :=
  let during := decide (arrearsStart ≤ t) && (match arrearsEnd with
    | none => true
    | some e => decide (t ≤ e))
  let before := decide (t < arrearsStart) && decide (mesesAntes arrearsStart 6 ≤ t)
  during || before

/-- Source: Lei 35/2004 [corpo] art. 302 n.º 1 e 2 (vigor 1900-01-01).
Voidable if in the window and either gratuitous (n.º 1) or, if for value, reducing the guarantee (n.º 2);
only on the initiative of an interested person or of the workers' structure (`legitimate`). -/
def annullable302 (arrearsStart : Law.Date) (arrearsEnd : Option Law.Date) (d : Disposal) (legitimate : Bool) : Bool :=
  legitimate && inWindow302 arrearsStart arrearsEnd d.date && (!d.onerous || d.reducesGuarantee)

/-- A gratuitous disposal in the window is always voidable by a legitimate person; a neutral onerous one never. -/
theorem annullable302_cases (s : Law.Date) (e : Option Law.Date) (d : Disposal)
    (h : inWindow302 s e d.date = true) :
    (d.onerous = false → annullable302 s e d true = true) ∧
    (d.onerous = true → d.reducesGuarantee = false → annullable302 s e d true = false) := by
  unfold annullable302
  refine ⟨fun h1 => ?_, fun h1 h2 => ?_⟩
  · simp [h, h1]
  · simp [h, h1, h2]

/-- The six-month window: 2024-03-15 is inside for arrears starting 2024-09-15, 2024-03-14 is not.
For arrears starting on 31 August it opens on 28 February. -/
theorem window302_boundary :
    inWindow302 ⟨2024, 9, 15⟩ none ⟨2024, 3, 15⟩ = true ∧
    inWindow302 ⟨2024, 9, 15⟩ none ⟨2024, 3, 14⟩ = false ∧
    inWindow302 ⟨2026, 8, 31⟩ none ⟨2026, 2, 28⟩ = true ∧
    inWindow302 ⟨2026, 8, 31⟩ none ⟨2026, 2, 27⟩ = false := by
  decide

/-! ## Art. 303 -/

/-- Source: Lei 35/2004 [corpo] art. 303 n.º 1 e 2 (vigor 1900-01-01).
The faculty to suspend: 15 days of arrears after the due date have elapsed by the start of the suspension, or the
employer has declared in writing that the arrears will not be paid by the end of that period. -/
def suspensionOpen303 (dueDay startDay : Nat) (employerDeclaredNonPayment : Bool) : Bool :=
  decide (dueDay + 15 ≤ startDay) || employerDeclaredNonPayment

/-- Source: Lei 35/2004 [corpo] art. 303 n.º 1 (vigor 1900-01-01).
Communication to the employer and to the IGT at least eight days before the start. -/
def notice303 (commDay startDay : Nat) (toEmployer toIGT : Bool) : Bool :=
  toEmployer && toIGT && decide (commDay + 8 ≤ startDay)

/-- Source: Lei 35/2004 [corpo] art. 303 n.º 1 e 2 (vigor 1900-01-01). The worker may suspend the contract. -/
def canSuspend303 (dueDay commDay startDay : Nat) (toEmployer toIGT employerDeclaredNonPayment : Bool) : Bool :=
  suspensionOpen303 dueDay startDay employerDeclaredNonPayment && notice303 commDay startDay toEmployer toIGT

/-- Stricter reading of n.º 1: the communication itself may only be made once the 15 days have elapsed
(unless the employer declared non-payment). -/
def canSuspend303Strict (dueDay commDay startDay : Nat) (toEmployer toIGT employerDeclaredNonPayment : Bool) : Bool :=
  canSuspend303 dueDay commDay startDay toEmployer toIGT employerDeclaredNonPayment
    && (decide (dueDay + 15 ≤ commDay) || employerDeclaredNonPayment)

/-- The two readings differ: communicating on day 7 after the due date allows suspension on day 15 under the
liberal reading but not under the strict one. -/
theorem suspender_leituras :
    canSuspend303 0 7 15 true true false = true ∧ canSuspend303Strict 0 7 15 true true false = false := by
  decide

/-- Whatever the reading, no suspension can start less than eight days after the communication. -/
theorem suspend303_notice (d c s : Nat) (e i p : Bool) (h : canSuspend303 d c s e i p = true) : c + 8 ≤ s := by
  simp [canSuspend303, notice303] at h
  omega

/-- Without the employer's declaration, the earliest start with notice given on the 15th day is the 23rd. -/
theorem suspend303_earliest (d : Nat) :
    canSuspend303 d (d + 15) (d + 22) true true false = false ∧
    canSuspend303 d (d + 15) (d + 23) true true false = true := by
  simp [canSuspend303, suspensionOpen303, notice303]

/-- Who supplies the declaration of arrears of art. 303 n.º 3 / 306 n.º 2. -/
inductive Declarant where
  | employer | igt | none
  deriving DecidableEq, Repr

/-- Source: Lei 35/2004 [corpo] art. 303 n.º 3 (vigor 1900-01-01).
On the worker's request (day `requestDay`) the employer declares within five days; on refusal (or if it does not
declare in time) the IGT supplies the declaration after a request. -/
def declarant303 (requestDay : Nat) (employerDeclaredDay : Option Nat) (igtRequested : Bool) : Declarant :=
  match employerDeclaredDay with
  | some d => if d ≤ requestDay + 5 then .employer else (if igtRequested then .igt else .none)
  | none => if igtRequested then .igt else .none

/-! ## Art. 306 -/

/-- Source: Lei 35/2004 [corpo] art. 306 n.º 1 (vigor 1900-01-01). Suspended workers get unemployment benefit for the suspension. -/
def benefitDuringSuspension306 (suspended regimeConditionsMet : Bool) : Bool :=
  suspended && regimeConditionsMet

/-- Source: Lei 35/2004 [corpo] art. 306 n.º 2 (vigor 1900-01-01).
Benefit may also cover the period of the retribution in arrears if requested and the arrears are declared by the
employer or the IGT. -/
def benefitForArrears306 (requested : Bool) (d : Declarant) (regimeConditionsMet : Bool) : Bool :=
  requested && d != .none && regimeConditionsMet

/-- Source: Lei 35/2004 [corpo] art. 306 n.º 2 (vigor 1900-01-01).
Ceiling: one monthly benefit for each complete three months of unpaid retribution (floor reading). -/
def cap306 (monthlyBenefit : Cents) (unpaidMonths : Nat) : Cents :=
  monthlyBenefit * ((unpaidMonths / 3 : Nat) : Int)

/-- Proportional reading of the ceiling of art. 306 n.º 2: benefit × months / 3 (exact, in thirds of a cent). -/
def cap306Proportional (monthlyBenefit : Cents) (unpaidMonths : Nat) : Cents :=
  monthlyBenefit * (unpaidMonths : Int) / 3

/-- The floor reading is never above the proportional one, and is zero for fewer than three unpaid months. -/
theorem cap306_le_proportional (b : Cents) (hb : 0 ≤ b) (n : Nat) : cap306 b n ≤ cap306Proportional b n := by
  unfold cap306 cap306Proportional
  have h : (3 : Int) * ((n / 3 : Nat) : Int) ≤ n := by omega
  have h2 : b * (3 * ((n / 3 : Nat) : Int)) ≤ b * n := Int.mul_le_mul_of_nonneg_left h hb
  have h3 : b * ((n / 3 : Nat) : Int) * 3 ≤ b * n := by rw [Int.mul_assoc, Int.mul_comm ((n / 3 : Nat) : Int) 3]; exact h2
  exact (Int.le_ediv_iff_mul_le (by decide)).2 h3

/-- The two readings differ: with 2 unpaid months of a 1000 € benefit the floor ceiling is 0, the proportional one is 666,66 €. -/
theorem cap306_leituras :
    cap306 100000 2 = 0 ∧ cap306Proportional 100000 2 = 66666 ∧ cap306 100000 3 = 100000 := by
  decide

/-- The ceiling is monotone in the number of unpaid months. -/
theorem cap306_mono (b : Cents) (hb : 0 ≤ b) {m n : Nat} (h : m ≤ n) : cap306 b m ≤ cap306 b n := by
  unfold cap306
  exact Int.mul_le_mul_of_nonneg_left (by omega) hb

/-- Source: Lei 35/2004 [corpo] art. 306 n.º 3 a) e b) (vigor 1900-01-01).
Right to benefit also for non-payment of the retribution owed because of a suspension by fact of the employer or
closure of 15 days or more (a), or of the compensation in a business crisis (b); n.º 4: subject to the regime's conditions. -/
def benefitForNonPayment306 (unpaidSuspensionPay : Bool) (suspensionOrClosureDays : Nat)
    (unpaidCrisisCompensation regimeConditionsMet : Bool) : Bool :=
  ((unpaidSuspensionPay && decide (15 ≤ suspensionOrClosureDays)) || unpaidCrisisCompensation) && regimeConditionsMet

/-! ## Art. 308 -/

/-- Source: Lei 35/2004 [corpo] art. 308 n.º 1 e 2 (vigor 1900-01-01).
The worker may resolve the contract (CT 442 n.º 1) after 60 days of arrears, or earlier if the employer declared
in writing that it will not pay by the end of that period; suspension is not a prerequisite. -/
def canResolve308 (dueDay resolveDay : Nat) (employerDeclaredNonPayment : Bool) : Bool :=
  decide (dueDay + 60 ≤ resolveDay) || employerDeclaredNonPayment

/-- Entitlements of the worker who resolves. -/
structure Resolution where
  compensationCT443 : Bool
  unemploymentBenefit : Bool
  trainingPriority : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/2004 [corpo] art. 308 n.º 3 e 4 (vigor 1900-01-01).
Compensation (CT 443) and priority in subsidised retraining always; unemployment benefit only if the regime's conditions are met. -/
def entitlements308 (resolved regimeConditionsMet : Bool) : Resolution :=
  ⟨resolved, resolved && regimeConditionsMet, resolved⟩

/-- Resolution without suspension: suspension needs 15 days (and 8 of notice) but resolution only 60. -/
theorem resolve308_independent_of_suspension (d : Nat) :
    canResolve308 d (d + 60) false = true ∧ canResolve308 d (d + 59) false = false := by
  simp [canResolve308]

/-- The 60-day threshold is later than the suspension threshold of 15 days. -/
theorem resolve_after_suspension_threshold (d s : Nat) (h : canResolve308 d s false = true) :
    suspensionOpen303 d s false = true := by
  simp [canResolve308, suspensionOpen303] at *
  omega

/-! ## Arts. 310, 311, 312 -/

/-- Source: Lei 35/2004 [corpo] art. 310 n.º 1 (vigor 1900-01-01).
Tax enforcement stays when the debtor is a worker with arrears of more than 15 days and proves that this causes the
non-payment. -/
def staysTaxEnforcement310 (isWorker : Bool) (arrearsDays : Nat) (proved : Bool) : Bool :=
  isWorker && decide (15 < arrearsDays) && proved

/-- Source: Lei 35/2004 [corpo] art. 310 n.º 2 (vigor 1900-01-01).
The stay lasts until two months after regularisation, after which enforcement resumes. -/
def stillStayed310 (regularised : Option Law.Date) (today : Law.Date) : Bool :=
  match regularised with
  | none => true
  | some r => decide (today ≤ Law.Prazos.addMonths r 2)

/-- Stay of the tax enforcement on a given day. -/
def taxEnforcementStayed310 (isWorker : Bool) (arrearsDays : Nat) (proved : Bool)
    (regularised : Option Law.Date) (today : Law.Date) : Bool :=
  staysTaxEnforcement310 isWorker arrearsDays proved && stillStayed310 regularised today

/-- Exactly 15 days of arrears is not enough ("superior a 15 dias"), unlike art. 303 where 15 days is enough. -/
theorem stay310_threshold :
    staysTaxEnforcement310 true 15 true = false ∧ staysTaxEnforcement310 true 16 true = true ∧
    suspensionOpen303 0 15 false = true := by
  decide

/-- Source: Lei 35/2004 [corpo] art. 311 n.º 2 (vigor 1900-01-01).
Covered goods are only the permanent residence and the goods indispensable to any household that are in it. -/
def coveredGood311 (isPermanentResidence indispensableForHousehold inThatResidence : Bool) : Bool :=
  isPermanentResidence || (indispensableForHousehold && inThatResidence)

/-- Source: Lei 35/2004 [corpo] art. 311 n.º 1 e 2 (vigor 1900-01-01).
A sale (judicial or not) of seized or pledged goods stays when the debt relates to acquiring those goods, the debtor
proves the default is due to retribution in arrears for more than 15 days, and the good is covered by n.º 2. -/
def staysSale311 (debtForAcquiringTheGood : Bool) (arrearsDays : Nat) (proved : Bool)
    (isPermanentResidence indispensableForHousehold inThatResidence : Bool) : Bool :=
  debtForAcquiringTheGood && decide (15 < arrearsDays) && proved
    && coveredGood311 isPermanentResidence indispensableForHousehold inThatResidence

/-- Source: Lei 35/2004 [corpo] art. 312 (vigor 1900-01-01).
An eviction judgment based on non-payment of rent stays when the debtor proves the default is due to retribution in
arrears for more than 15 days. -/
def staysEviction312 (causeIsUnpaidRent : Bool) (arrearsDays : Nat) (proved : Bool) : Bool :=
  causeIsUnpaidRent && decide (15 < arrearsDays) && proved

/-- An investment property or a good outside the residence is never covered by art. 311. -/
theorem sale311_uncovered :
    staysSale311 true 30 true false true false = false ∧ staysSale311 true 30 true false false true = false := by
  decide

/-! ## Art. 314 -/

/-- Source: Lei 35/2004 [corpo] art. 314 n.º 1 e 2 (vigor 1900-01-01).
Date on which the stay of the proceedings ends, if determined.
* `entitySecuredPayments = false` and the worker received the arrears on `received`: eight days later (n.º 1);
* arrears not received: one year after the start, unless the debtor proves a pending action for payment, in which
  case on the date of coercive payment or of the impossibility of payment (`none` while it has not occurred) (n.º 2). -/
def stayEnd314 (start : Law.Date) (entitySecuredPayments : Bool) (received : Option Law.Date)
    (pendingAction : Bool) (coerciveOrImpossible : Option Law.Date) : Option Law.Date :=
  match received with
  | some r => if entitySecuredPayments then none else some (Law.Date.addDays r 8)
  | none => if pendingAction then coerciveOrImpossible else some (Law.Prazos.addMonths start 12)

/-- Source: Lei 35/2004 [corpo] art. 314 n.º 3 (vigor 1900-01-01).
After the continuation is requested, the debtor has 10 days from notification to prove payment or deposit of the
instalments or rents (in single amount) in arrears. -/
def proofDeadline314 (notifiedDay : Nat) : Nat := notifiedDay + 10

/-- n.º 2: without a pending action the stay always ends within a year. -/
theorem stay314_bounded (start : Law.Date) (sec : Bool) (c : Option Law.Date) :
    stayEnd314 start sec none false c = some (Law.Prazos.addMonths start 12) := by
  simp [stayEnd314]

/-- n.º 2: with a pending action and no payment or impossibility the stay has no end date (it can exceed one year). -/
theorem stay314_open_ended (start : Law.Date) (sec : Bool) :
    stayEnd314 start sec none true none = none := by
  simp [stayEnd314]

/-- Example: stay begun 2024-01-31 and arrears received 2024-02-20 ends 2024-02-28 (8 days later). -/
theorem stay314_example :
    stayEnd314 ⟨2024, 1, 31⟩ false (some ⟨2024, 2, 20⟩) false none = some ⟨2024, 2, 28⟩ := by
  decide

end Law.Acts.Lei_35_2004.P001
