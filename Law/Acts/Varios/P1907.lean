import Law.Common

/-!
# Varios batch 1907: DL 60/2023, DL 104/2025, DRR 11/2017/M, DRR 8/2018/M, DRR 3/2024/A, Lei 4/1983,
  Lei 34/1994, Lei 21/2007

## Validity
Lei 52/2019 art. 24 n.º 1 a) revoked Lei 4/1983, from the first day of the XIV Legislatura (art.
26), which was 2019-10-25, a date that is not in the DB. The DB still prints its articles as in
force. Until the statutes of the autonomous regions are amended, art. 24 n.º 2 keeps the
provisions that apply to the office-holders of «alínea h) do n.º 1 do artigo 4.º» of Lei 4/1983.
In the wording of the DB, h) is the governador civil and the members of the regional bodies are in
e). Art. 23 makes the application of Lei 52/2019 to those members depend «da adoção do regime nela
previsto nos Estatutos Político-Administrativos das Regiões Autónomas». So whether Lei 4/1983
still applies to e) depends on the reading: to the letter of h) it does not; if art. 24 n.º 2
means the regional members of art. 23, it does until the statutes are amended. For the others this
module formalizes the text before the revocation.

## Articles formalized
* DL 60/2023 art. 11 (ESTAMO: 5 % of the product of operations on State / public-law-person property is ESTAMO
  revenue, the rest is delivered by the 5.th working day of the following month; n.º 5 Defence exclusion),
  art. 14 (annex I regularisation: deemed transfer of n.os 1-8, 90-day resolution option for n.º 5 and 90-day refund,
  one-year lease duty for n.os 9-20 and 24 with initial rent capped by the current indemnity, n.os 21-23 on
  completion of regularisation, n.º 6 for n.os 21 and 23), art. 20 (120-day inventory communication).
* DL 104/2025 art. 8 (nominative list notified and published within 30 days of entry into force).
* DRR 11/2017/M art. 9 and DRR 8/2018/M art. 11 (five-year periods, automatic renewal unless denounced at least
  180 days before the term); DRR 11/2017/M art. 14 (grave breaches, resolution on at least 15 days' notice).
* DRR 8/2018/M art. 9 (price split between IASAÚDE and the beneficiary; Casas de Saúde in-patient requisitions billed
  100 % to IASAÚDE), art. 18 (old agreements kept until replaced, replacement within one year).
* DRR 3/2024/A art. 20 n.º 3 (90-day deadline for the organic proposals), art. 27 (cabinet caps of the President and
  Vice-President; 55 % / 40 % of the direção superior 1.º grau pay; 10 % / 35 % supplements, 12 times a year).
* Lei 4/1983 art. 1 (60-day initial declaration; 50-minimum-wage threshold for deposits), art. 2 (60-day update on
  cessation / reconduction / re-election; substitute deputies file at the end of the legislature; update on an
  increase above 50 minimum wages), art. 3 (30-day notice; sanctions; PR/PAR/PM exception; 1-5 year inhibition),
  art. 7 (90-day regulation deadline), art. 8 (entry into force on the 90.th day after publication, 90-day window for
  incumbents).
* Lei 34/1994 art. 3 (grounds for detention for security reasons; judicial review every 30 days).
* Lei 21/2007 art. 2 (scope of penal mediation), art. 5 (3 months + at most 2 months; 1-month renewal of the
  complaint; 5-day homologation; 30-day cure), art. 6 (limits on the agreement content), art. 12 (mediator
  requirements), art. 14 (two-year experimental period).

## Modelling choices and readings
* "N dias" are calendar days (`Date.addDays`); "N meses/anos" use `addMonths` (same day number, clamped to month end).
  Working days (DL 60/2023 art. 11 n.º 2) use a calendar parameter `wd : Date → Bool`.
* Dates of entry into force not in the batch text are parameters, except Lei 4/1983, whose publication date
  1983-04-02 is in the DB header of the act.
* Money in cents, rates in milli-percent (`Law.Common`); 5 % = 5000. The 5 % share is kept exact (units of 10⁻⁵ cent).
* Judgment-laden facts ("forte probabilidade", "idónea", "suspensão injustificada", "culposo", "sem que seja possível
  a sua libertação imediata") are `Bool` inputs.
* DRR 11/2017/M art. 9 / DRR 8/2018/M art. 11: a denunciation exactly 180 days before the term is in time
  ("antecedência mínima de 180 dias").
* Lei 4/1983 art. 3 n.º 1: the "salvo quanto ao Presidente da República, ..." clause is read as covering every sanction
  of the sentence, including the inhibition of the cessation case.
* Lei 21/2007 art. 12 a) "Ter mais de 25 anos": read as strictly after the 25.th birthday.
* DRR 3/2024/A art. 27 n.os 4-5: "remuneração base" read as the remuneration fixed in n.os 2-3.
* DRR 8/2018/M art. 18 is read as: old agreements survive until replaced; the replacement must happen within one year
  (whether the old agreement lapses after one year with no replacement is left as a flag, see `oldAgreementInForce`).

## Findings
None.

## Notes
* DL 60/2023 art. 14: n.º 5 covers annex n.os 21 to 23, but n.º 6 (lease duty) only n.os 21 and 23, so n.º 22 has no
  lease duty after regularisation (`annex22_no_lease_duty`); possibly deliberate (n.º 22 may not be occupied).
* DRR 8/2018/M art. 9 n.º 1 refers the copayment to art. 6 n.º 2, which (DB text) only says the clausulado-tipo is set by
  joint Portaria: the copayment is therefore a parameter here.
* DRR 3/2024/A art. 27: drivers of the President end up at 54 % of the 1.º grau pay, secretaries at 60.5 %
  (`driver_total_below_secretary_total`).
* Lei 4/1983 art. 3: the President, the PAR and the PM incur no sanction for non-filing under this article
  (`exempt_never_sanctioned`); explicit choice of the text, not a finding.
* Lei 34/1994 art. 3 sets no maximum duration of the detention, only 30-day reviews; other articles of that law were
  not read here.
* Lei 21/2007 art. 12 e) appears as "e) e) Ser pessoa idónea" in the DB: text artefact.

