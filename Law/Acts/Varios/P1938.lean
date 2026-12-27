import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1938: DL 3/1974 (sealing of wine products), DL 360/1985 (postage stamps), DL 172-B/1986
# (certificados de aforro), DL 40/1989 (social insurance regime), DL 237/1991 (SACEG, group purchasing),
# DL 74/1993 (ancillary sanctions), DL 412/1993 (JOKER), DL 223/1995 (death subsidy), DL 332/1997 (rental/lending
# rights, temporal application)

## Articles formalized
* DL 3/1974 arts. 16 (free sealing of retail stock; 30-day declaration deadline from publication), 27 (entry into
  force 30 days after publication).
* DL 360/1985 art. 18 (exchange period of at least 30 days; place of exchange; excluded stamps).
* DL 172-B/1986 arts. 5 (minors from 15 years; interdicts/inabilitated), 7 (20-year period for heirs; prescription to
  the Fundo de Regularização da Dívida Pública), 9 (redemption only 3 months after issue; 3-month capitalisation
  periods).
* DL 40/1989 arts. 24 (30-day appraisal), 28 (exam within 30 days; archiving on unjustified absence), 30 (15-day
  report deadline and its alternative start), 47 (garantia periods 72/144/36 months, always required), 48 (30-day
  waiting period).
* DL 237/1991 arts. 9 (forbidden operations; >10 % shareholders etc.), 14 (n.os 3-7: dedicated account, permitted
  debits, 75 % of the proceeds to the groups), 16 (prospectus delivered at least one day before signature; nullity
  not invocable by the SACEG), 28 (entry into force; 6-month / 90-day / 30-day adaptation periods; bar on activity).
* DL 74/1993 art. 4 (ancillary sanctions; one-year maximum for b)-e); custody of seized vehicles).
* DL 412/1993 art. 3 (JOKER revenue: 55 % prizes, 7 % mediators, 2 % to the fund up to 1 000 000 €).
* DL 223/1995 arts. 3 (holders of the death subsidy), 5 (situations keeping the right), 10 (one-year deadline;
  proof of pending action for the art. 2020 CC partner), 11 (contents of the application), 14 (reimbursement of
  funeral expenses), 17 (entry into force 60 days after publication).
* DL 332/1997 art. 11 (effects from 1994-07-01; equitable remuneration for earlier contracts only if exercised by
  1999-01-01).

Nothing triaged (the triage file is empty).

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted; the last day is X + N calendar days (`withinDays`).
  Months/years are added on the calendar with the day clamped to the target month (`addMonths`, `addYears`).
* The last day of DL 40/1989 arts. 24, 28 and 30, DL 223/1995 arts. 10 and 14 n.º 3, DL 237/1991
  art. 28 (also a granted deadline) and DL 332/1997 art. 11 n.º 2 passes from a Sunday or holiday
  (Código Civil, arts. 279 e) and 296). In the other reading the periods of the institution (DL
  40/1989 arts. 24 and 28) count working days (CPA art. 87). «Quinze dias» (DL 40/1989 art. 30)
  are counted as fifteen days; in the other reading (art. 279 d)) they are two weeks.
* Publication dates are the ones in the DB headers of the acts (DL 3/74: 1974-01-08; DL 237/91: 1991-07-02;
  DL 223/95: 1995-09-08).
* DL 3/1974 art. 16: the timely declaration is read as a condition of the free sealing. Its deadline
  (1974-01-08 + 30 days = 1974-02-07) is the same day on which the decree enters into force under art. 27
  (`dl3_1974_declaration_deadline_is_entry_into_force`), so the whole declaration period runs before the decree is
  in force. Spent transitional rule, recorded as a note.
* DL 172-B/1986 art. 7: the heirs keep the values by a request, so the end of the 20 years passes
  from a Sunday or holiday (CC arts. 279 e) and 296). The other reading: a prescription is a
  duration, and its end does not pass.
* DL 172-B/1986 art. 5: majority is not in the text; `isMinor` is an input. Under-15 minors are not given
  self-operation by the article (they act through their legal representatives).
* DL 40/1989 art. 30 n.º 2: when auxiliary elements were requested the 15 days run from the presentation of the last
  one, read literally even if that presentation precedes the end of the observation; then the deadline is earlier
  than under n.º 1 (`dl40_1989_report_alt_start_can_shorten`). Note, not a finding: in practice the elements are
  presented after the observation they serve.
