import Law.Common

/-!
# Varios batch 1993: DL 331/2007, DL 21/2007 (VAT waiver on real estate), DL 20/2008 (vehicle registration
# transition), DL 112/2008 (civil-protection emergency account), DL 262/2009 (RNC drivers' register),
# DL 167/2009 (DMF), DL 24/2009 (State real-estate fund), DL 64/2012 (unemployment-benefit increase),
# DL 90/2013 (plant-health coimas)

## Articles formalized
* DL 331/2007 art. 8; DL 262/2009 art. 16; DL 167/2009 art. 10 (entry into force 30 days after publication).
* DL 21/2007 [decreto] art. 4 (start of the art. 10 n.º 1 b) period for pre-existing situations); [anexo] arts. 2
  (objective conditions, 1/25 rent floor, 30 % VPT change, simultaneous contracts, sublease bar), 3 (subjective
  conditions, > 80 % deductible turnover, builder exception, co-ownership), 4 (10-day issuing deadline, 6-month
  validity, deciding authority), 10 (one-off regularisation, > 5 consecutive years of non-use, declaration period,
  annual regularisations until then).
* DL 20/2008 art. 6 (scope, who may request, declaration-only basis, 10-day opposition, outcome, 10/20 € emolument,
  2008-01-01..2009-12-31 window).
* DL 112/2008 arts. 5 (100 000 € authorisation threshold), 7 (31 May accounts deadline).
* DL 262/2009 arts. 10 (5-year RNC / 2-year paper retention; n.º 3 deletion/expurgation), 15 (10 % of the coima).
* DL 167/2009 arts. 2 c) («produto que contenha DMF», > 0,1 mg/kg), 7 (accessory sanctions, 2-year cap for b)-e)).
* DL 24/2009 arts. 4 (≤ 50 % of the sale/lease revenue), 6 (three ex officio members, 3-year mandate, no pay),
  9 (30-day deadline for the portaria).
* DL 64/2012 arts. 2 (10 % increase, both cases, per beneficiary, on application, scope), 8 (entry into force,
  2012-07-01 effects, art. 2 until 2012-12-31).
* DL 90/2013 arts. 8 (coima frames, negligence halves the maxima), 9 (accessory sanctions, 2-year cap except a),
  publicity), 10 (15/15/10/60 split).

Triaged: DL 90/2013 art. 6 (organisational).

## Modelling choices and readings
* "Entra em vigor 30 dias após a sua publicação": entry into force on publication + 30 calendar days. Publication
  dates are the ones in the DB header of each article. DL 21/2007 art. 6 and DL 24/2009 art. 10 (read from the DB):
  day after publication (2007-01-29 → 2007-01-30; 2009-01-21 → 2009-01-22). DL 64/2012 art. 8 n.º 1: first day of
  the month after publication (2012-03-15 → 2012-04-01).
* "No prazo de N dias a contar de X": last day X + N. Months/years are added on the calendar (`addMonths`).
* DL 21/2007 [anexo] art. 2: a sublease is treated as a lease for n.º 1 c) and e) and then barred by n.º 4 unless
  industrial. Percentages are in milli-percent (`Rate`).
* DL 21/2007 [anexo] art. 3 n.º 1 a): the share is deductible turnover / total turnover of the previous year, strictly
  above 80 %; n.º 3 exempts habitual builders/buyers for sale or lease from that share only.
* DL 21/2007 [decreto] art. 4: for non-use that started before entry into force, the period counts from entry into
  force (later of the two dates).
* DL 20/2008 art. 6 n.º 7: «ciclomotor ou motociclo, triciclo ou quadriciclo com cilindrada não superior a 50 cm3» –
  the 50 cm3 limit is read as qualifying all four vehicle kinds (`emolumentAll`); the other reading (limit only on
  tricycles and quadricycles) is `emolumentNarrow`, and they differ on a motorcycle above 50 cm3
  (`art6_emolument_readings_differ`). Recorded as a note: the text does not settle it.
