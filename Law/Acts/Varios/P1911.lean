import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1911: DLR 12/2021/M (Provedor dos animais, Madeira), DL 97/84 (jams labelling),
# DL 352/86 (carriage of goods by sea), DL 302/90 (coastal strip), DL 229/95 (VAT refunds),
# DL 173/97 (Porto/Douro wine fees), DL 73/99 (late-payment interest on public debts)

## Articles formalized
* DLR 12/2021/M arts. 21 (n.º 2: 20-day answer, reasons owed only on non-acceptance; n.º 3 communication of
  conclusions), 23 (annual report on the previous civil year, presented by 31 March of the next year).
* DL 97/84 arts. 10 (descending order of weight; «frutos» from 3 species; beetroot-juice mention; E 300 does not ground
  a vitamin C claim; SO₂ omission up to 10 mg/kg; dried-fruit mention unless freeze-dried), 11 (fruit content net of
  extract water; ±3 % refractometric tolerance; fridge mention under 63 % soluble dry matter), 14 (entry into force one
  year after publication, 1985-03-28).
* DL 352/86 arts. 19 (20 + 20 days, or announcements on two consecutive days; extrajudicial sale; remainder deposited),
  21 (notice within 15 days of arrival; no immobilisation damages if goods kept aboard; action within 30 days of the
  notice), 27 (nullity of clauses; two-year period from knowledge), 33 (entry into force 30 days after publication,
  1986-11-20).
* DL 302/90 arts. 6 (coima frame from 200 000$00 to the general maximum; attempt and negligence; 60/40 split), 8
  (demolition deadline ≥ 90 days; substitute execution; 20-day voluntary payment), 13 (exclusions a), b)).
* DL 229/95 art. 15 (transfer to a valid account in PT/EU/EEA, else IGCP cheque valid 60 days).
* DL 173/97 arts. 4 (liquidation moments; end-of-semester payment; simplified declaration by day 15, payment within
  5 business days), 7 (20 % down payment, remainder by the date in the comunicado de vindima), 8 (year-end settlement
  IVP/CIRDD), 10 (15-day payment notice before tax execution; contra-ordenação facts).
* DL 73/99 arts. 3 (rate = mean of the 12 monthly 12-month EURIBOR means + 5 pp; halved for secured debts; covered
  amount; cumulative conditions for a ministerial reduction and its n.º 7 extension), 4 (5-year / 8-year look-back,
  suspension periods, month of payment not counted in tax execution), 5, 6, 7 (5 € thresholds, 5-year annulment
  window), 9 (3 pp / 6 pp reduction for instalment plans; readjustment from the 25th instalment).

Triaged: DL 73/99 art. 10 (euro/escudo transition, spent on 2001-12-31).

## Modelling choices and readings
* "No prazo de N dias a contar de X": the day of X is not counted; the last day is X + N calendar days
  (`withinDays`). DLR 12/2021/M art. 21 does not itself say how its 20 days are counted, so there the elapsed days are
  an input counted by whatever rule applies. DL 173/97 art. 4 n.º 2 uses business days: the calendar is an input `isBD`.
* Years and months are added on the calendar, the day clamped to the target month (`addMonths`).
* DL 352/86 art. 21 n.º 6: the end of the period to sue passes from a Sunday, a holiday or the
  judicial holidays (Código Civil, arts. 279 e) and 296). The other periods in days are nominal,
  with that of the notice of n.º 2. The other reading: the application may be filed during the
  judicial holidays, so they are not equated to Sundays.
* DL 352/86 art. 19 n.º 1: «fixando-lhe mais vinte dias» counted from the notification date (an input).
* DL 352/86 art. 19 n.º 3: proceeds pay freight (if owed) and expenses; what happens if they do not suffice is not
  stated; the remainder is floored at 0.
* DL 302/90 art. 6: the coima minimum is kept in escudos (no conversion is read here); the general-regime maximum is a
  parameter. The 60 % State share is exact integer division with the entities taking the rest.
