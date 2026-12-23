import Law.Common
import Law.Prazos.Counting

/-!
# Varios 1824: ECOMPENSA review, contribuição para o audiovisual, CAB (PREVPAP), traditional knowledge,
# BEP, hormonal substances in livestock, technical posts abroad

## Validity
DL 148/2008 art. 131 n.º 1 h) revoked arts. 6 and 11 of DL 185/2005, from 2008-09-27 (art. 132: 60
days after the publication of 2008-07-29). The DB note on art. 6 says 2008-09-29, and art. 11 is
still printed as in force. For art. 11 this module formalizes the text before the revocation.

## Articles formalized
* DL 150/2019 art. 23: study after 18 months from the first ECOMPENSA credentialing; reassessment within 18 months
  of the study's conclusion.
* Lei 30/2003 art. 1 (n.º 5-6: four-year funding forecast with annual share), art. 2 n.º 3 (borrowing limit of
  30 % of the previous year's contribution, short-term only, unless the shareholder authorizes), art. 5 (who
  liquidates, separate line on the invoice, payment by day 20 of the month after the invoice, no invoice without the
  contribution), art. 6 (monthly transfer of the whole amount by day 24 of the month of payment, no retention).
* Portaria 150/2017 art. 5 (5 days' notice, no special pay), 6 (quorum: majority of members; president votes last),
  11 and 12 (30-day reporting periods; succession of contrato emprego-inserção with gaps up to 60 days),
  13-A (window 6-17 Nov 2017; 10 business days for the services), 14 (2 + 10 business days; flow of the
  CAB opinion and the equal-treatment check), 16 (appointment by 11 May 2017).
* DL 118/2002 art. 3 (protection of traditional knowledge, confidentiality, rights, 50 + 50 years), art. 5
  (10-year registration, renewable while the conditions hold), art. 13 (coima 100-2500 EUR, 30000 EUR for legal
  persons, negligence, 20/10/10/rest split).
* DL 78/2003 art. 8 (mandatory BEP registration, anulabilidade, 2/8/5/5/10 business-day deadlines, display periods),
  art. 13 (BEP running within six months of entry into force).
* DL 185/2005 art. 7 (bars on authorizing hormonal and beta-agonist medicines), 11 (records kept 5 years),
  17 (coima 500-3740 / 44890 EUR, negligence and attempt), 18 (accessory sanctions, 2 years max for b)-f)),
  20 (10/10/20/60 split), 21 (exclusion from bovine premiums for the calendar year, up to 5 years on recidivism).
* DL 127/2010 art. 7: recruitment requirements for technical posts (9/6/4/3/2 years; press-area route for
  non-graduates; military rank and CPOS; translators).

## Modelling choices and readings
* Day counts are `Date.toDays` numbers and use `Law.Prazos.addC` over a calendar `Cal`; "dias úteis" are
  `Cal.biz`. Where the Portaria says "30 dias" without qualification, `periodEnd` has a flag for business days
  (CPA reading) vs continuous days; `businessReading_ge` shows the business reading never ends earlier.
* Lei 30/2003 art. 2 n.º 3: read as "allowed only if short-term AND within 30 %, unless authorized". Whether the
  30 % ceiling is per loan or on the outstanding total is not said: flag `cumulative`; `cumulative_stricter`.
* Lei 30/2003 art. 6 n.º 2 "até ao dia 24 do respetivo mês de pagamento" is read as the calendar month in which the
  liquidating company paid the contribution under art. 5 n.º 4.
* Portaria 150/2017 art. 12: the function's duration includes interruptions of at most 60 days between successive
  contracts (`chainDuration`); an interruption of 61 days starts a new chain (`interruption_cliff`).
* DL 118/2002 art. 3 n.º 4 says "não tenham sido objecto de utilização em actividades industriais OU não sejam
  objecto de conhecimento público". Literal "ou" (either condition suffices) vs the conjunctive reading:
  `novelty_readings_differ`. Not reported as a finding: the conjunctive reading is the evident intent and the
  literal one only widens who gets the n.º 4 rights; noted here.
* DL 118/2002 art. 3 n.º 3: confidentiality limits protection to unfair acquisition by third parties
  (`tkProtectedAgainst`). n.º 7 does not apply art. 5 to traditional knowledge, so the 50 + 50-year term of n.º 6
  (not the renewable 10-year term) governs it (`tk_term_max`).