* DL 237/1991 art. 28: the article does not say from when the n.º 2 periods run; the start date is a parameter
  (naturally the entry into force). A pending request to the Banco de Portugal is read as suspending the bar (n.º 5
  bars only from knowledge of a refusal); a granted request replaces the deadline with the one granted.
* DL 237/1991 art. 9 n.º 2: "mais de 10%" is strict (`dl237_1991_ten_percent_cliff`). The relatives' extension is
  read as relatives of the administrators and qualifying shareholders.
* DL 223/1995 art. 3: eligibility is modelled as the union of n.os 1 and 2; the ranking between classes (and
  distribution) is outside this article. N.º 2 b) "familiares previstos no número anterior" is read as the relation
  classes of n.º 1 without their cohabitation/age conditions. N.º 1 d) already covers "outros parentes" without
  conditions, so n.º 2 a) adds nothing for them in this union model (`dl223_1995_other_relatives_n2a_redundant`); it
  only matters if n.º 1 d) is read as a subsidiary class. Note, not a finding.
* DL 223/1995 art. 14 n.º 2: read as reimbursement = death subsidy not awarded − funeral subsidy. The text does not cap
  it at the expenses actually proved (`dl223_1995_reimbursement_not_capped`); recorded as a note on the drafting.
* DL 412/1993 art. 3: amounts are exact (`scaled`, units of 10⁻⁵ cent); the 2 % to the fund is limited per draw by
  the room left below 1 000 000 € (fund balance is an input).
* Judgement facts ("motivo justificado", adequacy, judicial decisions, liquidity compatibility) are `Bool` inputs.

## Findings
None.

## Left out
DL 172-B/1986 art. 7: the suspension and interruption of the prescription are not modelled.
-/

namespace Law.Acts.Varios.P1938

open Law
open Law.Prazos (passaFim)

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- `act` is on or before the last day of a period of `n` days counted from `event` (day of `event` not counted). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-! ## DL 3/1974 -/

/-- Publication of DL 3/74 (Diário do Governo n.º 6/1974, 1974-01-08), from the DB header. -/
def dl3_1974_publication : Date := ⟨1974, 1, 8⟩

/-- Source: DL 3/1974 [corpo] art. 27 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def dl3_1974_entryIntoForce : Date := Date.addDays dl3_1974_publication 30

/-- Source: DL 3/1974 [corpo] art. 16 (vigor 1900-01-01). Last day to tell the J.N.V. or the A.G.A. the number of
containers held at the publication date (30 days from publication). -/
def dl3_1974_declarationDeadline : Date := Date.addDays dl3_1974_publication 30

/-- Source: DL 3/1974 [corpo] art. 16 (vigor 1900-01-01). Retail stock is sealed free of charge if it was on sale at
the retailer at the publication date and the containers were declared within the 30 days. -/
def dl3_1974_freeSealing (onSaleAtPublication : Bool) (declaredOn : Option Date) : Bool :=
  onSaleAtPublication &&
    match declaredOn with
    | some d => withinDays dl3_1974_publication d 30
    | none => false

theorem dl3_1974_declaration_deadline_is_entry_into_force :
    dl3_1974_declarationDeadline = dl3_1974_entryIntoForce ∧ dl3_1974_entryIntoForce = ⟨1974, 2, 7⟩ := by
  decide +kernel

/-! ## DL 360/1985 art. 18 -/

/-- Source: DL 360/1985 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The exchange period fixed by the CTT may not be
shorter than 30 days. -/
def dl360_1985_periodValid (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DL 360/1985 [corpo] art. 18 n.os 2 e 3 (vigor 1900-01-01). A post office may perform the exchange: any
office, unless the locality has more than one and the CTT designated some of them. -/
def dl360_1985_officeMayExchange (officesInLocality : Nat) (cttDesignated officeDesignated : Bool) : Bool :=
  if 1 < officesInLocality && cttDesignated then officeDesignated else true

/-- Source: DL 360/1985 [corpo] art. 18 n.os 1 e 4 (vigor 1900-01-01). A withdrawn stamp is exchanged if presented
within the CTT period, not perforated and not one of art. 7 a)-c). -/
def dl360_1985_exchangeable (withinCttPeriod perforated inArt7abc : Bool) : Bool :=
  withinCttPeriod && !perforated && !inArt7abc

/-! ## DL 172-B/1986 (certificados de aforro) -/

/-- Holder of a certificado de aforro. -/
structure AforroHolder where
  age : Nat
  isMinor : Bool
  judicialTutelageOverCertificates : Bool
  interdictedOrInabilitated : Bool