* DL 302/90 art. 13: the act's entry-into-force date is not in the DB (no such article), so it is a parameter.
  «há mais de seis meses» = execution started strictly more than six calendar months before that date.
* DL 97/84 art. 11 b): «tolerância de (mais ou menos) 3 %» is read in two ways, absolute (3 points of the
  refractometric %) and relative (3 % of the declared value); `art11b_readings_differ` shows they differ.
* DL 73/99 art. 3 n.º 2: the rate is kept exact as 12 × rate (no rounding rule in the text). N.º 5: the covered amount
  is capped at the debt (reading); interest = covered part at half rate + rest at full rate.
* DL 73/99 art. 4: the look-back window starts N years before the payment date, pushed back by the suspended days;
  in tax execution only days before the first day of the payment month count.
* Judgement facts ("motivo imputável aos serviços", "plano considerado exequível", "quando for caso disso") are
  `Bool` inputs.

## Findings
* DL 73/99 [corpo] art. 3 n.º 7: «A faculdade prevista no n.º 5 é extensiva [...] às situações em
  que o devedor [...] não tenha acesso a procedimento conducente à celebração de contrato de
  consolidação financeira [...] ou a processo especial de recuperação de empresas». N.º 5 grants no
  faculty (it only says how the amount covered by real guarantees is determined); the ministerial
  reduction is in n.º 6. Only the reference is wrong: Lei 3-B/2010 art. 165 renumbered the article
  («6 - (Anterior n.º 5.)», «7 - (Anterior n.º 6.)») and did not update it. The rule is the one with
  n.º 6: those debtors can get the reduction. `art3_n7_readings_differ` compares it with the letter
  alone.

## Notes (not findings)
* DL 73/99 art. 9 n.º 4 cites «n.os 5 e 6 do artigo 3.º» for the reduction and its extension, now
  n.os 6 and 7: the same renumbering by Lei 3-B/2010 art. 165. Transitional and spent, so a note.
* DL 73/99 art. 9 n.º 1 gives the reduction «com efeitos reportados ao seu início» while n.º 3 readjusts instalments
  only from the 25th; both are encoded as written.
* DL 173/97 art. 10 n.º 2 punishes failure to present «da declaração referida na alínea a) do artigo 4.º»; art. 4
  n.º 1 a) mentions no declaration (the monthly declaration is in art. 4 n.º 2, about the alínea a) fees). Read as the
  n.º 2 declaration (`declarationLate` input), since the provision still names a declaration tied to alínea a).
* DL 73/99 arts. 5-7 use the same 5 € threshold on both sides: an error under 5 € is neither annulled for the debtor
  nor demanded from him (`art5_art7_symmetric`).

## Left out
DLR 12/2021/M arts. 21 n.os 1 and 4 and 23 n.os 2-3 (contents, confidentiality): organisational,
recorded only as inputs where they matter.
-/

namespace Law.Acts.Varios.P1911

open Law
open Law.Prazos (calendario ccEndJuizo dentroDeDiasUteis porData roll_mono)

/-! ## Date helpers -/

/-- Add `k` calendar months, clamping the day to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar years, clamping the day (29 Feb → 28 Feb). -/
def subYears (t : Date) (k : Nat) : Date :=
  ⟨t.y - k, t.m, min t.d (Date.daysInMonth (t.y - k) t.m)⟩

/-- `act` falls on or before the last day of a period of `n` days counted from `event` (day of `event` excluded). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-! ## DLR 12/2021/M — Provedor -/

/-- Source: DLR 12/2021/M [corpo] art. 21 n.º 2 (vigor 1900-01-01). The addressee must state its position within 20
days of receipt, giving reasons when it does not accept the recommendation; `elapsedDays` counted per applicable rule. -/
def art21AnswerCompliant (elapsedDays : Nat) (accepted reasonsGiven : Bool) : Bool :=
  elapsedDays ≤ 20 && (accepted || reasonsGiven)