* DL 127/2010 art. 7 n.º 2: "conselheiro técnico ou de adido ... nove anos ou a seis anos, respectivamente";
  "adido" is read as any of the three adido posts; the non-graduate route is never shorter
  (`nonGraduate_never_shorter`). n.º 3: the CPOS is read as required for both ranks.
* Coimas in cents; rates in milli-percent.

## Findings
* `transfer_deadline_before_payment` (depends on the reading): Lei 30/2003 art. 6 n.º 2 sets the
  transfer of the contribution «até ao dia 24 do respetivo mês de pagamento», while art. 5 n.º 4
  lets the companies pay on any day «até ao dia 20 do mês seguinte ao da emissão da fatura». If the
  «mês de pagamento» is the month in which the company actually pays (`transferDeadline`), a payment
  made on days 25-31 of a month (lawful: e.g. invoice of 5 January paid on 28 January) has a
  transfer deadline (24 January) that precedes the payment itself, so the rule cannot be complied
  with for those receipts. If it is the month in which the period to pay ends, day 24 always comes
  after day 20 and the defect disappears: `transfer_slack_on_deadline` shows the 4 days left. The
  law does not define the expression.

## Notes (not findings)
* Lei 30/2003 art. 5 n.º 4 tells the companies to inform "RTP, S. A.", while art. 6 n.º 1 assigns the revenue to
  "RTP, SGPS, S. A."; different entities, no computable conflict.
* DL 118/2002 art. 3 n.º 4 iii) is an exclusion listed as if it were a right (drafting slip).
* DL 185/2005 art. 17 n.º 1 f) "colocação no mercado ou transformada" is garbled but its meaning is clear.

## Left out
Purely organisational content: who carries out the ECOMPENSA study, the external audit (Lei 30/2003 art. 2 n.º 2),
the fixed retention per invoice (art. 5 n.º 3: set by despacho, a parameter), the subsidiary general tax law
(art. 5 n.º 5), the experts the CAB president may call, the competences of DRA / DGPC, the portaria of record
models (DL 185/2005 art. 11 n.º 3), and the content of the posts in DL 127/2010.
-/

namespace Law.Acts.Varios.P1824

open Law Law.Prazos

/-! ## Shared helpers -/

/-- End of a period of `n` days after day `s`: business days (`Cal.biz`) or continuous days. -/
def periodEnd (C : Cal) (business : Bool) (s n : Nat) : Nat :=
  if business then addC C.biz s n else s + n

theorem businessReading_ge (C : Cal) (s n : Nat) : periodEnd C false s n ≤ periodEnd C true s n := by
  unfold periodEnd
  have h := addC_sub C.biz (fun _ => true) (fun _ _ => rfl) s n
  rw [addC_all] at h
  simpa using h

/-- An amount `x` is within `r` (milli-percent) of `base`. -/
def withinRate (x base : Cents) (r : Rate) : Bool := decide (x * 100000 ≤ r * base)

/-! ## DL 150/2019 art. 23 -/

/-- Source: DL 150/2019 [corpo] art. 23 n.º 1 (vigor 1900-01-01). The study is carried out once 18 months have
elapsed since the first credentialing of an ECOMPENSA platform. -/
def studyMayStart (firstCredential today : Date) : Bool := decide (addMonths firstCredential 18 ≤ today)

/-- Source: DL 150/2019 [corpo] art. 23 n.º 2 (vigor 1900-01-01). The regime is reassessed within 18 months of the
conclusion of the study. -/
def reassessmentDeadline (studyConcluded : Date) : Date := addMonths studyConcluded 18

/-! ## Lei 30/2003 -/

/-- Source: Lei 30/2003 [corpo] art. 1 n.º 5 e 6 (vigor 2014-01-01). The funding forecast covers four years and
identifies the total cost and the annual share; valid iff four annual shares adding up to the total. -/
def forecastValid (annual : List Cents) (total : Cents) : Bool :=
  annual.length == 4 && annual.foldl (· + ·) 0 == total

/-- Source: Lei 30/2003 [corpo] art. 2 n.º 3 (vigor 2014-01-01). Borrowing ceiling: 30 % of the contribution
collected in the previous year (milli-percent). -/
def loanCeilingRate : Rate := 30000