* DL 112/2008 art. 7: the accounts sent by 31 May of year y are read as those of year y − 1.
* DL 262/2009 art. 10: the start event (death, expiry of the licence category, final cassation) is one input date.
* DL 64/2012 art. 2: increased amount kept exact in 10⁻⁵ cent (`scaled`); n.º 2 gives 10 % to each spouse.

## Findings
* `art10_expurgation_overlaps_retention` (depends on the reading): by DL 262/2009 [corpo] art. 10
  n.º 1 the RNC data are kept «de forma acessível durante o prazo de cinco anos» after the event,
  and by n.º 3, «Findos os prazos referidos no número anterior», the IMTT can delete the paper files
  and «expurgar para histórico os dados registados no RNC». If «número anterior» is only n.º 2,
  whose single period is the two years of the paper files, between years 2 and 5 the IMTT can
  expunge data that n.º 1 orders it to keep accessible. If the plural «os prazos» covers the periods
  of n.os 1 and 2, each for its own medium, the data stay for the five years and the defect
  disappears. It also disappears if data moved to «histórico» are still accessible. No paragraph
  says which.

## Notes (not findings)
* DL 21/2007 [decreto] art. 4 speaks of «o prazo de dois anos» of art. 10 n.º 1 b); the current text of art. 10
  (vigor 2014-01-01) says «cinco anos consecutivos». The transitional rule was written for the original wording; the
  model uses the current five-year period with the art. 4 start date. Spent in practice.
* DL 24/2009 art. 6: members sit «por inerência» but n.º 3 gives them a three-year mandate; encoded as stated.
* DL 167/2009 art. 7 n.º 2 counts the 2-year cap from the final decision; DL 90/2013 art. 9 n.º 2 gives no start.
* DL 20/2008 art. 6 is spent (applicable until 2009-12-31), encoded with its window.

## Left out
The coima frames of the RJCE (DL 167/2009 art. 6), the CIVA provisions cited (arts. 2, 23, 24, 25, 26, 60), the
benefit formula of DL 220/2006 arts. 28-29 (the daily amount is an input).
-/

namespace Law.Acts.Varios.P1993

open Law

/-! ## Helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` falls on or before the last day of an `n`-day period counted from `event`. -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-! ## Entry into force 30 days after publication -/

/-- Source: DL 331/2007 [corpo] art. 8 (vigor 1900-01-01). Entry into force 30 days after publication (2007-10-09). -/
def dl331EntryIntoForce : Date := Date.addDays ⟨2007, 10, 9⟩ 30

/-- Source: DL 262/2009 [corpo] art. 16 (vigor 1900-01-01). Entry into force 30 days after publication (2009-09-28). -/
def dl262EntryIntoForce : Date := Date.addDays ⟨2009, 9, 28⟩ 30

/-- Source: DL 167/2009 [corpo] art. 10 (vigor 1900-01-01). Entry into force 30 days after publication (2009-07-31). -/
def dl167EntryIntoForce : Date := Date.addDays ⟨2009, 7, 31⟩ 30

example : dl331EntryIntoForce = ⟨2007, 11, 8⟩ ∧ dl262EntryIntoForce = ⟨2009, 10, 28⟩ ∧
    dl167EntryIntoForce = ⟨2009, 8, 30⟩ := by decide

/-! ## DL 21/2007 – VAT waiver on real estate -/

/-- Source: DL 21/2007 [decreto] art. 6 (vigor 1900-01-01). Entry into force the day after publication (2007-01-29), general rule. -/
def dl21EntryIntoForce : Date := ⟨2007, 1, 30⟩

/-- Kind of contract. -/
inductive Operation | transmission | lease | sublease | other
  deriving DecidableEq, Repr