/-- Source: DLR 12/2021/M [corpo] art. 21 n.º 3 (vigor 1900-01-01). Conclusions always go to the bodies concerned and,
where there was a complaint, to the complainant. -/
def art21ConclusionRecipientsOk (sentToBody : Bool) (hasComplainant sentToComplainant : Bool) : Bool :=
  sentToBody && (!hasComplainant || sentToComplainant)

/-- Source: DLR 12/2021/M [corpo] art. 23 n.º 4 (vigor 1900-01-01). The report on civil year `y` (n.º 1: the year
before) is due to the Conselho do Governo Regional by 31 March of `y + 1`. -/
def art23ReportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DLR 12/2021/M [corpo] art. 23 n.os 1, 4 (vigor 1900-01-01). Report on year `y` presented on `d` is on time. -/
def art23ReportOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ art23ReportDeadline y)

/-! ## DL 97/84 — jams and jellies labelling -/

/-- Source: DL 97/1984 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Ingredients listed by decreasing weight at
incorporation (weights in list order). -/
def art10OrderOk : List Nat → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => decide (b ≤ a) && art10OrderOk (b :: rest)

/-- Source: DL 97/1984 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The generic name «frutos» may be used when there are
at least 3 fruit species. -/
def art10GenericFrutosAllowed (species : Nat) : Bool := decide (3 ≤ species)

inductive Fruit | morango | framboesa | groselha | ameixa | damasco | figo | other
  deriving DecidableEq, Repr

/-- Source: DL 97/1984 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The beetroot-juice mention is required when it is
added to products made from strawberry, raspberry, currant or plum. -/
def art10BeetMentionRequired (beetAdded : Bool) (f : Fruit) : Bool :=
  beetAdded && (f == .morango || f == .framboesa || f == .groselha || f == .ameixa)

/-- Source: DL 97/1984 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Adding E 300 as an additive never authorises a
«vitamina C»/«vitaminado» reference: the claim stands only on another basis. -/
def art10VitaminClaimAuthorised (_e300Added : Bool) (otherBasis : Bool) : Bool := otherBasis

/-- Source: DL 97/1984 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Sulphur dioxide must be listed unless its residual
content is at most 10 mg/kg in the final product. -/
def art10SO2MentionRequired (so2Used : Bool) (residualMgPerKg : Nat) : Bool :=
  so2Used && decide (10 < residualMgPerKg)

/-- Source: DL 97/1984 [corpo] art. 10 n.º 6 (vigor 1900-01-01). «damascos/ameixas/figos secos» must be listed when
those fruits were dehydrated by a process other than freeze-drying. -/
def art10DriedMentionRequired (f : Fruit) (dehydrated freezeDried : Bool) : Bool :=
  (f == .damasco || f == .ameixa || f == .figo) && dehydrated && !freezeDried

/-- Source: DL 97/1984 [corpo] art. 11 a) (vigor 1900-01-01). Declared fruit per 100 g: fruit weight net of the water
used for the aqueous extract, per 100 g of product (floor division; rounding not stated). -/
def art11FruitPer100 (fruitG extractWaterG productG : Nat) : Nat :=
  (fruitG - extractWaterG) * 100 / productG

/-- Source: DL 97/1984 [corpo] art. 11 b) (vigor 1900-01-01). Tolerance between actual and declared refractometric
value (milli-%) for sugar-added products; absolute reading: ±3 points. -/
def art11bWithinAbs (sugarAdded : Bool) (actual declared : Int) : Bool :=
  !sugarAdded || decide ((actual - declared).natAbs ≤ 3000)

/-- Source: DL 97/1984 [corpo] art. 11 b) (vigor 1900-01-01). Relative reading: within 3 % of the declared value. -/
def art11bWithinRel (sugarAdded : Bool) (actual declared : Int) : Bool :=
  !sugarAdded || decide ((actual - declared).natAbs * 100 ≤ 3 * declared.natAbs)