/-- Source: Lei 30/2003 [corpo] art. 2 n.º 3 (vigor 2014-01-01). A concessionaire may borrow without express
authorization of the shareholder only for short-term financing and up to 30 % of the previous year's contribution;
`cumulative` applies the ceiling to outstanding debt plus the new loan, otherwise to the loan alone. -/
def loanAllowed (authorized shortTerm cumulative : Bool) (outstanding amount prevYearCAV : Cents) : Bool :=
  authorized ||
    (shortTerm && withinRate (if cumulative then outstanding + amount else amount) prevYearCAV loanCeilingRate)

theorem cumulative_stricter (a s : Bool) (o x p : Cents) (ho : 0 ≤ o) :
    loanAllowed a s true o x p = true → loanAllowed a s false o x p = true := by
  unfold loanAllowed withinRate loanCeilingRate
  cases a <;> cases s <;> simp
  intro h
  simp only [Cents] at *
  omega

/-- Source: Lei 30/2003 [corpo] art. 5 n.º 1, 2 e 6 (vigor 2017-01-01). An electricity invoice is lawful only if
the contribution was added to the price and shown as a separate line. -/
def invoiceLawful (contributionAdded shownSeparately : Bool) : Bool := contributionAdded && shownSeparately

/-- Source: Lei 30/2003 [corpo] art. 5 n.º 4 (vigor 2017-01-01). Payment of the contribution by the liquidating
company: by day 20 of the month following the issue of the electricity invoice. -/
def cavPaymentDeadline (invoice : Date) : Date :=
  if invoice.m = 12 then ⟨invoice.y + 1, 1, 20⟩ else ⟨invoice.y, invoice.m + 1, 20⟩

/-- Source: Lei 30/2003 [corpo] art. 5 n.º 3 (vigor 2017-01-01). The company keeps a fixed amount per invoice
collected (set by despacho, a parameter) and pays over the rest. -/
def cavPaidOver (collected retentionPerInvoice : Cents) (invoices : Nat) : Cents :=
  collected - retentionPerInvoice * invoices

theorem payment_deadline_after_invoice (t : Date) (hd : t.d ≤ 31) :
    t < cavPaymentDeadline t := by
  unfold cavPaymentDeadline
  split <;> (show Date.key _ < Date.key _; simp [Date.key]; omega)

/-- Source: Lei 30/2003 [corpo] art. 6 n.º 2 (vigor 2018-01-01). Transfer to RTP, SGPS by day 24 of the month in
which the contribution was paid. -/
def transferDeadline (payment : Date) : Date := ⟨payment.y, payment.m, 24⟩

/-- Source: Lei 30/2003 [corpo] art. 6 n.º 1 e 2 (vigor 2018-01-01). The whole revenue is transferred, with no
cativação, retention or compensation: the amount due equals the amount received. -/
def transferDue (received : Cents) : Cents := received

/-- Source: Lei 30/2003 [corpo] art. 6 n.º 2 (vigor 2018-01-01). The monthly transfer is timely and complete. -/
def transferCompliant (payment transfer : Date) (received transferred : Cents) : Bool :=
  decide (transfer ≤ transferDeadline payment) && transferred == transferDue received

/-- Finding (depends on the reading): if the «mês de pagamento» is the month of the actual payment,
a payment on day 25 or later has a transfer deadline before the payment. If it is the month in which
the period to pay ends, it does not. -/
theorem transfer_deadline_before_payment (p : Date) (h : 24 < p.d) : transferDeadline p < p := by
  show Date.key _ < Date.key _; simp [transferDeadline, Date.key]; omega

/-- Such a payment is lawful under art. 5 n.º 4: an invoice of 5 Jan 2027 paid on 28 Jan 2027. -/
theorem late_month_payment_lawful :
    (⟨2027, 1, 28⟩ : Date) ≤ cavPaymentDeadline ⟨2027, 1, 5⟩ ∧
    transferDeadline ⟨2027, 1, 28⟩ < (⟨2027, 1, 28⟩ : Date) := by decide

/-- Counted from the end of the period to pay, the transfer deadline always leaves 4 days. -/
theorem transfer_slack_on_deadline (t : Date) :
    (transferDeadline (cavPaymentDeadline t)).d = (cavPaymentDeadline t).d + 4 := by
  unfold cavPaymentDeadline transferDeadline; split <;> rfl

/-! ## Portaria 150/2017 -/