/-- Source: DL 172-B/1986 [corpo] art. 5 (vigor 1900-01-01). The holder may move the certificates personally:
not if interdicted/inabilitated (n.º 2, only tutors or curators); a minor only from 15 and if not under judicial
tutelage for those certificates (n.º 1). -/
def dl172B_1986_mayOperatePersonally (h : AforroHolder) : Bool :=
  if h.interdictedOrInabilitated then false
  else if h.isMinor then decide (15 ≤ h.age) && !h.judicialTutelageOverCertificates
  else true

theorem dl172B_1986_interdicted_never_personally (h : AforroHolder) (hi : h.interdictedOrInabilitated = true) :
    dl172B_1986_mayOperatePersonally h = false := by
  simp [dl172B_1986_mayOperatePersonally, hi]

/-- Last day for the heirs to request transmission or redemption: 20 years from the death, passed
from a Sunday or holiday.

Source: DL 172-B/1986 [corpo] art. 7 n.º 1 (vigor 2024-11-29);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def dl172bHeirsDeadline (death : Date) : Date := passaFim (addYears death 20)

/-- Outcome of a certificate after the holder's death. -/
inductive HeirOutcome where
  | transmitted
  | redeemedAtCurrentValue
  | pending
  | prescribedToFRDP
  deriving DecidableEq, Repr

/-- Source: DL 172-B/1986 [corpo] art. 7 (vigor 2024-11-29). Request by the heirs (`some (date, wantsTransmission)`)
within 20 years gives transmission or redemption at the value on the redemption date; otherwise, once the period has
run, the reimbursement values are prescribed in favour of the FRDP (n.º 2). A request dated after
`today` does not exist yet. -/
def dl172bHeirOutcome (death today : Date) (request : Option (Date × Bool)) : HeirOutcome :=
  let dl := dl172bHeirsDeadline death
  match request.filter (fun r => decide (r.1 ≤ today)) with
  | some (d, wantsTransmission) =>
      if d ≤ dl then (if wantsTransmission then .transmitted else .redeemedAtCurrentValue)
      else .prescribedToFRDP
  | none => if dl < today then .prescribedToFRDP else .pending

/-- Death on 9 March 2005: the 20 years end on Sunday, 9 March 2025. -/
example :
    dl172bHeirOutcome ⟨2005, 3, 9⟩ ⟨2025, 3, 10⟩ (some (⟨2025, 3, 10⟩, true)) =
      .transmitted ∧
    dl172bHeirOutcome ⟨2005, 3, 9⟩ ⟨2025, 3, 10⟩ none = .pending ∧
    dl172bHeirOutcome ⟨2005, 3, 9⟩ ⟨2025, 3, 11⟩ none = .prescribedToFRDP := by
  decide +kernel

/-- A request dated 2030 has no effect in 2025: the outcome is still open. -/
example : dl172bHeirOutcome ⟨2020, 1, 1⟩ ⟨2025, 1, 1⟩ (some (⟨2030, 1, 1⟩, true)) =
    .pending := by
  decide +kernel

/-- Source: DL 172-B/1986 [corpo] art. 9 n.º 1 (vigor 1900-01-01). A unit may be redeemed only three months after
its issue. -/
def dl172B_1986_mayRedeem (issue t : Date) : Bool := decide (addMonths issue 3 ≤ t)

/-- Source: DL 172-B/1986 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Start of the k-th capitalisation period (k = 0
is the issue date): periods of three months counted from issue. -/
def dl172B_1986_capPeriodStart (issue : Date) (k : Nat) : Date := addMonths issue (3 * k)

/-- The first redemption date is exactly the end of the first capitalisation period. -/
theorem dl172B_1986_redeem_at_first_period_end (issue : Date) :
    dl172B_1986_mayRedeem issue (dl172B_1986_capPeriodStart issue 1) = true := by
  unfold dl172B_1986_mayRedeem dl172B_1986_capPeriodStart
  exact decide_eq_true (Nat.le_refl _)

/-! ## DL 40/1989 -/

/-- Source: DL 40/1989 [corpo] art. 24 (vigor 1900-01-01). The institution appraises a duly instructed application
within 30 days of its presentation, the end passed from a Sunday or holiday. -/
def dl40AppraisalTimely (presented appraised : Date) : Bool :=
  decide (presented ≤ appraised) && decide (appraised ≤ passaFim (presented.addDays 30))

/-- Outcome of the clinical exam step. -/
inductive ExamOutcome where
  | heldOnTime
  | heldLate
  | archived
  | notArchived
  deriving DecidableEq, Repr