/-- Source: DL 97/1984 [corpo] art. 11 d) (vigor 1900-01-01). «deve conservar-se no frigorífico depois de aberto»
required when soluble dry matter < 63 %, no preservatives, and sold in more than a single-use quantity. -/
def art11FridgeMentionRequired (solubleDryPct : Nat) (hasPreservatives moreThanSingleUse : Bool) : Bool :=
  decide (solubleDryPct < 63) && !hasPreservatives && moreThanSingleUse

/-- Source: DL 97/1984 [corpo] art. 14 (vigor 1900-01-01). Entry into force one year after publication (DR of
1984-03-28). -/
def dl97EntryIntoForce : Date := addMonths ⟨1984, 3, 28⟩ 12

/-! ## DL 352/86 — carriage of goods by sea -/

/-- Source: DL 352/1986 [corpo] art. 19 n.º 1 (vigor 1900-01-01). The procedure starts on refusal, or when delivery is
not claimed within 20 days of discharge. -/
def art19Triggered (discharge : Date) (refused : Bool) (claimedOn : Option Date) : Bool :=
  refused || match claimedOn with
    | none => true
    | some c => !withinDays discharge c 20

/-- Source: DL 352/1986 [corpo] art. 19 n.os 1-3 (vigor 1900-01-01). First day the carrier may sell: 20 days after the
registered-letter notification (known consignee) or after the last of two consecutive daily announcements (unknown). -/
def art19SaleFrom (consigneeKnown : Bool) (notification firstAnnouncement : Date) : Date :=
  if consigneeKnown then Date.addDays notification 21
  else Date.addDays firstAnnouncement 22   -- last announcement = first + 1; 20 days from it

/-- Source: DL 352/1986 [corpo] art. 19 n.os 3-4 (vigor 1900-01-01). Proceeds pay freight (if owed) and contract
expenses; the remainder is deposited (floored at 0). -/
def art19Deposit (price freight expenses : Cents) (freightOwed : Bool) : Cents :=
  max 0 (price - (if freightOwed then freight else 0) - expenses)

/-- Source: DL 352/1986 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Retention notice within 15 days of arrival. -/
def art21NoticeOnTime (arrival notice : Date) : Bool := withinDays arrival notice 15

/-- Action within 30 days after the notice.
Source: DL 352/1986 [corpo] art. 21 n.º 6 (vigor 1900-01-01). -/
def art21ActionOnTime (notice action : Date) : Bool :=
  decide (action.toDays ≤ ccEndJuizo calendario notice.toDays 30)