/-- Source: Portaria 150/2017 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Convocation (or approved calendar) at least
5 consecutive days before the meeting (day numbers). -/
def convocationValid (convocation meeting : Nat) : Bool := decide (convocation + 5 ≤ meeting)

/-- Source: Portaria 150/2017 [decreto] art. 5 n.º 4 (vigor 1900-01-01). CAB members receive no special pay. -/
def cabSpecialPay : Cents := 0

/-- Source: Portaria 150/2017 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The CAB meets and deliberates only with
the majority of its members present. -/
def cabQuorum (members present : Nat) : Bool := decide (members < 2 * present)

theorem cabQuorum_iff (n p : Nat) : cabQuorum n p = true ↔ n / 2 + 1 ≤ p := by
  unfold cabQuorum; simp; omega

/-- Source: Portaria 150/2017 [decreto] art. 6 n.º 2 (vigor 1900-01-01). One vote per member; the other members
vote first and the president last. -/
def votingOrderValid (order : List Nat) (president : Nat) : Bool :=
  decide order.Nodup && order.getLast? == some president && !(order.dropLast.contains president)

/-- Source: Portaria 150/2017 [decreto] art. 11 (vigor 1900-01-01). Report of situations not covered by a request:
within 30 days after the end of the period of art. 10 n.º 1 (a parameter). -/
def otherSituationsDeadline (C : Cal) (business : Bool) (art10End : Nat) : Nat := periodEnd C business art10End 30

/-- Source: Portaria 150/2017 [decreto] art. 12 (vigor 1900-01-01). Report of functions held under contrato
emprego-inserção: within 30 days after the entry into force of the portaria. -/
def ceiDeadline (C : Cal) (business : Bool) (entryIntoForce : Nat) : Nat := periodEnd C business entryIntoForce 30

/-- Source: Portaria 150/2017 [decreto] art. 12 (vigor 1900-01-01). Duration of the functions (days), including
interruptions of not more than 60 days between successive contracts for the same functions; contracts are
`(first day, last day)` in order; the result is the chain ending with the last contract. -/
def chainDuration : List (Nat × Nat) → Nat
  | [] => 0
  | (s, e) :: rest => go s e rest
where
  /-- Current chain from `s` to `e`, followed by the remaining contracts. -/
  go (s e : Nat) : List (Nat × Nat) → Nat
    | [] => e + 1 - s
    | (s', e') :: rest => if s' - e - 1 ≤ 60 then go s e' rest else go s' e' rest

theorem interruption_cliff :
    chainDuration [(0, 99), (160, 199)] = 200 ∧ chainDuration [(0, 99), (161, 199)] = 39 := by decide

/-- Source: Portaria 150/2017 [decreto] art. 13-A n.º 1 e 2 (vigor 2017-11-04). Complementary requests and union
communications: from 6 to 17 November 2017. -/
def complementaryWindow (t : Date) : Bool := decide (⟨2017, 11, 6⟩ ≤ t) && decide (t ≤ ⟨2017, 11, 17⟩)

/-- Source: Portaria 150/2017 [decreto] art. 13-A n.º 3 e 4 (vigor 2017-11-04). The heads of services submit to the
CAB within 10 business days after the end of the n.º 1 window. -/
def complementaryServicesDeadline (C : Cal) : Nat := addC C.biz (Date.toDays ⟨2017, 11, 17⟩) 10

theorem complementary_deadline_2017 :
    complementaryServicesDeadline pt = Date.toDays ⟨2017, 12, 4⟩ := by decide