/-- Source: DL 40/1989 [corpo] art. 28 n.os 2 e 4 (vigor 1900-01-01). The exam must take place within the 30 days
after receipt of the application, the end passed from a Sunday or holiday; unjustified
non-appearance of the applicant leads to archiving. -/
def dl40ExamOutcome (received examDate : Date) (appeared justifiedAbsence : Bool) : ExamOutcome :=
  if appeared then
    (if received ≤ examDate ∧ examDate ≤ passaFim (received.addDays 30) then .heldOnTime
      else .heldLate)
  else if justifiedAbsence then .notArchived else .archived

/-- The 30 days from 6 February 2026 end on Sunday, 8 March, and pass to the 9th. -/
example : [9, 10].map (fun d => dl40AppraisalTimely ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [9, 10].map (fun d => dl40ExamOutcome ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩ true false) =
      [.heldOnTime, .heldLate] := by
  decide +kernel

/-- Source: DL 40/1989 [corpo] art. 30 (vigor 1900-01-01). Last day to present the clinical report:
15 days from the end of the observation, or, if auxiliary elements were requested, from the
presentation of the last one; the end passes from a Sunday or holiday. -/
def dl40ReportDeadline (observationEnd : Date) (lastElement : Option Date) : Date :=
  match lastElement with
  | some e => passaFim (Date.addDays e 15)
  | none => passaFim (Date.addDays observationEnd 15)

/-- The fifteen days from 21 February 2026 end on Sunday, 8 March, and pass to the 9th. -/
example : dl40ReportDeadline ⟨2026, 2, 21⟩ none = ⟨2026, 3, 9⟩ := by decide +kernel

theorem dl40_1989_report_alt_start_can_shorten :
    dl40ReportDeadline ⟨2024, 3, 31⟩ (some ⟨2024, 3, 1⟩) <
      dl40ReportDeadline ⟨2024, 3, 31⟩ none := by
  decide +kernel

/-- Benefits with a garantia period. -/
inductive Benefit40 where
  | invalidity
  | survivors
  | oldAge
  | deathGrant
  deriving DecidableEq, Repr

/-- Source: DL 40/1989 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Garantia period in months: 72 for invalidity and
survivors' pensions, 144 for old-age pensions, 36 for the death grant. -/
def dl40_1989_garantiaMonths : Benefit40 → Nat
  | .invalidity => 72
  | .survivors => 72
  | .oldAge => 144
  | .deathGrant => 36

/-- Source: DL 40/1989 [corpo] art. 47 (vigor 1900-01-01). The garantia period is always required (n.º 2 excludes
Portaria 615-A/87): eligibility needs at least the months of n.º 1. -/
def dl40_1989_garantiaMet (b : Benefit40) (contributionMonths : Nat) : Bool :=
  decide (dl40_1989_garantiaMonths b ≤ contributionMonths)

theorem dl40_1989_oldAge_strictest (b : Benefit40) (n : Nat) (h : dl40_1989_garantiaMet .oldAge n = true) :
    dl40_1989_garantiaMet b n = true := by
  cases b <;> simp_all [dl40_1989_garantiaMet, dl40_1989_garantiaMonths] <;> omega

/-- Source: DL 40/1989 [corpo] art. 48 (vigor 1900-01-01). The sickness benefit is due from the 31st day (day 1 =
first day of the incapacity) after a 30-day waiting period. -/
def dl40_1989_sicknessDue (day : Nat) : Bool := decide (31 ≤ day)

/-- Days of sickness benefit for an incapacity lasting `len` days. -/
def dl40_1989_paidDays (len : Nat) : Nat := len - 30

theorem dl40_1989_short_illness_unpaid (len : Nat) (h : len ≤ 30) : dl40_1989_paidDays len = 0 := by
  unfold dl40_1989_paidDays; omega

/-! ## DL 237/1991 (SACEG) -/

/-- Operations of a SACEG. -/
inductive SacegOp where
  | borrow
  | grantCredit
  | encumberGroupFunds
  | participateInOwnGroup
  | other
  deriving DecidableEq, Repr

/-- Source: DL 237/1991 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Operations specially forbidden to the SACEG. -/
def dl237_1991_forbiddenOp : SacegOp → Bool
  | .other => false
  | _ => true

/-- Persons connected to a SACEG. `shareMilli` is the share of capital in milli-percent. -/
inductive SacegPerson where
  | administrator
  | shareholder (shareMilli : Nat)
  | controlledBy (p : SacegPerson)
  | spouseOrFirstDegree (p : SacegPerson)
  | outsider

/-- Administrators and shareholders holding more than 10 % of the capital. -/
def dl237_1991_core : SacegPerson → Bool
  | .administrator => true
  | .shareholder s => decide (10000 < s)
  | _ => false

/-- Source: DL 237/1991 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Persons barred from participating in groups the
SACEG manages: administrators, shareholders above 10 %, companies they control directly or indirectly, and their
spouses and relatives or in-laws in the first degree. -/
def dl237_1991_barredParticipant : SacegPerson → Bool
  | .controlledBy p => dl237_1991_core p
  | .spouseOrFirstDegree p => dl237_1991_core p
  | p => dl237_1991_core p

theorem dl237_1991_ten_percent_cliff :
    dl237_1991_barredParticipant (.shareholder 10000) = false ∧
    dl237_1991_barredParticipant (.shareholder 10001) = true := by decide

/-- Purposes for debiting the dedicated group account. -/
inductive DebitPurpose where
  | payGoodsOrServices
  | groupExpensesArt17n3
  | liquidation
  | publicDebtInvestment (liquidityCompatible : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 237/1991 [corpo] art. 14 n.os 3 a 5 (vigor 1900-01-01). Permitted debits of the dedicated account:
paying the goods or services, other group expenses under art. 17 n.º 3, liquidation, or investing treasury surpluses
in public debt with liquidity compatible with the obligations to the participants. -/
def dl237_1991_debitAllowed : DebitPurpose → Bool
  | .payGoodsOrServices => true
  | .groupExpensesArt17n3 => true
  | .liquidation => true
  | .publicDebtInvestment ok => ok
  | .other => false

/-- Source: DL 237/1991 [corpo] art. 14 n.º 7 (vigor 1900-01-01). Share of the investment proceeds allocated to the
group funds: 75 % (exact, units of 10⁻⁵ cent). -/
def dl237_1991_proceedsToGroups (proceeds : Cents) : Int := scaled proceeds 75000

/-- Source: DL 237/1991 [corpo] art. 14 n.º 7 (vigor 1900-01-01). A participant's part of the 75 %, in proportion to
its contributions (integer division, rounding not set by the text). -/
def dl237_1991_participantShare (proceeds contribution totalContributions : Cents) : Int :=
  dl237_1991_proceedsToGroups proceeds * contribution / totalContributions

theorem dl237_1991_saceg_keeps_quarter (p : Cents) :
    scaled p 100000 - dl237_1991_proceedsToGroups p = scaled p 25000 := by
  simp only [dl237_1991_proceedsToGroups, scaled]; omega

/-- Source: DL 237/1991 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The adhesion contract is null unless the prospectus
was delivered at least one day before signature. -/
def dl237_1991_contractNull (delivered : Option Date) (signature : Date) : Bool :=
  match delivered with
  | some d => decide (signature.toDays < d.toDays + 1)
  | none => true

/-- Who invokes the nullity. -/
inductive Invoker where
  | saceg
  | participant
  | other
  deriving DecidableEq, Repr

/-- Source: DL 237/1991 [corpo] art. 16 n.º 3 (vigor 1900-01-01). The nullity of n.º 2 may not be invoked by the
SACEG. -/
def dl237_1991_mayInvokeNullity (delivered : Option Date) (signature : Date) (who : Invoker) : Bool :=
  dl237_1991_contractNull delivered signature && who != .saceg

theorem dl237_1991_same_day_delivery_null (d : Date) : dl237_1991_contractNull (some d) d = true := by
  simp [dl237_1991_contractNull]

/-- Publication of DL 237/91 (DR n.º 149/1991, 1991-07-02), from the DB header. -/
def dl237_1991_publication : Date := ⟨1991, 7, 2⟩

/-- Source: DL 237/1991 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Entry into force the day after publication. -/
def dl237_1991_entryIntoForce : Date := Date.addDays dl237_1991_publication 1

/-- Adaptations of art. 28 n.º 2. -/
inductive Adaptation where
  | transformIntoSA
  | divestBarredPositions
  | depositAccountArt14n3
  deriving DecidableEq, Repr

/-- Source: DL 237/1991 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Default adaptation deadline from the start `t0`:
a) six months, b) 90 days, c) 30 days, the end passed from a Sunday or holiday. -/
def dl237AdaptDeadline (t0 : Date) : Adaptation → Date
  | .transformIntoSA => passaFim (addMonths t0 6)
  | .divestBarredPositions => passaFim (Date.addDays t0 90)
  | .depositAccountArt14n3 => passaFim (Date.addDays t0 30)