/-- Facts for the objective conditions. -/
structure Property where
  urbanOrFraction : Bool
  landForConstruction : Bool
  registeredOrRequested : Bool
  forHousing : Bool
  wholeProperty : Bool
  deductibleActivity : Bool
  annualRent : Cents
  acquisitionValue : Cents
  industrialUse : Bool

/-- Source: DL 21/2007 [anexo] art. 2 n.º 1 (vigor 2014-01-01). Objective conditions a)-e): urban building/fraction (or building land if transmitted), registered and not for housing, whole property, transmission or lease, deductible activity, and for leases annual rent ≥ 1/25 of the acquisition/construction value. -/
def art2n1 (op : Operation) (p : Property) : Bool :=
  let isLease := op == .lease || op == .sublease
  (p.urbanOrFraction || (op == .transmission && p.landForConstruction)) &&
  p.registeredOrRequested && !p.forHousing &&
  (op == .transmission || isLease) && p.wholeProperty &&
  p.deductibleActivity &&
  (!isLease || decide (p.acquisitionValue ≤ 25 * p.annualRent))

/-- Circumstances of n.º 2. -/
inductive Circumstance
  /-- a) first transmission/lease after construction; VAT on it deducted or still deductible. -/
  | firstAfterConstruction (vatDeductible : Bool)
  /-- b) first after major works raising the VPT by `vptChange` (milli-percent); VAT on works still deductible. -/
  | firstAfterWorks (vptChange : Rate) (worksVatDeductible : Bool)
  /-- c) subsequent to an operation made with waiver, while the CIVA art. 24 n.º 2 period runs. -/
  | subsequentToWaiver (regularisationPeriodRunning : Bool)
  | none

/-- Source: DL 21/2007 [anexo] art. 2 n.º 2 (vigor 2014-01-01). The property is in one of the circumstances a)-c); b) needs a VPT change strictly above 30 %. -/
def art2n2 : Circumstance → Bool
  | .firstAfterConstruction v => v
  | .firstAfterWorks ch v => decide (30000 < ch) && v
  | .subsequentToWaiver r => r
  | .none => false

/-- Source: DL 21/2007 [anexo] art. 2 n.os 1, 2 and 4 (vigor 2014-01-01). Waiver objectively admissible: n.º 1 and n.º 2, and no sublease unless industrial. -/
def art2Admissible (op : Operation) (p : Property) (c : Circumstance) : Bool :=
  art2n1 op p && art2n2 c && (op != .sublease || p.industrialUse)

/-- Whose registration counts for n.º 1 b). -/
inductive RegistrationSubject | ownerOfThisContract | transmitterOfFirstContract
  deriving DecidableEq, Repr

/-- Source: DL 21/2007 [anexo] art. 2 n.º 3 (vigor 2014-01-01). In simultaneous contracts with waiver, the registration in the owner's name is checked on the transmitter of the first contract. -/
def art2n3Subject (simultaneous : Bool) : RegistrationSubject :=
  if simultaneous then .transmitterOfFirstContract else .ownerOfThisContract

/-- Building land can only be the object of a waiver on transmission, never on a lease. -/
theorem art2_land_lease_excluded (p : Property) (h : p.urbanOrFraction = false) :
    art2n1 .lease p = false := by
  simp [art2n1, h]

/-- The rent floor is inclusive: rent of exactly 1/25 of the value passes, one cent less fails. -/
theorem art2_rent_floor (p : Property) (hv : p.acquisitionValue = 25 * p.annualRent)
    (h : p.urbanOrFraction = true ∧ p.registeredOrRequested = true ∧ p.forHousing = false ∧
      p.wholeProperty = true ∧ p.deductibleActivity = true) :
    art2n1 .lease p = true ∧ art2n1 .lease { p with annualRent := p.annualRent - 1 } = false := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  simp [art2n1, h1, h2, h3, h4, h5, hv]
  omega