/-- Source: Portaria 150/2017 [decreto] art. 14 n.º 1 (vigor 2017-11-04). The president requests the information
within 2 business days of receiving the request. -/
def infoRequestDeadline (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 2

/-- Source: Portaria 150/2017 [decreto] art. 14 n.º 1 e 6 (vigor 2017-11-04). The head of service answers within
10 business days (of the president's request, or of the equal-treatment request of n.º 5). -/
def leaderAnswerDeadline (C : Cal) (request : Nat) : Nat := addC C.biz request 10

/-- If the president uses the full 2 days, the answer is due 12 business days after receipt. -/
theorem infoDue_total (C : Cal) (r : Nat) :
    leaderAnswerDeadline C (infoRequestDeadline C r) = addC C.biz r 12 := by
  unfold leaderAnswerDeadline infoRequestDeadline; rw [← addC_add]

/-- Source: Portaria 150/2017 [decreto] art. 14 n.º 3-5 (vigor 2017-11-04). After its opinion: the CAB assesses
the adequacy of the bond iff it found a permanent need; it must request the equal-treatment check iff it found a
permanent need although the head of service reported a temporary one. -/
def cabSteps (cabFindsPermanent leaderSaidTemporary : Bool) : Bool × Bool :=
  (cabFindsPermanent, cabFindsPermanent && leaderSaidTemporary)

theorem equalTreatment_implies_adequacy (a b : Bool) : (cabSteps a b).2 = true → (cabSteps a b).1 = true := by
  cases a <;> simp [cabSteps]

/-- Source: Portaria 150/2017 [decreto] art. 16 n.º 1-3 (vigor 1900-01-01). Members of n.º 1 are appointed by
11 May 2017; members of art. 4 n.º 1 d) and n.º 2 b) together with the first information under art. 11, 12 or 14. -/
def appointmentTimely (withFirstInfoGroup : Bool) (appointed : Date) (togetherWithFirstInfo : Bool) : Bool :=
  if withFirstInfoGroup then togetherWithFirstInfo else decide (appointed ≤ ⟨2017, 5, 11⟩)

/-! ## DL 118/2002 -/

/-- Source: DL 118/2002 [corpo] art. 3 n.º 2 e 3 (vigor 1900-01-01). Traditional knowledge is protected against a
given use iff identified, described and registered in the RRGV with a reproducible description; if kept confidential,
only against acquisition by unfair means. -/
def tkProtectedAgainst (registered reproducible confidential unfairAcquisition : Bool) : Bool :=
  registered && reproducible && (!confidential || unfairAcquisition)

/-- Source: DL 118/2002 [corpo] art. 3 n.º 4 (vigor 1900-01-01). The registration grants the rights of i)-ii)
if the knowledge was not used industrially or was not public outside the community by the request (`literalOr`:
either suffices; otherwise both are required), and is not covered by a specific industrial property registration. -/
def tkRights (literalOr usedIndustrially publicOutside ipRegistered : Bool) : Bool :=
  (if literalOr then (!usedIndustrially || !publicOutside) else (!usedIndustrially && !publicOutside)) &&
    !ipRegistered

theorem novelty_readings_differ :
    tkRights true true false false = true ∧ tkRights false true false false = false := by decide

/-- Source: DL 118/2002 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Registration of traditional knowledge: 50 years from
the request, extendable once by an identical period. -/
def tkExpiry (request : Date) (extended : Bool) : Date :=
  addMonths request (if extended then 1200 else 600)

theorem tk_term_max (e : Bool) : (if e then 1200 else 600) ≤ 1200 := by cases e <;> decide

/-- Source: DL 118/2002 [corpo] art. 5 (vigor 1900-01-01). Registration valid for 10 years, renewed for equal periods
while the conditions hold, otherwise it lapses: expiry after `renewals` renewals. -/
def registrationExpiry (grant : Date) (renewals : Nat) : Date := addMonths grant (120 * (renewals + 1))

/-- Source: DL 118/2002 [corpo] art. 5 (vigor 1900-01-01). A renewal is granted only if the conditions still hold. -/
def renewalGranted (conditionsHold : Bool) : Bool := conditionsHold

/-- Source: DL 118/2002 [corpo] art. 13 n.º 1 e 3 (vigor 1900-01-01). Coima frame: 100 to 2500 EUR; for legal persons
the maximum rises to 30000 EUR. -/
def tkCoimaFrame (legalPerson : Bool) : Cents × Cents := (10000, if legalPerson then 3000000 else 250000)

/-- Source: DL 118/2002 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Negligence is punishable. -/
def tkPunishable (intent negligence : Bool) : Bool := intent || negligence

/-- Source: DL 118/2002 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Split of the coimas (milli-percent): DGPC 20 %,
INIA 10 %, DRA 10 %, the rest to the State. -/
def tkSplit : Rate × Rate × Rate × Rate := (20000, 10000, 10000, 100000 - 20000 - 10000 - 10000)

theorem tkSplit_state : tkSplit.2.2.2 = 60000 := by decide

/-! ## DL 78/2003 -/