/-- The thirty days end on 6 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (art21ActionOnTime ⟨2025, 7, 7⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 352/1986 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Immobilisation damages are claimable only if the goods
were not kept on board while exercising retention. -/
def art21ImmobilisationClaimable (retaining keptAboard : Bool) : Bool := !(retaining && keptAboard)

/-- Source: DL 352/1986 [corpo] art. 21 n.os 4-5 (vigor 1900-01-01). Custody costs of discharged goods fall on the cargo
interests (true) when the carrier opted to discharge under retention. -/
def art21CustodyOnCargo (retaining discharged : Bool) : Bool := retaining && discharged

/-- Source: DL 352/1986 [corpo] art. 27 n.º 1 (vigor 1900-01-01). A clause is void if it affects the rights of arts. 4
n.º 2, 5 n.º 2, 7 or 10 n.º 2. -/
def art27ClauseVoid (affects4_2 affects5_2 affects7 affects10_2 : Bool) : Bool :=
  affects4_2 || affects5_2 || affects7 || affects10_2

/-- Source: DL 352/1986 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Damages claims within two years of knowledge. -/
def art27ClaimOnTime (knowledge claim : Date) : Bool := decide (claim ≤ addMonths knowledge 24)

/-- Source: DL 352/1986 [corpo] art. 33 (vigor 1900-01-01). Entry into force 30 days after publication (1986-10-21). -/
def dl352EntryIntoForce : Date := Date.addDays ⟨1986, 10, 21⟩ 30

/-! ## DL 302/90 — coastal strip -/

/-- Source: DL 302/1990 [decreto] art. 6 n.os 1-2 (vigor 1900-01-01). Coima (escudos) is within the frame: at least
200 000$00 and at most the general maximum; attempt and negligence are always punishable (no reduction here). -/
def art6CoimaInFrame (generalMax amount : Nat) : Bool :=
  decide (200000 ≤ amount) && decide (amount ≤ generalMax)

/-- Source: DL 302/1990 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Punishable whether consummated, attempted or
negligent. -/
def art6Punishable (_attempt _negligent : Bool) : Bool := true

/-- Source: DL 302/1990 [decreto] art. 6 n.º 4 (vigor 1900-01-01). 60 % of the coima to the State. -/
def art6StateShare (amount : Nat) : Nat := amount * 60 / 100

/-- Source: DL 302/1990 [decreto] art. 6 n.º 4 (vigor 1900-01-01). The rest to the entities that ran the process. -/
def art6EntityShare (amount : Nat) : Nat := amount - art6StateShare amount

/-- Source: DL 302/1990 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A demolition/reinstatement deadline is lawful only if
at least 90 days. -/
def art8DeadlineLawful (days : Nat) : Bool := decide (90 ≤ days)

/-- Source: DL 302/1990 [decreto] art. 8 n.º 2 (vigor 1900-01-01). After the deadline without compliance, the entity
carries out the works at the offender's cost. -/
def art8SubstituteExecution (order today : Date) (days : Nat) (complied : Bool) : Bool :=
  !complied && !withinDays order today days

/-- Source: DL 302/1990 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Costs not paid within 20 days of the notification are
collected coercively. -/
def art8CoerciveCollection (notified today : Date) (paid : Bool) : Bool :=
  !paid && !withinDays notified today 20

/-- Source: DL 302/1990 [decreto] art. 13 (vigor 1990-11-30). The act does not apply to (a) municipal plans expressly
ordered and in execution for more than six months at entry into force, (b) port plans and DPM studies in progress. -/
def art13Excluded (entry : Date) (municipalPlanOrdered : Bool) (executionStart : Option Date)
    (portPlanInProgress : Bool) : Bool :=
  (municipalPlanOrdered && match executionStart with
    | none => false
    | some s => decide (addMonths s 6 < entry)) || portPlanInProgress

/-! ## DL 229/95 — VAT refunds -/

inductive RefundMethod | transfer | cheque deriving DecidableEq, Repr

/-- Source: DL 229/1995 [corpo] art. 15 n.os 1-2 (vigor 2012-12-31). Transfer to a valid account in a credit
institution in Portugal, the EU or the EEA; otherwise an IGCP cheque. -/
def art15Method (accountValid accountInPtEuEea : Bool) : RefundMethod :=
  if accountValid && accountInPtEuEea then .transfer else .cheque

/-- Source: DL 229/1995 [corpo] art. 15 n.º 3 (vigor 2012-12-31). The cheque is valid for 60 days (from issue, reading). -/
def art15ChequeValid (issued presented : Date) : Bool := withinDays issued presented 60

/-! ## DL 173/97 — Porto and Douro wine fees -/

/-- Last day of the semester containing `d`. -/
def semesterEnd (d : Date) : Date := if d.m ≤ 6 then ⟨d.y, 6, 30⟩ else ⟨d.y, 12, 31⟩

/-- Source: DL 173/1997 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). The brandy fee is paid by the end of the semester
in which it was liquidated. -/
def art4bPaidOnTime (liquidation payment : Date) : Bool := decide (payment ≤ semesterEnd liquidation)