/-- State of a reasoned request to the Banco de Portugal. -/
inductive BdPRequest where
  | none
  | pending
  | granted (newDeadline : Date)
  | refused (knownOn : Date)

/-- Source: DL 237/1991 [corpo] art. 28 n.os 2, 3 e 5 (vigor 1900-01-01). An existing SACEG is barred from activity
on `today` if an adaptation is not made and its deadline (default or granted) has passed with no pending request, or
from the day it learns of a refusal. Existing contracts are still performed (n.º 4). -/
def dl237Barred (t0 today : Date) (a : Adaptation) (adapted : Bool) (r : BdPRequest) : Bool :=
  if adapted then false
  else match r with
    | .none => decide (dl237AdaptDeadline t0 a < today)
    | .pending => false
    | .granted dl => decide (passaFim dl < today)
    | .refused k => decide (k ≤ today)

/-- Source: DL 237/1991 [corpo] art. 28 n.º 4 (vigor 1900-01-01). The bar does not prevent the punctual performance
of contracts already concluded. -/
def dl237_1991_mayPerformExistingContracts (_barred : Bool) : Bool := true

/-- 30 days from 5 July 1991 end on Sunday, 4 August: on the 5th there is no bar yet. -/
example : dl237Barred ⟨1991, 7, 5⟩ ⟨1991, 8, 5⟩ .depositAccountArt14n3 false .none =
    false := by
  decide +kernel