/-- Items of the BEP (art. 4 n.º 1 a)-i)). -/
inductive BepItem | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: DL 78/2003 [corpo] art. 8 n.º 1 e 2 (vigor 2008-03-11). Registration is mandatory for items b)-g), and
for item a) when it is published in the media. -/
def bepMandatory (it : BepItem) (mediaPublished : Bool) : Bool :=
  match it with
  | .a => mediaPublished
  | .b | .c | .d | .e | .f | .g => true
  | .h | .i => false

/-- Source: DL 78/2003 [corpo] art. 8 n.º 3 e 4 (vigor 2008-03-11). An external recruitment (or an open-ended one
skipping the special-mobility formalities) made without the mandatory registration is voidable. -/
def recruitmentVoidable (external mandatory registered skippedMobility openEnded : Bool) : Bool :=
  (external && mandatory && !registered) || (openEnded && skippedMobility)

/-- Source: DL 78/2003 [corpo] art. 8 n.º 5 (vigor 2008-03-11). Job offers are entered in the BEP by the 2nd business
day after the publication or other triggering event. -/
def bepEntryDeadline (C : Cal) (trigger : Nat) : Nat := addC C.biz trigger 2

/-- Source: DL 78/2003 [corpo] art. 8 n.º 6, 7, 8 e 11 (vigor 2008-03-11). Other BEP deadlines in business days:
staff of item f) 8 days from publication of the placement; updates 5 days from knowledge; lists of item g) 5 days
from the start of the extinction; report of recruitments to GeRAP within 10 days. -/
inductive BepTask | staffF | update | listsG | reportGeRAP
  deriving DecidableEq, Repr

/-- Source: DL 78/2003 [corpo] art. 8 n.º 6, 7, 8 e 11 (vigor 2008-03-11). Number of business days per task. -/
def bepTaskDays : BepTask → Nat
  | .staffF => 8 | .update => 5 | .listsG => 5 | .reportGeRAP => 10

/-- Source: DL 78/2003 [corpo] art. 8 n.º 6, 7, 8 e 11 (vigor 2008-03-11). Deadline of a task. -/
def bepTaskDeadline (C : Cal) (t : BepTask) (trigger : Nat) : Nat := addC C.biz trigger (bepTaskDays t)

/-- How long information stays in the BEP. -/
inductive Display | untilCandidacyEnd | whileAvailable | days (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 78/2003 [corpo] art. 8 n.º 9 e 10 (vigor 2008-03-11). Display period: the candidacy period for item d)
and for contests and selection procedures; while the availability lasts for items e)-g); 90 consecutive days
otherwise (renewable; earlier removal allowed). -/
def bepDisplay (it : BepItem) (isContest : Bool) : Display :=
  match it with
  | .d => .untilCandidacyEnd
  | .e | .f | .g => .whileAvailable
  | _ => if isContest then .untilCandidacyEnd else .days 90

/-- Source: DL 78/2003 [corpo] art. 13 (vigor 2008-03-11). The BEP starts operating within six months of the entry
into force of the decree-law. -/
def bepStartDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 6

/-! ## DL 185/2005 -/

/-- Features of a veterinary medicine for art. 7 n.º 2. -/
structure VetMedicine where
  hormonal : Bool
  depot : Bool
  safetyIntervalDays : Nat
  preReg2309 : Bool
  conditionsUnknown : Bool
  noReagents : Bool
  betaAgonist : Bool
  deriving DecidableEq, Repr

/-- Source: DL 185/2005 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Administration cannot be authorized: hormonal
medicines with depot products, safety interval over 15 days, authorized before Reg. 2309/93, unknown conditions of
use or no reagents; beta-agonists with safety interval over 28 days. -/
def authorizationBarred (v : VetMedicine) : Bool :=
  (v.hormonal && (v.depot || decide (15 < v.safetyIntervalDays) || v.preReg2309 || v.conditionsUnknown ||
    v.noReagents)) ||
  (v.betaAgonist && decide (28 < v.safetyIntervalDays))

/-- Source: DL 185/2005 [decreto] art. 11 n.º 1 e 2 (vigor 1900-01-01). Entities acquiring, producing or trading the
listed substances (or making medicines from them) keep a chronological record for five years. -/
def recordKeptUntil (entry : Date) : Date := addMonths entry 60

/-- Source: DL 185/2005 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Coima frame: 500 EUR to 3740 EUR (natural
person) or 44890 EUR (legal person). -/
def vetCoimaFrame (legalPerson : Bool) : Cents × Cents := (50000, if legalPerson then 4489000 else 374000)