/-- A taxable person (one side, or one co-owner). -/
structure Party where
  taxableA : Bool             -- CIVA art. 2 n.º 1 a)
  deductibleTurnover : Cents  -- previous year
  totalTurnover : Cents
  smallRetailer : Bool        -- CIVA arts. 60 ff.
  organisedAccounts : Bool
  habitualBuilder : Bool      -- n.º 3
  exercisesWaiver : Bool

/-- Source: DL 21/2007 [anexo] art. 3 n.os 1-3 (vigor 1900-01-01). Subjective conditions for one party: taxable person under CIVA art. 2 n.º 1 a), deductible operations above 80 % of turnover (previous year) unless a habitual builder/buyer for sale or lease, not a small retailer, organised accounts. -/
def art3PartyOk (p : Party) : Bool :=
  p.taxableA &&
  (decide (4 * p.totalTurnover < 5 * p.deductibleTurnover) || p.habitualBuilder) &&
  !p.smallRetailer && p.organisedAccounts

/-- Source: DL 21/2007 [anexo] art. 3 n.os 1 and 4 (vigor 1900-01-01). Each side (possibly several co-owners) qualifies only if every co-owner meets the conditions and exercises the waiver. -/
def art3SideOk (owners : List Party) : Bool :=
  !owners.isEmpty && owners.all (fun p => art3PartyOk p && p.exercisesWaiver)

/-- Source: DL 21/2007 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Transmitter and acquirer (or lessor and lessee) both qualify. -/
def art3Admissible (seller buyer : List Party) : Bool := art3SideOk seller && art3SideOk buyer

/-- Exactly 80 % is not enough for a non-builder: the threshold is strict. -/
theorem art3_eighty_percent_strict :
    art3PartyOk ⟨true, 80, 100, false, true, false, true⟩ = false ∧
    art3PartyOk ⟨true, 81, 100, false, true, false, true⟩ = true := by decide

/-- A single non-qualifying co-owner blocks the whole side. -/
theorem art3_one_coowner_blocks (q : Party) (others : List Party) (h : art3PartyOk q = false) :
    art3SideOk (q :: others) = false := by
  simp [art3SideOk, h]

/-- Who decides on the certificate. -/
inductive Decider | dgiCentral | localTaxOfficeHead
  deriving DecidableEq, Repr

/-- Source: DL 21/2007 [anexo] art. 4 n.º 3 (vigor 1900-01-01). If the request does not match the data held by the DGI central services, the head of the local tax office decides. -/
def art4Decider (infoMatches : Bool) : Decider :=
  if infoMatches then .dgiCentral else .localTaxOfficeHead

/-- Source: DL 21/2007 [anexo] art. 4 n.º 4 (vigor 1900-01-01). The certificate is issued within 10 days of the acquirer's/lessee's confirmation. -/
def art4IssuedInTime (confirmation issued : Date) : Bool := withinDays confirmation issued 10

/-- Source: DL 21/2007 [anexo] art. 4 n.º 5 (vigor 1900-01-01). The certificate is valid for six months from issue. -/
def art4Valid (issued today : Date) : Bool :=
  decide (issued ≤ today) && decide (today ≤ addMonths issued 6)

/-- Source: DL 21/2007 [decreto] art. 4 (vigor 1900-01-01). The art. 10 n.º 1 b) period counts from entry into force of DL 21/2007 for non-use that began earlier. -/
def art4CountStart (nonUseStart : Date) : Date :=
  if nonUseStart < dl21EntryIntoForce then dl21EntryIntoForce else nonUseStart

/-- Source: DL 21/2007 [anexo] art. 10 n.º 1 (vigor 2014-01-01). One-off regularisation is due when there was a (total or partial) deduction and the property is used for purposes alien to the activity (a), or is not effectively used for taxed operations for more than five consecutive years (b). -/
def art10RegularisationDue (hadDeduction alienPurposes : Bool) (nonUseStart : Option Date)
    (today : Date) : Bool :=
  hadDeduction &&
    (alienPurposes ||
      match nonUseStart with
      | some s => decide (addMonths (art4CountStart s) 60 < today)
      | none => false)