## Left out
DL 60/2023 art. 14 n.º 1 registry formalities and n.º 2 licence dispensation (kept as flags only where they condition
something); DL 60/2023 art. 20 n.º 2 protocols; DRR 11/2017/M art. 14 n.º 1 "regras gerais"; Lei 21/2007 art. 2
n.os 4-5 (substitution of the complainant, kept as a flag).
-/

namespace Law.Acts.Varios.P1907

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years (same month and day, 29 February clamped). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- First day of the month following the month of `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- The `n`-th working day (1-based) on or after `t`, scanning at most `fuel` days. -/
def nthWorkingDayFrom (wd : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | fuel + 1, t, n =>
    if wd t then (if n ≤ 1 then t else nthWorkingDayFrom wd fuel (t.addDays 1) (n - 1))
    else nthWorkingDayFrom wd fuel (t.addDays 1) n

/-! ## DL 60/2023 art. 11 -/

/-- Source: DL 60/2023 [decreto] art. 11 n.º 3 (vigor 2024-12-21). ESTAMO's share: 5 % of the product. -/
def estamoRate : Rate := 5000

/-- An ESTAMO operation (n.º 1). -/
structure Operation where
  product : Cents
  /-- property of the State or of a public-law collective person (n.º 3) -/
  stateOrPublicPerson : Bool
  /-- State property allocated to Defence, made available under LO 2/2023 (n.º 5) -/
  defenceLO2_2023 : Bool

/-- Source: DL 60/2023 [decreto] art. 11 n.os 1, 3, 5 (vigor 2024-12-21). ESTAMO revenue, exact in 10⁻⁵ cent;
none when n.º 5 excludes the article. -/
def estamoShare (o : Operation) : Int :=
  if o.defenceLO2_2023 then 0
  else if o.stateOrPublicPerson then scaled o.product estamoRate else 0

/-- Source: DL 60/2023 [decreto] art. 11 n.os 1, 3, 5 (vigor 2024-12-21). Amount delivered to the State and its
entities (10⁻⁵ cent): the product minus ESTAMO's share; `none` when n.º 5 excludes the article. -/
def deliveredToState (o : Operation) : Option Int :=
  if o.defenceLO2_2023 then none else some (o.product * 100000 - estamoShare o)

/-- Source: DL 60/2023 [decreto] art. 11 n.º 2 (vigor 2024-12-21). Delivery deadline: 5.th working day of the
month after the operation. -/
def deliveryDeadline (wd : Date → Bool) (operation : Date) : Date :=
  nthWorkingDayFrom wd 62 (firstOfNextMonth operation) 5

theorem share_le_product (o : Operation) (h : 0 ≤ o.product) :
    0 ≤ estamoShare o ∧ estamoShare o ≤ o.product * 100000 := by
  unfold estamoShare scaled estamoRate
  unfold Cents at h
  cases o.defenceLO2_2023 <;> cases o.stateOrPublicPerson <;> simp <;> omega

/-- Only State / public-person property feeds ESTAMO; the State receives 95 % there. -/
theorem delivered_95pct (o : Operation) (h1 : o.defenceLO2_2023 = false) (h2 : o.stateOrPublicPerson = true) :
    deliveredToState o = some (o.product * 95000) := by
  simp [deliveredToState, estamoShare, h1, h2, scaled, estamoRate]; omega

/-! ## DL 60/2023 art. 14 -/

/-- Source: DL 60/2023 [decreto] art. 14 n.º 1 (vigor 2023-12-23). Annex I n.os 1-8 are deemed transferred to ESTAMO
by the decree-law itself. -/
def deemedTransferred (n : Nat) : Bool := 1 ≤ n && n ≤ 8

/-- Source: DL 60/2023 [decreto] art. 14 n.º 3 (vigor 2023-12-23). ESTAMO may instead resolve the promise for annex
n.º 5 within 90 calendar days of entry into force. -/
def resolutionInTime (n : Nat) (entry decision : Date) : Bool :=
  n == 5 && decide (decision ≤ entry.addDays 90)

/-- Source: DL 60/2023 [decreto] art. 14 n.º 3 (vigor 2023-12-23). Refund within 90 calendar days of receipt of the
resolution: price received plus amounts owed as compensatory indemnity. -/
def refundDeadline (receipt : Date) : Date := receipt.addDays 90

/-- Source: DL 60/2023 [decreto] art. 14 n.º 3 (vigor 2023-12-23). Refund amount. -/
def refundAmount (priceReceived indemnityOwed : Cents) : Cents := priceReceived + indemnityOwed

/-- Source: DL 60/2023 [decreto] art. 14 n.os 4, 6 (vigor 2023-12-23). Annex numbers subject to the lease duty:
n.os 9-20 and 24 (n.º 4), n.os 21 and 23 after regularisation (n.º 6). -/
def leaseDutyDirect (n : Nat) : Bool := (9 ≤ n && n ≤ 20) || n == 24
def leaseDutyAfterRegularisation (n : Nat) : Bool := n == 21 || n == 23

/-- Source: DL 60/2023 [decreto] art. 14 n.os 4, 6 (vigor 2023-12-23). Deadline of the lease contract, if any:
one year from entry into force (n.º 4) or from completion of regularisation (n.º 6), only when the property is
occupied by public entities and cannot be freed at once. -/
def leaseDeadline (n : Nat) (occupiedNoRelease : Bool) (entry : Date) (regularised : Option Date) :
    Option Date :=
  if !occupiedNoRelease then none
  else if leaseDutyDirect n then some (addYears entry 1)
  else if leaseDutyAfterRegularisation n then (regularised.map (addYears · 1))
  else none

/-- Source: DL 60/2023 [decreto] art. 14 n.º 4 (vigor 2023-12-23). Initial rent may not exceed the indemnity now due. -/
def initialRentOk (rent currentIndemnity : Cents) : Bool := decide (rent ≤ currentIndemnity)

/-- Source: DL 60/2023 [decreto] art. 14 n.º 5 (vigor 2023-12-23). N.os 21-23 transfer on completion of the
registry regularisation. -/
def transferredOnRegularisation (n : Nat) : Bool := 21 ≤ n && n ≤ 23

theorem annex22_no_lease_duty (occ : Bool) (e : Date) (r : Option Date) :
    transferredOnRegularisation 22 = true ∧ leaseDeadline 22 occ e r = none := by
  cases occ <;> simp [leaseDeadline, transferredOnRegularisation, leaseDutyDirect, leaseDutyAfterRegularisation]

/-! ## DL 60/2023 art. 20, DL 104/2025 art. 8, DRR 3/2024/A art. 20 -/

/-- Source: DL 60/2023 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Indirect administration and State business sector
entities communicate their real-estate information to ESTAMO within 120 calendar days of entry into force. -/
def inventoryDeadline (entry : Date) : Date := entry.addDays 120

/-- Source: DL 104/2025 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The approved nominative list is notified to each
worker and published within 30 days of entry into force. -/
def listDeadline (entry : Date) : Date := entry.addDays 30

/-- Source: DRR 3/2024/A [corpo] art. 20 n.º 3 (vigor 1900-01-01). Departments submit their organic proposals to the
Conselho do Governo Regional within 90 days of entry into force. -/
def organicProposalDeadline (entry : Date) : Date := entry.addDays 90

/-! ## Five-year renewable agreements (DRR 11/2017/M art. 9, DRR 8/2018/M art. 11) -/

/-- Source: DRR 11/2017/M [corpo] art. 9 n.º 1 (vigor 1900-01-01). Convention period: five years, unless otherwise
agreed. -/
def periodYears (agreedOtherwise : Option Nat) : Nat := agreedOtherwise.getD 5

/-- Source: DRR 11/2017/M [corpo] art. 9 n.º 1 (vigor 1900-01-01). The convention renews at `term` unless a party
denounced it at least 180 days before. -/
def conventionRenews (term : Date) (denunciation : Option Date) : Bool :=
  match denunciation with
  | none => true
  | some d => !decide (d.addDays 180 ≤ term)

/-- Source: DRR 8/2018/M [corpo] art. 11 (vigor 1900-01-01). Billing agreements: five-year periods, same renewal and
180-day denunciation rule. -/
def billingAgreementRenews (term : Date) (denunciation : Option Date) : Bool :=
  match denunciation with
  | none => true
  | some d => !decide (d.addDays 180 ≤ term)

/-- Source: DRR 8/2018/M [corpo] art. 11 (vigor 1900-01-01). Default period of billing agreements, in years. -/
def billingPeriodYears (agreedOtherwise : Option Nat) : Nat := agreedOtherwise.getD 5

/-- The two regional regulations state the same renewal rule. -/
theorem renewal_rules_agree (t : Date) (d : Option Date) :
    conventionRenews t d = billingAgreementRenews t d := by
  cases d <;> rfl

/-- Source: DRR 11/2017/M [corpo] art. 9 n.º 2 (vigor 1900-01-01). Price revision at most once a year. -/
def priceRevisionAllowed (lastRevision now : Date) : Bool := decide (addYears lastRevision 1 ≤ now)

/-! ## DRR 11/2017/M art. 14 -/

/-- Source: DRR 11/2017/M [corpo] art. 14 n.º 1 (vigor 1900-01-01). Grave breaches of a convention. -/
structure Breach where
  discriminatesSRSUsers : Bool
  violatesArt5n2 : Bool
  abandonment : Bool
  unjustifiedSuspension : Bool

def graveBreach (b : Breach) : Bool :=
  b.discriminatesSRSUsers || b.violatesArt5n2 || b.abandonment || b.unjustifiedSuspension

/-- Source: DRR 11/2017/M [corpo] art. 14 n.º 2 (vigor 1900-01-01). Resolution on a grave breach takes effect only if
notified at least 15 days in advance. -/
def resolutionValid (b : Breach) (notified effective : Date) : Bool :=
  graveBreach b && decide (notified.addDays 15 ≤ effective)

/-! ## DRR 8/2018/M art. 9 and art. 18 -/

/-- Source: DRR 8/2018/M [corpo] art. 9 n.os 1-2 (vigor 2021-12-18). Split of a price between IASAÚDE and the
beneficiary: copayment applies except for in-patient requisitions of Casas de Saúde, billed 100 % to IASAÚDE. -/
def priceSplit (price copayment : Cents) (casaDeSaudeInpatient : Bool) : Cents × Cents :=
  if casaDeSaudeInpatient then (price, 0) else (price - copayment, copayment)

theorem casa_de_saude_user_pays_nothing (p c : Cents) : (priceSplit p c true).2 = 0 := rfl

theorem split_sums_to_price (p c : Cents) (b : Bool) : (priceSplit p c b).1 + (priceSplit p c b).2 = p := by
  cases b <;> simp [priceSplit]

/-- Source: DRR 8/2018/M [corpo] art. 9 n.º 4 (vigor 2021-12-18). Prices may be revised once a year. -/
def billingPriceRevisionAllowed (lastRevision now : Date) : Bool := decide (addYears lastRevision 1 ≤ now)

/-- Source: DRR 8/2018/M [corpo] art. 18 (vigor 1900-01-01). New agreements must be concluded within one year of entry
into force. -/
def newAgreementDeadline (entry : Date) : Date := addYears entry 1

/-- Source: DRR 8/2018/M [corpo] art. 18 (vigor 1900-01-01). An old agreement is in force at `now` until a new one is
concluded; `lapseAtDeadline` selects the reading under which it lapses at the one-year deadline. -/
def oldAgreementInForce (lapseAtDeadline : Bool) (entry now : Date) (newConcluded : Option Date) : Bool :=
  (match newConcluded with
   | none => true
   | some c => decide (now < c)) &&
  (!lapseAtDeadline || decide (now ≤ newAgreementDeadline entry))

/-! ## DRR 3/2024/A art. 27 -/

/-- Cabinet composition. -/
structure Cabinet where
  chiefs : Nat
  secretaries : Nat
  advisers : Nat
  deputies : Nat
  drivers : Nat

/-- Source: DRR 3/2024/A [corpo] art. 27 n.º 1 a) (vigor 1900-01-01). President's cabinet: one chief, three
secretaries, at most seven advisers and four drivers. -/
def presidentCabinetOk (c : Cabinet) : Bool :=
  c.chiefs == 1 && c.secretaries == 3 && c.advisers ≤ 7 && c.drivers ≤ 4 && c.deputies == 0

/-- Source: DRR 3/2024/A [corpo] art. 27 n.º 1 b) (vigor 1900-01-01). Vice-President's cabinet: one chief, two
secretaries, at most five deputies (adjuntos) and two drivers. -/
def vicePresidentCabinetOk (c : Cabinet) : Bool :=
  c.chiefs == 1 && c.secretaries == 2 && c.deputies ≤ 5 && c.drivers ≤ 2 && c.advisers == 0

/-- Source: DRR 3/2024/A [corpo] art. 27 n.os 2, 4 (vigor 1900-01-01). President's personal secretary: 55 % of the
1.º grau pay, plus a 10 % supplement on it, monthly, 12 times a year (monthly amounts exact, 10⁻⁵ cent / 10⁻¹⁰ cent). -/
def secretaryBase (dirSup1 : Cents) : Int := scaled dirSup1 55000
def secretarySupplement (dirSup1 : Cents) : Int := secretaryBase dirSup1 * 10000

/-- Source: DRR 3/2024/A [corpo] art. 27 n.os 3, 5 (vigor 1900-01-01). President's driver: 40 % of the 1.º grau pay,
plus a 35 % supplement on it, 12 times a year. -/
def driverBase (dirSup1 : Cents) : Int := scaled dirSup1 40000
def driverSupplement (dirSup1 : Cents) : Int := driverBase dirSup1 * 35000

/-- Source: DRR 3/2024/A [corpo] art. 27 n.os 4, 5 (vigor 1900-01-01). Supplements are paid 12 times a year. -/
def supplementPaymentsPerYear : Nat := 12

/-- Monthly totals in 10⁻¹⁰ cent: base × 100000 + supplement; drivers (54 %) stay below secretaries (60.5 %). -/
theorem driver_total_below_secretary_total (p : Cents) (h : 0 < p) :
    driverBase p * 100000 + driverSupplement p < secretaryBase p * 100000 + secretarySupplement p := by
  simp only [driverSupplement, secretarySupplement, driverBase, secretaryBase, scaled]
  unfold Cents at *; omega

/-! ## Lei 4/1983 -/

/-- Publication of Lei 4/83 (DB header: Diário da República n.º 76/1983 of 1983-04-02). -/
def lei4_83Publication : Date := ⟨1983, 4, 2⟩

/-- Source: Lei 4/1983 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Entry into force on the 90.th day after publication. -/
def lei4_83EntryIntoForce : Date := lei4_83Publication.addDays 90

/-- Source: Lei 4/1983 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Incumbents file within 90 days of entry into force. -/
def incumbentDeadline : Date := lei4_83EntryIntoForce.addDays 90

/-- Source: Lei 4/1983 [corpo] art. 7 (vigor 1900-01-01). Government and regional assemblies adopt the implementing
rules within 90 days of entry into force. -/
def regulationDeadline : Date := lei4_83EntryIntoForce.addDays 90

example : lei4_83EntryIntoForce = ⟨1983, 7, 1⟩ := by decide +kernel

/-- Source: Lei 4/1983 [corpo] art. 1 (vigor 2010-11-01). Initial declaration within 60 days of taking office. -/
def initialDeclarationDeadline (start : Date) : Date := start.addDays 60

/-- Source: Lei 4/1983 [corpo] art. 1 b) (vigor 2010-11-01). Deposits, financial applications and the like are
declared when above 50 minimum wages (`smn` is the minimum wage, a parameter). -/
def depositsDeclared (amount smn : Cents) : Bool := decide (amount > 50 * smn)

/-- Source: Lei 4/1983 [corpo] art. 1 d) (vigor 2010-11-01). Social offices held in the two years before the
declaration must be mentioned. -/
def officeMentioned (declaration officeEnd : Date) : Bool := decide (declaration ≤ addYears officeEnd 2)

/-- Events triggering a new declaration (art. 2 n.º 1). -/
inductive Trigger | cessation | reconduction | reelection
  deriving DecidableEq, Repr

/-- Source: Lei 4/1983 [corpo] art. 2 n.os 1-2 (vigor 2010-11-01). Updated declaration within 60 days of the
trigger; a deputy involved in a substitution files only at the end of the legislature, unless they renounce first. -/
def updateDeadline (event : Date) (substitutedDeputy : Bool) (legislatureEnd : Date)
    (renunciation : Option Date) : Date :=
  if substitutedDeputy then
    match renunciation with
    | some r => if r < legislatureEnd then r.addDays 60 else legislatureEnd.addDays 60
    | none => legislatureEnd.addDays 60
  else event.addDays 60

/-- Source: Lei 4/1983 [corpo] art. 2 n.º 3 (vigor 2010-11-01). Update required when the increase in a heading
exceeds 50 monthly minimum wages. -/
def updateRequiredByIncrease (increase smn : Cents) : Bool := decide (increase > 50 * smn)

/-- Offices with a special regime under art. 3 n.º 1. -/
inductive Office | presidentRepublic | presidentAR | primeMinister | other
  deriving DecidableEq, Repr

/-- Sanction outcomes. -/
inductive Sanction | none | lossOfOffice | inhibition (minYears maxYears : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 4/1983 [corpo] art. 3 n.º 1 (vigor 1995-11-16). After notice, the holder has 30 consecutive days. -/
def noticeDeadline (notice : Date) : Date := notice.addDays 30

/-- Source: Lei 4/1983 [corpo] art. 3 n.os 1-2 (vigor 1995-11-16). Sanction for culpable non-filing after notice
(or false declaration): loss of office / dismissal, or, for the cessation declaration, 1-5 years' inhibition;
none for the PR, the PAR and the PM. -/
def sanction (o : Office) (cessationCase culpableFailure falseDeclaration : Bool) : Sanction :=
  if o ≠ .other then .none
  else if !(culpableFailure || falseDeclaration) then .none
  else if cessationCase then .inhibition 1 5
  else .lossOfOffice

theorem exempt_never_sanctioned (o : Office) (h : o ≠ .other) (a b c : Bool) :
    sanction o a b c = .none := by
  simp [sanction, h]

/-! ## Lei 34/1994 art. 3 -/

/-- Source: Lei 34/1994 [corpo] art. 3 n.º 1 (vigor 2026-09-11). Grounds for detention for security reasons, ordered
by the judge. -/
structure Grounds where
  ensureExpulsion : Bool
  disobeyedPeriodicReporting : Bool
  ensureAppearance : Bool

def detentionGrounded (g : Grounds) (orderedByJudge : Bool) : Bool :=
  orderedByJudge && (g.ensureExpulsion || g.disobeyedPeriodicReporting || g.ensureAppearance)

/-- Source: Lei 34/1994 [corpo] art. 3 n.º 2 (vigor 2026-09-11). The `k`-th judicial review falls at the end of the
`k`-th period of 30 days. -/
def reviewDate (start : Date) (k : Nat) : Date := start.addDays (30 * k)

/-- Source: Lei 34/1994 [corpo] art. 3 n.º 2 (vigor 2026-09-11). Detention lasts until a visa / residence permit,
execution of expulsion or re-embarkation. -/
def detentionContinues (permitGranted expelled reembarked : Bool) : Bool :=
  !(permitGranted || expelled || reembarked)

/-! ## Lei 21/2007 -/

/-- Nature of the criminal procedure. -/
inductive Procedure | publicCrime | complaintOnly | privateAccusation
  deriving DecidableEq, Repr

structure Case where
  procedure : Procedure
  againstPersons : Bool
  againstProperty : Bool
  /-- maximum prison term of the offence, in months -/
  maxPrisonMonths : Nat
  sexualFreedom : Bool
  corruptionGroup : Bool
  victimAgeYears : Nat
  summaryProcedure : Bool

/-- Source: Lei 21/2007 [corpo] art. 2 n.os 1-3 (vigor 1900-01-01). Penal mediation is admissible: complaint or
private-accusation crime; complaint-only crimes only against persons or property; never if the maximum prison term
exceeds 5 years, for sexual-freedom crimes, peculato / corruption / influence peddling, victims under 16, or summary
procedures. -/
def mediationAdmissible (c : Case) : Bool :=
  let scope := match c.procedure with
    | .publicCrime => false
    | .complaintOnly => c.againstPersons || c.againstProperty
    | .privateAccusation => true
  scope && !(decide (c.maxPrisonMonths > 60)) && !c.sexualFreedom && !c.corruptionGroup
    && !(decide (c.victimAgeYears < 16)) && !c.summaryProcedure

theorem public_crime_never (c : Case) (h : c.procedure = .publicCrime) : mediationAdmissible c = false := by
  simp [mediationAdmissible, h]

theorem over_five_years_never (c : Case) (h : c.maxPrisonMonths > 60) : mediationAdmissible c = false := by
  simp [mediationAdmissible, h]

/-- Source: Lei 21/2007 [corpo] art. 5 n.os 1-2 (vigor 1900-01-01). Mediation deadline: three months from referral,
plus an extension of at most two months requested on a strong probability of agreement. -/
def mediationDeadline (referral : Date) (strongProbability : Bool) (extensionMonths : Nat) : Date :=
  addMonths referral (3 + (if strongProbability then min extensionMonths 2 else 0))

/-- Total months never exceed five. -/
theorem mediation_months_le_five (sp : Bool) (e : Nat) :
    3 + (if sp then min e 2 else 0) ≤ 5 := by
  cases sp <;> simp <;> omega

/-- Source: Lei 21/2007 [corpo] art. 5 n.º 4 (vigor 1900-01-01). If the agreement is not fulfilled by its term, the
victim may renew the complaint within one month. -/
def renewalDeadline (agreementTerm : Date) : Date := addMonths agreementTerm 1

/-- Source: Lei 21/2007 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Homologation of the withdrawal within five days. -/
def homologationDeadline (received : Date) : Date := received.addDays 5

/-- Source: Lei 21/2007 [corpo] art. 5 n.º 8 (vigor 1900-01-01). Illegal agreement returned: 30 days to cure. -/
def cureDeadline (returned : Date) : Date := returned.addDays 30

/-- Source: Lei 21/2007 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Agreement content: no custodial sanctions, nothing
offending dignity, no duty lasting more than six months. -/
def agreementLawful (custodial offendsDignity : Bool) (durationMonths : Nat) : Bool :=
  !custodial && !offendsDignity && decide (durationMonths ≤ 6)

/-- Latest month (after signature) for renewing the complaint on a lawful agreement: duties last at most 6 months, plus the 1-month window of art. 5 n.º 4. -/
theorem latest_renewal_month (c o : Bool) (d : Nat) (h : agreementLawful c o d = true) : d + 1 ≤ 7 := by
  simp [agreementLawful] at h; omega

/-- Source: Lei 21/2007 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Mediator candidate requirements. -/
def mediatorEligible (birth application : Date) (fullRights degreeOrExperience course suitable portuguese : Bool) :
    Bool :=
  decide (addYears birth 25 < application) && fullRights && degreeOrExperience && course && suitable && portuguese

/-- Source: Lei 21/2007 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Experimental period: two years from entry into
force. -/
def experimentalEnd (entry : Date) : Date := addYears entry 2

end Law.Acts.Varios.P1907