/-- Source: DL 185/2005 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Negligence and attempt are always punished. -/
def vetPunishable (intentConsummated negligence attempt : Bool) : Bool := intentConsummated || negligence || attempt

/-- Accessory sanctions of art. 18 n.º 1 a)-f). -/
inductive Accessory | loss | interdiction | subsidy | fairs | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 185/2005 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Maximum duration in months from the final
decision: 24 months for b)-f); none for the loss of animals or objects (a). -/
def accessoryMaxMonths : Accessory → Option Nat
  | .loss => none
  | _ => some 24

/-- Source: DL 185/2005 [decreto] art. 20 (vigor 1900-01-01). Split of the coimas (milli-percent): 10 % to the
entity that drew up the report, 10 % to the one that investigated, 20 % to the one that applied the coima, 60 % to
the State. -/
def vetSplit : Rate × Rate × Rate × Rate := (10000, 10000, 20000, 60000)

theorem vetSplit_total : vetSplit.1 + vetSplit.2.1 + vetSplit.2.2.1 + vetSplit.2.2.2 = 100000 := by decide

/-- Source: DL 185/2005 [decreto] art. 21 n.º 1-3 (vigor 1900-01-01). Exclusion of a bovine producer from the
premiums: the calendar year of the facts (residues / illegal substance found, or obstruction of controls); on
recidivism the period may be increased up to five years from the year of recidivism (`extraYears`, capped). -/
def excludedYear (triggered : Bool) (factYear : Nat) (recidivism : Bool) (extraYears year : Nat) : Bool :=
  triggered &&
    (year == factYear || (recidivism && decide (factYear ≤ year ∧ year < factYear + min extraYears 5)))

theorem exclusion_at_most_five_years (r : Bool) (f k y : Nat) (h : f + 5 ≤ y) :
    excludedYear true f r k y = false := by
  unfold excludedYear; cases r <;> simp <;> omega

/-! ## DL 127/2010 art. 7 -/

/-- Posts of art. 4 n.º 3 a)-e). -/
inductive TechPost | conselheiroPrincipal | conselheiro | adidoPrincipal | adido | adidoEspecializado
  deriving DecidableEq, Repr

/-- Source: DL 127/2010 [decreto] art. 7 n.º 1 (vigor 2012-07-01). Minimum professional experience (years) for
graduates. -/
def minExperience : TechPost → Nat
  | .conselheiroPrincipal => 9 | .conselheiro => 6 | .adidoPrincipal => 4 | .adido => 3 | .adidoEspecializado => 2

/-- Source: DL 127/2010 [decreto] art. 7 n.º 2 (vigor 2012-07-01). Press area, non-graduates: conselheiro técnico
9 years, adido 6 years; no route for conselheiro técnico principal. -/
def pressNonGraduateExperience : TechPost → Option Nat
  | .conselheiroPrincipal => none
  | .conselheiro => some 9
  | _ => some 6

/-- Source: DL 127/2010 [decreto] art. 7 n.º 1 e 2 (vigor 2012-07-01). Eligibility for a technical post. -/
def techEligible (p : TechPost) (graduate adequateCV pressArea : Bool) (years : Nat) : Bool :=
  adequateCV &&
    ((graduate && decide (minExperience p ≤ years)) ||
     (!graduate && pressArea &&
        match pressNonGraduateExperience p with
        | some k => decide (k ≤ years)
        | none => false))

theorem nonGraduate_never_shorter (p : TechPost) (k : Nat) (h : pressNonGraduateExperience p = some k) :
    minExperience p ≤ k := by
  cases p <;> simp [pressNonGraduateExperience, minExperience] at * <;> omega

/-- Source: DL 127/2010 [decreto] art. 7 n.º 3 (vigor 2012-07-01). Military posts: career officers with rank not
below primeiro-tenente or capitão, with the CPOS. -/
def militaryEligible (careerOfficer rankAtLeastCaptain hasCPOS : Bool) : Bool :=
  careerOfficer && rankAtLeastCaptain && hasCPOS

/-- Source: DL 127/2010 [decreto] art. 7 n.º 5 (vigor 2012-07-01). Translator/interpreter: compulsory schooling and
proven written and spoken command of the host country's language. -/
def translatorEligible (compulsorySchooling languageCommand : Bool) : Bool := compulsorySchooling && languageCommand

end Law.Acts.Varios.P1824