/-- Source: DL 21/2007 [anexo] art. 10 n.º 2 (vigor 2014-01-01). The regularisation goes in the return for the last period of the year in which the triggering situation occurs (returned as that year). -/
def art10DeclarationYear (trigger : Date) : Nat := trigger.y

/-- Source: DL 21/2007 [anexo] art. 10 n.º 3 (vigor 2014-01-01). While the five years of n.º 1 b) are running, the annual regularisations of CIVA art. 26 n.º 1 remain due. -/
def art10AnnualRegularisationsDue (nonUseStart today : Date) : Bool :=
  decide (today ≤ addMonths (art4CountStart nonUseStart) 60)

/-- For non-use predating DL 21/2007, the n.º 1 b) trigger cannot fire before 2012-01-31. -/
theorem art10_pre2007_earliest (s today : Date) (hs : s < dl21EntryIntoForce)
    (h : art10RegularisationDue true false (some s) today = true) : (⟨2012, 1, 30⟩ : Date) < today := by
  simp only [art10RegularisationDue, art4CountStart, hs, if_true, Bool.true_and, Bool.false_or,
    decide_eq_true_eq] at h
  exact h

/-- Annual regularisations and the one-off regularisation under b) never overlap. -/
theorem art10_annual_then_oneoff (s today : Date) :
    !(art10AnnualRegularisationsDue s today && art10RegularisationDue true false (some s) today) := by
  simp only [art10AnnualRegularisationsDue, art10RegularisationDue, Bool.true_and, Bool.false_or]
  generalize addMonths (art4CountStart s) 60 = e
  show (!(decide (today.key ≤ e.key) && decide (e.key < today.key))) = true
  by_cases h : today.key ≤ e.key <;> simp [h] <;> omega

/-! ## DL 20/2008 – registration of verbally sold vehicles -/

/-- Source: DL 20/2008 [corpo] art. 6 n.os 1 and 8 (vigor 2008-08-16). The regime covers unregistered ownership acquired by verbal sale before 2008-01-31 and applies from 2008-01-01 to 2009-12-31. -/
def dl20Applies (purchase request : Date) (alreadyRegistered verbal : Bool) : Bool :=
  verbal && !alreadyRegistered && decide (purchase < ⟨2008, 1, 31⟩) &&
    decide ((⟨2008, 1, 1⟩ : Date) ≤ request) && decide (request ≤ ⟨2009, 12, 31⟩)

/-- Who files the request. -/
inductive Requester | buyer | seller
  deriving DecidableEq, Repr

/-- Source: DL 20/2008 [corpo] art. 6 n.os 2-3 (vigor 2008-08-16). Buyer or seller may request; a request based only on the seller's declaration is admissible when the seller is a natural person selling outside a professional or commercial activity (otherwise documents per IRN despacho are needed). -/
def dl20DeclarationBasisOk (r : Requester) (naturalPerson outsideProfession : Bool) : Bool :=
  r == .seller && naturalPerson && outsideProfession

/-- Source: DL 20/2008 [corpo] art. 6 n.os 4-5 (vigor 2008-08-16). The conservatória registers if no opposition is filed within 10 days of notification of the other party, or the opposition is dismissed. -/
def dl20Registers (notified : Date) (opposition : Option Date) (oppositionDismissed : Bool) : Bool :=
  match opposition with
  | none => true
  | some o => !withinDays notified o 10 || oppositionDismissed

/-- Vehicle kinds named in n.º 7. -/
inductive Vehicle | moped | motorcycle | tricycle | quadricycle | other
  deriving DecidableEq, Repr