/-- Source: DL 173/1997 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Simplified procedure: declaration for month `m` of
year `y` by day 15 of the next month. -/
def art4DeclarationDeadline (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩

/-- Source: DL 173/1997 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Payment within 5 business days of liquidation. -/
def art4SimplifiedPaidOnTime (isBD : Date → Bool) (liquidation payment : Date) : Bool :=
  decide (liquidation.toDays ≤ payment.toDays) &&
    dentroDeDiasUteis (porData isBD) liquidation 5 payment

/-- From Friday, 9 January 2026, the last day is Friday the 16th, and Saturday is late. -/
example : [16, 17].map (fun d => art4SimplifiedPaidOnTime (fun t => decide (t.weekday < 5))
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-- Source: DL 173/1997 [corpo] art. 7 a) (vigor 1900-01-01). At least 20 % on receipt of the harvest declarations
(else all of it); the rest by the date fixed in the comunicado de vindima. -/
def art7aCompliant (fee paidAtReceipt paidLater : Cents) (comunicadoLimit lastPayment : Date) : Bool :=
  decide (fee ≤ paidAtReceipt * 5) && decide (fee ≤ paidAtReceipt + paidLater) &&
    (decide (fee ≤ paidAtReceipt) || decide (lastPayment ≤ comunicadoLimit))

/-- Source: DL 173/1997 [corpo] art. 8 n.os 1-2 (vigor 1900-01-01). Year-end settlement: the IVP transfers to CIRDD
(positive) or CIRDD returns to IVP (negative) the difference between its share and what it already collected. -/
def art8Settlement (annualRevenue : Cents) (sharePct : Rate) (collectedByCirdd : Cents) : Int :=
  annualRevenue * sharePct / 100000 - collectedByCirdd

/-- Source: DL 173/1997 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Settlement made by 31 December of the year. -/
def art8SettledOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ ⟨y, 12, 31⟩)

/-- Source: DL 173/1997 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Tax execution once the 15 days of the registered
payment notice (debt plus default interest) have lapsed unpaid. -/
def art10ExecutionAllowed (overdue : Bool) (notice today : Date) (paid : Bool) : Bool :=
  overdue && !paid && !withinDays notice today 15

/-- Source: DL 173/1997 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Contra-ordenação: shipping/marketing Porto wine or the
art. 7 b) transport without prior payment of fees then due; late declaration; inaccurate or incomplete declarations. -/
def art10Offence (shippedOrTransportedUnpaid declarationLate declarationInaccurate : Bool) : Bool :=
  shippedOrTransportedUnpaid || declarationLate || declarationInaccurate

/-! ## DL 73/99 — late-payment interest on public debts -/

/-- Source: DL 73/1999 [corpo] art. 3 n.º 2 (vigor 2012-02-14). Twelve times the annual rate (milli-%): sum of the 12
monthly means of 12-month EURIBOR plus 12 × 5 pp (kept exact: the text sets no rounding). -/
def art3Rate12 (monthlyMeans : List Rate) : Int := monthlyMeans.foldl (· + ·) 0 + 12 * 5000

/-- Source: DL 73/1999 [corpo] art. 3 n.º 5 (vigor 2012-02-14). Amount covered by real guarantees: value attributed by
the creditor minus prior-ranking guarantees to third parties (floored at 0, capped at the debt by reading). -/
def art3Covered (debt assetValue priorGuarantees : Cents) : Cents :=
  min debt (max 0 (assetValue - priorGuarantees))

/-- Source: DL 73/1999 [corpo] art. 3 n.os 1, 4 (vigor 2012-02-14). Yearly interest × 24 (in 10⁻⁵ cent): the covered
part at half rate, the rest at the full rate. -/
def art3YearlyInterest24 (rate12 : Int) (debt covered : Cents) : Int :=
  2 * (debt - covered) * rate12 + covered * rate12

/-- Source: DL 73/1999 [corpo] art. 3 n.º 6 (vigor 2012-02-14). Ministerial reduction possible only in a consolidation
contract or recovery procedure and with all of a)-d). -/
def art3ReductionAllowed (inProcedure planViable stateNotWorse insidersNotBetter betterFortune : Bool) : Bool :=
  inProcedure && planViable && stateNotWorse && insidersNotBetter && betterFortune