theorem dl237_1991_entry_and_deadlines :
    dl237_1991_entryIntoForce = ⟨1991, 7, 3⟩ ∧
    dl237AdaptDeadline dl237_1991_entryIntoForce .transformIntoSA = ⟨1992, 1, 3⟩ ∧
    dl237AdaptDeadline dl237_1991_entryIntoForce .divestBarredPositions = ⟨1991, 10, 1⟩ ∧
    dl237AdaptDeadline dl237_1991_entryIntoForce .depositAccountArt14n3 = ⟨1991, 8, 2⟩ := by
  decide +kernel

/-! ## DL 74/1993 art. 4 -/

/-- Ancillary sanctions of art. 4 n.º 1. -/
inductive Ancillary where
  | vehicleSeizure
  | professionBan
  | fairsBan
  | publicTendersBan
  | closureOrCancellation
  deriving DecidableEq, Repr

/-- Source: DL 74/1993 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Duration (months) admissible for an ancillary
sanction: b) to e) at most one year; the vehicle seizure has no duration (the vehicle stays in custody until the
coima decision is final, then is destroyed or forfeited, n.º 2). -/
def dl74_1993_durationOk : Ancillary → Nat → Bool
  | .vehicleSeizure, _ => true
  | _, months => decide (months ≤ 12)

/-- Fate of a seized vehicle. -/
inductive VehicleFate where
  | inCustody
  | destroyedOrForfeited
  deriving DecidableEq, Repr

/-- Source: DL 74/1993 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The seized vehicle is in the inspecting entity's
custody until the coima decision becomes final; then it is destroyed or transferred to the State. -/
def dl74_1993_vehicleFate (decisionFinal : Bool) : VehicleFate :=
  if decisionFinal then .destroyedOrForfeited else .inCustody

/-- Source: DL 74/1993 [corpo] art. 4 n.os 1 e 4 (vigor 1900-01-01). Ancillary sanctions may be applied according to
gravity, guilt and economic situation (judgement input); when any is applied the decision is published. -/
def dl74_1993_publish (sanctionsApplied : List Ancillary) : Bool := !sanctionsApplied.isEmpty

/-! ## DL 412/1993 art. 3 (JOKER) -/

/-- Source: DL 412/1993 [corpo] art. 3 n.º 3 b) (vigor 2009-08-31). Ceiling of the fund: 1 000 000 € (in units of
10⁻⁵ cent, the unit of `scaled`). -/
def dl412_1993_fundCap : Int := 100000000 * 100000

/-- Source: DL 412/1993 [corpo] art. 3 n.º 2 (vigor 2009-08-31). Prizes: 55 % of the revenue (all admitted stakes). -/
def dl412_1993_prizes (revenue : Cents) : Int := scaled revenue 55000

/-- Source: DL 412/1993 [corpo] art. 3 n.º 3 a) (vigor 2009-08-31). Mediators' remuneration: 7 % of the revenue. -/
def dl412_1993_mediators (revenue : Cents) : Int := scaled revenue 7000