/-- Source: DL 20/2008 [corpo] art. 6 n.º 7 (vigor 2008-08-16). Emolument 10 € for mopeds, motorcycles, tricycles or quadricycles up to 50 cm3, 20 € otherwise (50 cm3 limit read as qualifying all four kinds). -/
def emolumentAll (v : Vehicle) (cc : Nat) : Cents :=
  if v != .other && cc ≤ 50 then 1000 else 2000

/-- Source: DL 20/2008 [corpo] art. 6 n.º 7 (vigor 2008-08-16). Alternative reading: mopeds and motorcycles always 10 €, tricycles and quadricycles only up to 50 cm3. -/
def emolumentNarrow (v : Vehicle) (cc : Nat) : Cents :=
  match v with
  | .moped | .motorcycle => 1000
  | .tricycle | .quadricycle => if cc ≤ 50 then 1000 else 2000
  | .other => 2000

/-- The two readings of n.º 7 differ exactly on mopeds/motorcycles above 50 cm3. -/
theorem art6_emolument_readings_differ :
    emolumentAll .motorcycle 125 = 2000 ∧ emolumentNarrow .motorcycle 125 = 1000 := by decide

/-! ## DL 112/2008 – emergency account -/

/-- Who authorises an expense. -/
inductive Authoriser | ancpcPresident | minister
  deriving DecidableEq, Repr

/-- Source: DL 112/2008 [corpo] art. 5 (vigor 1900-01-01). Expenses (outside the duodecimal regime) up to 100 000 € are authorised by the ANPC president; above, by the Minister of Internal Administration on the president's proposal. -/
def art5Authoriser (amount : Cents) : Authoriser :=
  if amount ≤ 10000000 then .ancpcPresident else .minister

/-- Source: DL 112/2008 [corpo] art. 7 (vigor 1900-01-01). The annual accounts are sent to the Tribunal de Contas by 31 May (accounts of year y by 31 May of y + 1). -/
def art7AccountsTimely (accountsYear : Nat) (sent : Date) : Bool :=
  decide (sent ≤ ⟨accountsYear + 1, 5, 31⟩)

/-! ## DL 262/2009 – RNC -/

/-- Source: DL 262/2009 [corpo] art. 10 n.º 1 (vigor 1900-01-01). RNC data are kept accessible for five years after the death, licence expiry or final cassation. -/
def art10MustKeepAccessible (event today : Date) : Bool := decide (today ≤ addMonths event 60)

/-- Source: DL 262/2009 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Paper files are kept for two years after the same events. -/
def art10MustKeepPaper (event today : Date) : Bool := decide (today ≤ addMonths event 24)

/-- Source: DL 262/2009 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Once the periods «referidos no
número anterior» end (read as the two years of n.º 2 only), IMTT may delete the paper files and
expunge RNC data to history. -/
def art10MayExpunge (event today : Date) : Bool := !art10MustKeepPaper event today

/-- Finding (depends on the reading): if n.º 3 refers only to the two years of n.º 2, RNC data can
be expunged in years 3-5, when n.º 1 still orders them to be kept accessible. There is no defect if
«os prazos» also covers the five years of n.º 1. -/
theorem art10_expurgation_overlaps_retention :
    art10MayExpunge ⟨2020, 1, 1⟩ ⟨2023, 1, 1⟩ = true ∧
    art10MustKeepAccessible ⟨2020, 1, 1⟩ ⟨2023, 1, 1⟩ = true := by decide

/-- Source: DL 262/2009 [corpo] art. 15 (vigor 1900-01-01). When IMTT-issued documents are seized in a Highway Code coima case, 10 % of the coima goes to IMTT (exact, in 10⁻⁵ cent). -/
def art15ImttShare (coima : Cents) (documentsSeized : Bool) : Int :=
  if documentsSeized then scaled coima 10000 else 0

/-! ## DL 167/2009 – DMF -/