/-- Faculties that each number of art. 3 grants (only n.º 6 grants a reduction faculty). -/
def art3GrantsReductionFaculty (n : Nat) : Bool := n == 6

/-- Source: DL 73/1999 [corpo] art. 3 n.os 6-7 (vigor 2012-02-14). Reduction for a debtor, with n.º 7 extending «a
faculdade prevista no n.º `ref`» to debtors with no access to those procedures. `ref = 5` is the literal text. -/
def art3ReductionWithExtension (ref : Nat) (hasAccess inProcedure planViable stateNotWorse insidersNotBetter
    betterFortune : Bool) : Bool :=
  let conds := planViable && stateNotWorse && insidersNotBetter && betterFortune
  (hasAccess && art3ReductionAllowed inProcedure planViable stateNotWorse insidersNotBetter betterFortune) ||
  (!hasAccess && art3GrantsReductionFaculty ref && conds)

/-- Finding: the «n.º 5» of art. 3 n.º 7 is the old number of the current n.º 6. With «n.º 6», the
rule, a debtor without access to the procedures gets the reduction when a)-d) hold; with the letter
alone, never. -/
theorem art3_n7_readings_differ :
    (∀ ip a b c d, art3ReductionWithExtension 5 false ip a b c d = false) ∧
    art3ReductionWithExtension 6 false false true true true true = true := by
  refine ⟨?_, rfl⟩
  intro ip a b c d
  simp [art3ReductionWithExtension, art3GrantsReductionFaculty]

/-- Securing the whole debt halves the interest exactly. -/
theorem art3_fully_secured_halves (r debt : Int) :
    art3YearlyInterest24 r debt debt * 2 = art3YearlyInterest24 r debt 0 := by
  simp only [art3YearlyInterest24]
  simp [Int.sub_self, Int.mul_assoc, Int.mul_comm]

/-- Source: DL 73/1999 [corpo] art. 4 n.os 1-2 (vigor 2013-01-01). Earliest date from which interest may be liquidated:
5 years before payment (8 if paid in instalments), pushed back by suspended days; special legislation may set another
number of years (`special`). -/
def art4WindowStart (payment : Date) (instalments : Bool) (suspendedDays : Nat) (special : Option Nat) : Nat :=
  let years := match special with
    | some y => y
    | none => if instalments then 8 else 5
  (subYears payment years).toDays - suspendedDays

/-- Source: DL 73/1999 [corpo] art. 4 n.os 1, 3 (vigor 2013-01-01). Days of interest counted from default to payment,
within the window; in tax execution the days of the payment month are not counted. -/
def art4CountedDays (default payment : Date) (instalments : Bool) (suspendedDays : Nat) (special : Option Nat)
    (taxExecution : Bool) : Nat :=
  let start := max default.toDays (art4WindowStart payment instalments suspendedDays special)
  let stop := if taxExecution then (⟨payment.y, payment.m, 1⟩ : Date).toDays else payment.toDays
  stop - start

/-- In tax execution, a debt in default and paid within the same calendar month bears no interest. -/
theorem art4_same_month_no_interest (y m d1 d2 : Nat) (inst : Bool) (s : Nat) (sp : Option Nat) :
    art4CountedDays ⟨y, m, d1⟩ ⟨y, m, d2⟩ inst s sp true = 0 := by
  have hle : (⟨y, m, 1⟩ : Date).toDays ≤ (⟨y, m, d1⟩ : Date).toDays := by
    simp only [Date.toDays]; omega
  simp only [art4CountedDays, if_true]
  omega

/-- Source: DL 73/1999 [corpo] art. 5 (vigor 1900-01-01). Official annulment of excess interest due to the services,
within 5 years of payment and only if at least 5 €. -/
def art5Annul (servicesFault : Bool) (payment today : Date) (excess : Cents) : Bool :=
  servicesFault && decide (today < addMonths payment 60) && decide (500 ≤ excess)