/-- Source: DL 412/1993 [corpo] art. 3 n.º 3 b) (vigor 2009-08-31). Fund contribution per draw: 2 % of the revenue,
until the fund reaches 1 000 000 € (`balance` in units of 10⁻⁵ cent). -/
def dl412_1993_fundContribution (revenue : Cents) (balance : Int) : Int :=
  max 0 (min (scaled revenue 2000) (dl412_1993_fundCap - balance))

theorem dl412_1993_fund_never_exceeds_cap (r : Cents) (b : Int) (hb : b ≤ dl412_1993_fundCap) :
    b + dl412_1993_fundContribution r b ≤ dl412_1993_fundCap := by
  unfold dl412_1993_fundContribution scaled at *; unfold Cents at *; omega

theorem dl412_1993_allocations_at_most_64 (r : Cents) (b : Int) (hr : 0 ≤ r) :
    dl412_1993_prizes r + dl412_1993_mediators r + dl412_1993_fundContribution r b ≤ scaled r 64000 := by
  unfold dl412_1993_prizes dl412_1993_mediators dl412_1993_fundContribution scaled; unfold Cents at *; omega

/-! ## DL 223/1995 (death subsidy) -/

/-- Relation of a claimant to the deceased official. -/
inductive Relation where
  | spouse
  | partnerArt2020
  | descendantLike   -- descendants, adopted, first-degree in-laws (descending), wards, judicially entrusted
  | ascendantLike    -- ascendants, first-degree in-laws (ascending), adopters
  | otherRelative
  deriving DecidableEq, Repr

/-- A claimant of the death subsidy. `income` is monthly income in cents. -/
structure Claimant where
  rel : Relation
  age : Nat
  disabledUnableToWork : Bool
  separated : Bool        -- judicial or de facto separation (spouse)
  cohabiting : Bool       -- comunhão de mesa e habitação at the death
  income : Cents
  provedRegularSupport : Bool

/-- Source: DL 223/1995 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Holders under n.º 1 a) to d). -/
def dl223_1995_n1 (c : Claimant) : Bool :=
  match c.rel with
  | .spouse => !c.separated
  | .partnerArt2020 => c.cohabiting
  | .descendantLike => decide (c.age ≤ 21) || c.disabledUnableToWork
  | .ascendantLike => c.cohabiting
  | .otherRelative => true

/-- Source: DL 223/1995 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Dependent: monthly income not above the index-100
remuneration (parameter) and proof of regular contribution by the deceased. -/
def dl223_1995_dependent (index100 : Cents) (c : Claimant) : Bool :=
  decide (c.income ≤ index100) && c.provedRegularSupport

/-- Source: DL 223/1995 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Additional holders: a) descendants over 21 and other
relatives cohabiting with income not above index 100; b) relatives of the n.º 1 classes who were dependent. -/
def dl223_1995_n2 (index100 : Cents) (c : Claimant) : Bool :=
  let a := ((c.rel == .descendantLike && decide (21 < c.age)) || c.rel == .otherRelative) &&
    c.cohabiting && decide (c.income ≤ index100)
  let b := dl223_1995_dependent index100 c
  a || b

/-- Source: DL 223/1995 [corpo] art. 3 (vigor 1900-01-01). Holder of the right to the death subsidy (union of n.os 1
and 2). -/
def dl223_1995_holder (index100 : Cents) (c : Claimant) : Bool :=
  dl223_1995_n1 c || dl223_1995_n2 index100 c

theorem dl223_1995_other_relatives_n2a_redundant (idx : Cents) (c : Claimant) (h : c.rel = .otherRelative) :
    dl223_1995_holder idx c = true := by
  simp [dl223_1995_holder, dl223_1995_n1, h]

/-- Situations of art. 5 at the date of death. -/
structure NonServiceSituation where
  compulsoryMilitaryService : Bool
  leaveArt43or53or74 : Bool
  notCoveredByOtherScheme : Bool
  leaveArt78or89 : Bool

/-- Source: DL 223/1995 [corpo] art. 5 (vigor 1900-01-01). Family members keep the right although the official was
not in service, in any of the situations a) to d). -/
def dl223_1995_rightKept (s : NonServiceSituation) : Bool :=
  s.compulsoryMilitaryService || s.leaveArt43or53or74 || s.notCoveredByOtherScheme || s.leaveArt78or89

/-- Source: DL 223/1995 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Last day to apply: one year from
the death or, in the art. 12 cases, from the disappearance; the end passes from a Sunday or holiday.
-/
def dl223ApplicationDeadline (deathOrDisappearance : Date) : Date :=
  passaFim (addYears deathOrDisappearance 1)