/-- Source: DL 167/2009 [corpo] art. 2 c) (vigor 1900-01-01). A product (or part) contains DMF if its presence is declared (labelling, sachets) or its concentration exceeds 0,1 mg/kg (input in µg/kg). -/
def containsDMF (declared : Bool) (concentrationMicrogramPerKg : Nat) : Bool :=
  declared || decide (100 < concentrationMicrogramPerKg)

/-- Accessory sanctions of DL 167/2009 art. 7 n.º 1. -/
inductive Accessory167 | loss | subsidies | fairs | closure | suspension | publicity
  deriving DecidableEq, Repr

/-- Source: DL 167/2009 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Sanctions b)-e) last at most two years counted from the final decision; a) and f) have no duration cap (`none`). -/
def art7_167MaxEnd (s : Accessory167) (finalDecision : Date) : Option Date :=
  match s with
  | .subsidies | .fairs | .closure | .suspension => some (addMonths finalDecision 24)
  | .loss | .publicity => none

/-! ## DL 24/2009 – Fundo de Reabilitação e Conservação Patrimonial -/

/-- Source: DL 24/2009 [corpo] art. 10 (vigor 1900-01-01). Entry into force the day after publication (2009-01-21). -/
def dl24EntryIntoForce : Date := ⟨2009, 1, 22⟩

/-- Source: DL 24/2009 [corpo] art. 4 a) (vigor 2013-01-01). The share of revenue from the sale and lease of State property allocated to the Fund is at most 50 %. -/
def art4AllocationOk (revenue allocated : Cents) : Bool :=
  decide (0 ≤ allocated) && decide (2 * allocated ≤ revenue)

/-- Ex officio members (ESTAMO board). -/
inductive Member | chair | viceChair | financeMember
  deriving DecidableEq, Repr

/-- Source: DL 24/2009 [corpo] art. 6 n.os 1-2 (vigor 2023-12-23). The directive commission: ESTAMO chair (presiding), vice-chair and finance member. -/
def art6Members : List Member := [.chair, .viceChair, .financeMember]

/-- n.º 2 fills exactly the three seats of n.º 1, without repetition. -/
theorem art6_three_seats : art6Members.length = 3 ∧ art6Members.Nodup := by decide

/-- Source: DL 24/2009 [corpo] art. 6 n.º 3 (vigor 2023-12-23). Mandate of three years from its start. -/
def art6MandateEnd (start : Date) : Date := addMonths start 36

/-- Source: DL 24/2009 [corpo] art. 6 n.º 6 (vigor 2023-12-23). Members receive no remuneration. -/
def art6Remuneration : Cents := 0

/-- Source: DL 24/2009 [corpo] art. 9 (vigor 1900-01-01). The regulatory portaria of art. 2 is due within 30 days of entry into force. -/
def art9PortariaDeadline : Date := dl24EntryIntoForce.addDays 30

/-! ## DL 64/2012 – unemployment-benefit increase -/

/-- Source: DL 64/2012 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Entry into force on the first day of the month after publication (2012-03-15). -/
def dl64EntryIntoForce : Date := ⟨2012, 4, 1⟩

/-- Source: DL 64/2012 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The new DL 220/2006 art. 22 n.º 1 produces effects from 2012-07-01. -/
def dl64Art22Effects : Date := ⟨2012, 7, 1⟩

/-- Source: DL 64/2012 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Art. 2 is in force until 2012-12-31. -/
def dl64Art2InForce (day : Date) : Bool :=
  decide (dl64EntryIntoForce ≤ day) && decide (day ≤ ⟨2012, 12, 31⟩)

/-- Household facts. -/
structure Household where
  bothPartnersBeneficiaries : Bool
  dependentChildren : Bool
  singleParent : Bool          -- DL 176/2003 art. 8-A
  soleParentBeneficiary : Bool
  courtAlimony : Bool

/-- Who is in scope under n.º 5. -/
structure Scope where
  receivingAtEntry : Bool
  pendingAtEntry : Bool
  applicationDate : Option Date