/-- Source: DL 73/1999 [corpo] art. 6 n.º 2 (vigor 1900-01-01). No complaint or challenge for amounts under 5 €. -/
def art6ChallengeAdmissible (amount : Cents) : Bool := decide (500 ≤ amount)

/-- Source: DL 73/1999 [corpo] art. 7 (vigor 1900-01-01). Interest short-charged by error is demanded additionally
unless under 5 €. -/
def art7DemandAdditional (shortfall : Cents) : Bool := decide (500 ≤ shortfall)

/-- The same 5 € threshold applies to annulment in the debtor's favour and to additional demands. -/
theorem art5_art7_symmetric (x : Cents) (p t : Date) (h : t < addMonths p 60) :
    art5Annul true p t x = art7DemandAdditional x := by
  simp [art5Annul, art7DemandAdditional, h]

/-- Source: DL 73/1999 [corpo] art. 9 n.os 1-2 (vigor 1900-01-01). Reduction (milli-%) of the interest rate for
instalment plans under DL 124/96: 3 pp, or 6 pp if real or bank guarantees (debtor's or creditor's initiative) were
constituted by 1999-03-31 covering at least half of the remaining capital. -/
def art9Reduction (guaranteeDate : Option Date) (covered remaining : Cents) : Rate :=
  match guaranteeDate with
  | some g => if g ≤ (⟨1999, 3, 31⟩ : Date) ∧ remaining ≤ 2 * covered then 6000 else 3000
  | none => 3000

/-- Source: DL 73/1999 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Instalments are readjusted from the 25th. -/
def art9Readjusted (k : Nat) : Bool := decide (25 ≤ k)

/-- Guarantees given after 31 March 1999 never earn the 6 pp reduction. -/
theorem art9_late_guarantee (g : Date) (c r : Cents) (h : ¬ g ≤ (⟨1999, 3, 31⟩ : Date)) :
    art9Reduction (some g) c r = 3000 := by
  simp [art9Reduction, h]

/-! ## Checks and properties -/

example : dl97EntryIntoForce = ⟨1985, 3, 28⟩ := by decide
example : dl352EntryIntoForce = ⟨1986, 11, 20⟩ := by decide

/-- The two DL 352/86 art. 21 periods put the action at most 45 days after arrival, with the end
passed to a day on which the court is open. -/
theorem art21_action_latest (arr n a : Date)
    (h1 : art21NoticeOnTime arr n = true) (h2 : art21ActionOnTime n a = true) :
    a.toDays ≤ ccEndJuizo calendario arr.toDays 45 := by
  simp only [art21NoticeOnTime, art21ActionOnTime, withinDays, decide_eq_true_eq] at h1 h2
  exact Nat.le_trans h2 (roll_mono _ (Nat.add_le_add_right h1 30))

/-- The DL 302/90 art. 6 n.º 4 split always distributes the whole coima. -/
theorem art6_split_total (x : Nat) : art6StateShare x + art6EntityShare x = x := by
  simp only [art6EntityShare, art6StateShare]
  have : x * 60 / 100 ≤ x := by omega
  omega

/-- After the DL 173/97 art. 8 settlement CIRDD holds exactly its share. -/
theorem art8_settlement_exact (rev : Cents) (p : Rate) (c : Cents) :
    c + art8Settlement rev p c = rev * p / 100000 := by
  unfold Cents Rate at *
  simp only [art8Settlement]; generalize rev * p / 100000 = x; omega

/-- The two readings of the ±3 % tolerance differ: actual 52 %, declared 50 % (milli-%). -/
theorem art11b_readings_differ :
    art11bWithinAbs true 52000 50000 = true ∧ art11bWithinRel true 52000 50000 = false := by decide

end Law.Acts.Varios.P1911