/-- Source: DL 223/1995 [corpo] art. 10 (vigor 1900-01-01). Application timely; the art. 2020 CC
partner must also prove, within the same year, that the judicial action is pending (n.º 2). -/
def dl223Timely (event applied : Date) (isPartner : Bool)
    (pendingActionProvedOn : Option Date) : Bool :=
  let dl := dl223ApplicationDeadline event
  decide (applied ≤ dl) &&
    (!isPartner || match pendingActionProvedOn with
      | some p => decide (p ≤ dl)
      | none => false)

/-- The year from 8 March 2025 ends on a Sunday: an application of the 9th is in time. -/
example : dl223Timely ⟨2025, 3, 8⟩ ⟨2026, 3, 9⟩ false none = true := by decide +kernel

/-- Source: DL 223/1995 [corpo] art. 11 (vigor 1900-01-01). The application is complete with the death certificate
and the claimant's declaration; a disabled descendant over 21 also proves the disability as for the subsídio mensal
vitalício. -/
def dl223_1995_applicationComplete (c : Claimant) (deathCertificate declaration disabilityProof : Bool) : Bool :=
  deathCertificate && declaration &&
    (!(c.rel == .descendantLike && decide (21 < c.age) && c.disabledUnableToWork) || disabilityProof)

/-- Source: DL 223/1995 [corpo] art. 14 n.os 1 e 2 (vigor 2012-01-01). Reimbursement of funeral expenses when there
is no holder of the death subsidy: paid to whoever proves the expenses; value = death subsidy not awarded minus the
funeral subsidy (`none` if there are holders or no proof). -/
def dl223_1995_funeralReimbursement (holdersExist provedExpenses : Bool) (deathSubsidy funeralSubsidy : Cents) :
    Option Cents :=
  if holdersExist || !provedExpenses then none else some (deathSubsidy - funeralSubsidy)

/-- Source: DL 223/1995 [corpo] art. 14 n.º 3 (vigor 2012-01-01). Last day to request the reimbursement: one year
from the death, passed from a Sunday or holiday. -/
def dl223ReimbursementDeadline (death : Date) : Date := passaFim (addYears death 1)

example : dl223ReimbursementDeadline ⟨2025, 3, 8⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- The amount does not depend on the expenses actually incurred: two claimants with very different proved expenses
receive the same. -/
theorem dl223_1995_reimbursement_not_capped (ds fs : Cents) :
    dl223_1995_funeralReimbursement false true ds fs = some (ds - fs) := by
  simp [dl223_1995_funeralReimbursement]

/-- Publication of DL 223/95 (DR n.º 208/1995, 1995-09-08), from the DB header. -/
def dl223_1995_publication : Date := ⟨1995, 9, 8⟩

/-- Source: DL 223/1995 [corpo] art. 17 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def dl223_1995_entryIntoForce : Date := Date.addDays dl223_1995_publication 60

example : dl223_1995_entryIntoForce = ⟨1995, 11, 7⟩ := by decide +kernel

/-! ## DL 332/1997 art. 11 -/

/-- Source: DL 332/1997 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The decree produces effects from 1994-07-01. -/
def dl332_1997_effectsFrom : Date := ⟨1994, 7, 1⟩

/-- Source: DL 332/1997 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Last day for authors or performers under earlier
contracts to exercise the equitable remuneration right: 1 January 1999, a holiday, so the end
passes. -/
def dl332ExerciseDeadline : Date := passaFim ⟨1999, 1, 1⟩

/-- Source: DL 332/1997 [corpo] art. 11 (vigor 1900-01-01). The equitable remuneration right (arts. 5 n.º 1 and 8)
applies to a contract: for contracts before 1994-07-01 only if exercised (personally or by representatives) by
1999-01-01 (passed from the holiday); otherwise it applies. -/
def dl332RemunerationApplies (contract : Date) (exercisedOn : Option Date) : Bool :=
  if contract < dl332_1997_effectsFrom then
    match exercisedOn with
    | some e => decide (e ≤ dl332ExerciseDeadline)
    | none => false
  else true

/-- 2 January 1999 is a Saturday, neither Sunday nor holiday: the last day. -/
theorem dl332_1997_cliff :
    dl332RemunerationApplies ⟨1994, 6, 30⟩ (some ⟨1999, 1, 2⟩) = true ∧
    dl332RemunerationApplies ⟨1994, 6, 30⟩ (some ⟨1999, 1, 3⟩) = false ∧
    dl332RemunerationApplies ⟨1994, 7, 1⟩ none = true := by decide +kernel

end Law.Acts.Varios.P1938