/-- Source: DL 64/2012 [corpo] art. 2 n.os 1, 4 and 5 (vigor 1900-01-01). The increase applies (a) when both partners receive the benefit and have dependent children, or (b) when the sole parent of a single-parent household receives it without court-ordered alimony; on application with proof; to beneficiaries receiving at entry, pending, or applying while the norm is in force. -/
def art2Eligible (h : Household) (s : Scope) (appliedWithProof : Bool) (day : Date) : Bool :=
  let caseA := h.bothPartnersBeneficiaries && h.dependentChildren
  let caseB := h.singleParent && h.soleParentBeneficiary && !h.courtAlimony
  let inScope := s.receivingAtEntry || s.pendingAtEntry ||
    (match s.applicationDate with | some a => dl64Art2InForce a | none => false)
  (caseA || caseB) && appliedWithProof && inScope && dl64Art2InForce day

/-- Source: DL 64/2012 [corpo] art. 2 n.os 1-2 (vigor 1900-01-01). Daily amount increased by 10 % (for each beneficiary in case a), exact in 10⁻⁵ cent. -/
def art2DailyAmount (daily : Cents) (eligible : Bool) : Int :=
  if eligible then scaled daily 110000 else scaled daily 100000

/-- No increase after 2012-12-31, whatever the household. -/
theorem art2_sunset (h : Household) (s : Scope) (b : Bool) :
    art2Eligible h s b ⟨2013, 1, 1⟩ = false := by
  simp [art2Eligible, dl64Art2InForce, Date.instLE, Date.key]

/-! ## DL 90/2013 – plant health -/

/-- Agent type. -/
inductive Agent | natural | legal
  deriving DecidableEq, Repr

/-- Source: DL 90/2013 [corpo] art. 8 (vigor 1900-01-01). Coima frame (min, max): 250-3 740 € (natural) or 500-44 890 € (legal person); with negligence the maxima are halved. -/
def art8Frame (a : Agent) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match a with
    | .natural => (25000, 374000)
    | .legal => (50000, 4489000)
  (lo, if negligent then hi / 2 else hi)

/-- Every frame, including the halved negligence frames, keeps min below max. -/
theorem art8_frames_wellformed (a : Agent) (n : Bool) : (art8Frame a n).1 < (art8Frame a n).2 := by
  cases a <;> cases n <;> decide

/-- Accessory sanctions of DL 90/2013 art. 9 n.º 1. -/
inductive Accessory90 | loss | profession | subsidies | fairs | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 90/2013 [corpo] art. 9 n.º 2 (vigor 1900-01-01). All accessory sanctions except a) (loss of objects) last at most two years (months; `none` = no cap). -/
def art9MaxMonths : Accessory90 → Option Nat
  | .loss => none
  | _ => some 24

/-- Source: DL 90/2013 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Publicity (edicts at the DRAP seat) of the final decision is mandatory when the offence caused a grave risk of spreading harmful organisms. -/
def art9PublicityRequired (graveRisk finalDecision : Bool) : Bool := graveRisk && finalDecision

/-- Source: DL 90/2013 [corpo] art. 10 (vigor 1900-01-01). Coima proceeds: 15 % to the entity that drew up the report, 15 % to the investigating entity, 10 % to the deciding entity, 60 % to the State (exact, in 10⁻⁵ cent). -/
def art10Split (coima : Cents) : Int × Int × Int × Int :=
  (scaled coima 15000, scaled coima 15000, scaled coima 10000, scaled coima 60000)

/-- The four shares always add up to the whole coima. -/
theorem art10_split_total (c : Cents) :
    let s := art10Split c
    s.1 + s.2.1 + s.2.2.1 + s.2.2.2 = scaled c 100000 := by
  simp only [art10Split, scaled]
  omega

end Law.Acts.Varios.P1993
