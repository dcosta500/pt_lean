import Law.Common

/-!
# Varios batch 1813: Portaria 224/2015, DL 191-A/79, DL 56/2006, DL 203/2015, DL 28/2019, DL 84/97, Lei 53/2007

## Articles formalized
* Portaria 224/2015 art. 20 (control of controlled-substance prescriptions): which prescriptions must be photocopied
  to INFARMED and the day-8 deadline, three-year pharmacy archive, recipients of abnormal-consumption reports.
* Portaria 224/2015 art. 26 (transitional): old models/norms valid until replaced, 30-day deadline for technical
  norms, 90-day adaptation deadline after their publication.
* DL 191-A/79 art. 4: eligibility of ex-subscribers to count prior service, request within six months.
* DL 56/2006 art. 3: shares of the net results of the social games; MAI minima. art. 6: 10 October deadline.
* DL 203/2015 art. 10: entry into force 120 days after publication. Anexo art. 7: minimum distances of play areas
  from traffic. Anexo art. 23: mandatory signs at skate installations.
* DL 28/2019 art. 4 (certified invoicing software), 4-A (AT applications), 7 (processing requirements),
  16 (printing of invoice forms), 19 (record retention), 43 (transitional, incl. the 2019 threshold of 75 000 €).
* DL 84/97 art. 5 (notification 30 days before), 15 and 16 (containment levels), 19 (10/40-year retention),
  23 (entry into force 180 days after publication).
* Lei 53/2007 art. 52, 56, 58: PSP director commissions (three years, renewal and automatic cessation),
  recruitment eligibility.

## Modelling choices and readings
* Day arithmetic uses `Date.addDays` (publication day + n). Year/month additions keep the day of month; the
  statutes do not say how 29 February or month ends roll, so these helpers do not normalise.
* Portaria 224/2015 art. 20 n.º 4: «ao serviço de saúde competente e à Ordem dos Médicos ou à Ordem dos Médicos
  Dentistas, consoante a prescrição tenha sido efetuada no exercício de funções públicas ou privadas» admits two
  readings: (A) both the health service and the order always receive it; (B) public practice -> health service,
  private practice -> the order. `art20_readings_differ` shows they differ for every prescription.
* DL 56/2006 art. 3 n.º 5 and 7 give percentages without saying of what; read as percentages of the total net
  results, which is the only reading under which the shares add up: `shares_sum_100` (exactly 100 %).
* DL 28/2019 art. 4 n.º 1 a)-c) are listed without «e»/«ou»; read disjunctively (any one triggers the duty).
  The conjunctive reading is `mustUseCertifiedConj`; `art4_readings_differ`.
* DL 28/2019 art. 19 n.º 2 is read as an extension: the retention lasts until the later of 10 years and the end
  of the caducity period.
* Lei 53/2007 art. 52 n.º 4 ties automatic cessation to the minister not expressing intent to renew, art. 56 n.º 2
  to the absence of communication to the holder. `art52_vs_art56` gives the case where they diverge.
* Judgment facts («soluções técnicas eficientes», «reconhecida idoneidade», «sempre que se revele ou se presuma
  a sua necessidade») are `Bool` inputs. Entry-into-force dates not in the batch (Portaria 224/2015,
  DL 191-A/79, DL 28/2019) are parameters.

## Notes (not findings)
* Portaria 224/2015 art. 26 n.º 4 says «Portaria n.º 137-A/2013, de 11 de maio» whereas n.º 2 and art. 27 a)
  (read from the DB) name Portaria n.º 137-A/2012, de 11 de maio: a year slip with no effect on the rule.
* Portaria 224/2015 art. 26 n.º 2: the old norms stay in force until the new ones are approved, so a late
  publication does not leave a gap.
* DL 56/2006 art. 3 n.º 12 says «Ministério da Solidariedade e Segurança Social», n.º 5 «Ministério do Trabalho,
  Solidariedade e Segurança Social»: naming slip.
* DL 56/2006 art. 3 n.º 2: the MAI minima add to 3,30 % of 3,60 %, leaving 0,30 % to the annual portaria.
* Lei 53/2007 art. 58 n.º 2 says «técnico-policiais», n.º 3 «policiais»: drafting slip. Art. 58 n.º 1 does not say
  «renovável», but n.º 4 applies art. 56 n.º 2-4 on renewal.
* Lei 53/2007 art. 52 n.º 4 and 56 n.º 2 say the commission ceases «automaticamente» yet the holder stays in
  current management until the successor: deliberate continuity rule.
* DL 203/2015 anexo art. 7 n.º 3 deems n.º 1 satisfied for play areas in schools or parks that already have
  efficient protection, whatever the distance (`n3_waives_distance`): an express exception, not a loophole.

## Findings
None.

## Left out
Portaria 224/2015 art. 20 n.º 1, 5-7 (SPMS duties without a decidable condition); DL 28/2019 art. 4 n.º 2-3,
art. 43 n.º 3, 5, 9 (remissions); DL 84/97 art. 5 n.º 5-6 content of the form; Lei 53/2007 art. 52 n.º 2 and 56 n.º 1
(who appoints). Lei 53/2007 art. 21 and DL 191-A/79 art. 2 are triaged.
-/

namespace Law.Acts.Varios.P1813

open Law

/-- Same day `k` years later (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day `k` months later (no month-end normalisation). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Day `d` of the month after month `m` of year `y`. -/
def dayOfNextMonth (y m d : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, d⟩ else ⟨y, m + 1, d⟩

theorem dayOfNextMonth_after (y m d d' : Nat) (hd : d' ≤ 31) :
    (⟨y, m, d'⟩ : Date) < dayOfNextMonth y m d := by
  unfold dayOfNextMonth
  show Date.key _ < Date.key _
  split <;> simp only [Date.key] <;> omega

/-! ## Portaria 224/2015 art. 20 -/

/-- A dispensed prescription, as relevant to art. 20. -/
structure Prescription where
  manual : Bool          -- manual prescription
  materialized : Bool    -- materialized (printed electronic) prescription
  art8Case : Bool        -- one of the exceptional cases of art. 8 n.º 1
  controlled : Bool      -- contains a substance of tables I-II of DL 15/93 or DR 61/94 art. 86 n.º 1
  publicPractice : Bool  -- prescribed in the exercise of public functions
  dentist : Bool         -- prescriber is a dentist

/-- Source: Portaria 224/2015 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Pharmacies and health services must
send INFARMED a photocopy of manual controlled prescriptions in the art. 8 n.º 1 cases. -/
def mustSendPhotocopy (p : Prescription) : Bool := p.manual && p.art8Case && p.controlled

/-- Source: Portaria 224/2015 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Deadline: day 8 of the month after
the month the prescriptions relate to. -/
def photocopyDeadline (y m : Nat) : Date := dayOfNextMonth y m 8

/-- Source: Portaria 224/2015 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Pharmacies archive manual or
materialized controlled prescriptions for three years from dispensing. -/
def mustArchive (p : Prescription) : Bool := (p.manual || p.materialized) && p.controlled

/-- Source: Portaria 224/2015 [decreto] art. 20 n.º 3 (vigor 1900-01-01). End of the three-year archive. -/
def archiveUntil (dispensed : Date) : Date := addYears dispensed 3

inductive Recipient | healthService | ordemMedicos | ordemDentistas
  deriving DecidableEq, Repr

def orderOf (p : Prescription) : Recipient :=
  if p.dentist then .ordemDentistas else .ordemMedicos

/-- Source: Portaria 224/2015 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Reading A: abnormal consumption is
reported to the health service and to the prescriber's order. -/
def recipientsA (p : Prescription) : List Recipient := [.healthService, orderOf p]

/-- Source: Portaria 224/2015 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Reading B: «consoante» public or
private practice picks the health service or the order. -/
def recipientsB (p : Prescription) : List Recipient :=
  if p.publicPractice then [.healthService] else [orderOf p]

theorem art20_readings_differ (p : Prescription) : recipientsA p ≠ recipientsB p := by
  cases p with
  | mk a b c d e f => cases e <;> cases f <;> simp [recipientsA, recipientsB, orderOf]

/-- Every prescription that must be photocopied must also be archived. -/
theorem photocopy_implies_archive (p : Prescription) :
    mustSendPhotocopy p = true → mustArchive p = true := by
  cases p with
  | mk a b c d e f => cases a <;> cases c <;> cases d <;> simp [mustSendPhotocopy, mustArchive]

/-! ## Portaria 224/2015 art. 26 -/

/-- Source: Portaria 224/2015 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Technical norms of art. 21 are due
30 days after entry into force (day numbers); old norms apply until the new ones are approved. -/
def normsDeadline (entryIntoForce : Nat) : Nat := entryIntoForce + 30

/-- Source: Portaria 224/2015 [decreto] art. 26 n.º 1-2 (vigor 1900-01-01). The old prescription models and
technical norms remain applicable until replaced. -/
def oldRulesApply (replaced : Bool) : Bool := !replaced

/-- Source: Portaria 224/2015 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Systems must adapt within 90 days of
the publication of the technical norms. -/
def adaptationDeadline (normsPublished : Nat) : Nat := normsPublished + 90

/-- If the norms are published on time, adaptation is due at most 120 days after entry into force; the
adaptation deadline moves with late publication without bound. -/
theorem adaptation_within_120 (eiv pub : Nat) (h : pub ≤ normsDeadline eiv) :
    adaptationDeadline pub ≤ eiv + 120 := by
  unfold adaptationDeadline normsDeadline at *; omega

/-! ## DL 191-A/79 art. 4 -/

structure ExSubscriber where
  lostStatusEndSickLeave : Bool  -- lost the status at the end of the maximum sick leave
  failedRetirementConditions : Bool
  reachedAgeLimit : Bool         -- and cannot benefit from art. 40 n.º 1 for having reached the age limit
  dismissedDisciplinaryOrCriminal : Bool

/-- Source: DL 191-A/1979 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Ex-subscribers who may request the counting of
prior service and retirement: case a) or case b). -/
def coveredExSubscriber (e : ExSubscriber) : Bool :=
  (e.lostStatusEndSickLeave && e.failedRetirementConditions && e.reachedAgeLimit) ||
    e.dismissedDisciplinaryOrCriminal

/-- Source: DL 191-A/1979 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Effective from entry into force of the decree,
provided retirement is requested within six months of that date. -/
def art4Applies (e : ExSubscriber) (entryIntoForce request : Date) : Bool :=
  coveredExSubscriber e && decide (entryIntoForce ≤ request) &&
    decide (request ≤ addMonths entryIntoForce 6)

/-! ## DL 56/2006 art. 3 and 6 -/

/-- Source: DL 56/2006 [corpo] art. 3 n.º 2 (vigor 2025-03-20). MAI share, 3,60 % (milli-percent). -/
def shareMAI : Rate := 3600
/-- Source: DL 56/2006 [corpo] art. 3 n.º 2 a)-c) (vigor 2025-03-20). MAI minima: civil protection 2,50 %,
road safety and crime prevention 0,20 %, policing of sports events 0,60 %. -/
def maiMinCivil : Rate := 2500
def maiMinRoad : Rate := 200
def maiMinSports : Rate := 600
/-- Source: DL 56/2006 [corpo] art. 3 n.º 3 (vigor 2025-03-20). State revenue, 2,18 %. -/
def shareState : Rate := 2180
/-- Source: DL 56/2006 [corpo] art. 3 n.º 4 (vigor 2025-03-20). Presidency of the Council of Ministers, 3,88 %. -/
def sharePCM : Rate := 3880
/-- Source: DL 56/2006 [corpo] art. 3 n.º 5 a)-b) (vigor 2025-03-20). MTSSS: 31,84 % social action and 1,14 % INATEL. -/
def shareSocialAction : Rate := 31840
def shareINATEL : Rate := 1140
/-- Source: DL 56/2006 [corpo] art. 3 n.º 6 (vigor 2025-03-20). Ministry of Health, 15,70 %. -/
def shareHealth : Rate := 15700
/-- Source: DL 56/2006 [corpo] art. 3 n.º 7 a)-c) (vigor 2025-03-20). Education: 0,95 % school sport, 0,47 % merit
projects, 8,87 % IPDJ. -/
def shareSchoolSport : Rate := 950
def shareMerit : Rate := 470
def shareIPDJ : Rate := 8870
/-- Source: DL 56/2006 [corpo] art. 3 n.º 9-11 (vigor 2025-03-20). Madeira 2,47 %, Azores 2,38 %, SCML 26,52 %. -/
def shareMadeira : Rate := 2470
def shareAzores : Rate := 2380
def shareSCML : Rate := 26520

/-- Source: DL 56/2006 [corpo] art. 3 n.º 1-11 (vigor 2025-03-20). All shares of the net results. -/
def allShares : List Rate :=
  [shareMAI, shareState, sharePCM, shareSocialAction, shareINATEL, shareHealth,
   shareSchoolSport, shareMerit, shareIPDJ, shareMadeira, shareAzores, shareSCML]

/-- The shares exhaust the net results exactly (100 % = 100000 milli-percent). -/
theorem shares_sum_100 : allShares.foldl (· + ·) 0 = 100000 := by decide

/-- Amount for a beneficiary, exact (units of 10⁻⁵ cent). -/
def beneficiaryAmount (net : Cents) (r : Rate) : Int := scaled net r

/-- Source: DL 56/2006 [corpo] art. 3 n.º 2 (vigor 2025-03-20). An annual MAI split (civil, road, sports, other)
respects the minima and adds up to 3,60 %. -/
def maiSplitValid (civil road sports other : Rate) : Bool :=
  decide (maiMinCivil ≤ civil) && decide (maiMinRoad ≤ road) && decide (maiMinSports ≤ sports) &&
    decide (0 ≤ other) && decide (civil + road + sports + other = shareMAI)

/-- The minima leave exactly 0,30 % of the MAI share to the annual portaria. -/
theorem mai_free_margin : shareMAI - (maiMinCivil + maiMinRoad + maiMinSports) = 300 := by decide

theorem mai_split_bounds (c r s o : Rate) (h : maiSplitValid c r s o = true) : c ≤ 2800 ∧ o ≤ 300 := by
  unfold maiSplitValid maiMinCivil maiMinRoad maiMinSports shareMAI at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Rate at *
  omega

/-- Source: DL 56/2006 [corpo] art. 6 (vigor 2011-10-22). The portaria distributing the funds for year `y` must be
approved by 10 October of the preceding year. -/
def regulationTimely (approval : Date) (y : Nat) : Bool := decide (approval ≤ (⟨y - 1, 10, 10⟩ : Date))

/-! ## DL 203/2015 -/

/-- Publication date of DL 203/2015 (DR n.º 182/2015 of 2015-09-17). -/
def pub203 : Date := ⟨2015, 9, 17⟩

/-- Source: DL 203/2015 [decreto] art. 10 (vigor 1900-01-01). Entry into force 120 days after publication. -/
def eiv203 : Date := pub203.addDays 120

theorem eiv203_date : eiv203 = ⟨2016, 1, 15⟩ := by decide +kernel

inductive Road | localAccess | localDistribution | heavyTraffic
  deriving DecidableEq, Repr

/-- Source: DL 203/2015 [anexo] art. 7 n.º 1 a)-c) (vigor 1900-01-01). Minimum distance (m) from the play area
to the road or car park; a) and b) may be reduced to 5 m / 10 m only if speed is physically limited to very low
values and efficient protection is provided. -/
def minDistance (r : Road) (speedLimited protection : Bool) : Nat :=
  match r with
  | .localAccess => if speedLimited && protection then 5 else 10
  | .localDistribution => if speedLimited && protection then 10 else 20
  | .heavyTraffic => 50

structure PlaySite where
  road : Road
  distance : Nat            -- metres from the outer perimeter to the road / car park
  barrier : Bool            -- fence or other physical barrier restricting direct access
  speedLimited : Bool
  protection : Bool         -- efficient technical protection solutions
  physicallySeparated : Bool -- required for heavy-traffic roads (c)
  insideSchoolOrPark : Bool  -- n.º 3

/-- Source: DL 203/2015 [anexo] art. 7 n.º 1 e 3 (vigor 1900-01-01). Compliance with the protection against traffic;
n.º 3 deems it satisfied in schools or parks that already have efficient protection. -/
def trafficCompliant (s : PlaySite) : Bool :=
  (s.insideSchoolOrPark && s.protection) ||
  (s.barrier && decide (minDistance s.road s.speedLimited s.protection ≤ s.distance) &&
    (s.road != .heavyTraffic || s.physicallySeparated))

theorem reduced_is_half (r : Road) (h : r ≠ .heavyTraffic) :
    2 * minDistance r true true = minDistance r false false := by
  cases r <;> simp_all [minDistance]

theorem n3_waives_distance (s : PlaySite) (h1 : s.insideSchoolOrPark = true) (h2 : s.protection = true) :
    trafficCompliant s = true := by simp [trafficCompliant, h1, h2]

/-- Source: DL 203/2015 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Skate installations must display both signs:
mandatory protective gear, and recommendation against use by children under six. -/
def skateSignsOk (protectiveGearSign under6Sign : Bool) : Bool := protectiveGearSign && under6Sign

/-- Source: DL 203/2015 [anexo] art. 23 n.º 2 b) (vigor 1900-01-01). Use is recommended against below age six. -/
def skateUseDiscouraged (age : Nat) : Bool := decide (age < 6)

/-! ## DL 28/2019 -/

/-- Source: DL 28/2019 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01) and art. 43 n.º 2 (vigor 2020-08-04). Turnover
threshold for certified software: 50 000 €, but 75 000 € during 2019. -/
def certThreshold (year : Nat) : Cents := if year = 2019 then 7500000 else 5000000

structure Taxpayer where
  covered : Bool              -- seat/establishment/domicile in Portugal, or invoicing under CIVA art. 35-A
  prevTurnover : Cents        -- previous calendar year, or annualized for the start year
  usesInvoicingSoftware : Bool
  organizedAccounting : Bool  -- obliged to, or opted for

/-- Source: DL 28/2019 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). Turnover test (strictly above the threshold). -/
def turnoverTest (year : Nat) (t : Taxpayer) : Bool := decide (certThreshold year < t.prevTurnover)

/-- Source: DL 28/2019 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Duty to use only AT-certified software (any of
a)-c), disjunctive reading). -/
def mustUseCertified (year : Nat) (t : Taxpayer) : Bool :=
  t.covered && (turnoverTest year t || t.usesInvoicingSoftware || t.organizedAccounting)

/-- Source: DL 28/2019 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Conjunctive reading of a)-c), for comparison. -/
def mustUseCertifiedConj (year : Nat) (t : Taxpayer) : Bool :=
  t.covered && turnoverTest year t && t.usesInvoicingSoftware && t.organizedAccounting

theorem art4_readings_differ :
    mustUseCertified 2024 ⟨true, 0, true, false⟩ = true ∧
    mustUseCertifiedConj 2024 ⟨true, 0, true, false⟩ = false := by decide

/-- Turnover of exactly 50 000 € does not trigger a); one cent more does. -/
theorem threshold_cliff :
    turnoverTest 2024 ⟨true, 5000000, false, false⟩ = false ∧
    turnoverTest 2024 ⟨true, 5000001, false, false⟩ = true := by decide

/-- In 2019 a turnover of 60 000 € did not trigger a); in any later year it does. -/
theorem threshold_2019_relief (y : Nat) (hy : y ≠ 2019) :
    turnoverTest 2019 ⟨true, 6000000, false, false⟩ = false ∧
    turnoverTest y ⟨true, 6000000, false, false⟩ = true := by
  simp [turnoverTest, certThreshold, hy]

/-- Source: DL 28/2019 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Listed bearer documents (tickets, tolls, parking,
admissions, CAE 93211/93295, vending machines) are excluded from n.º 1 when pre-printed by authorised printers or
issued by electronic means without recording in or communicating with a database. -/
def bearerDocExcluded (listedKind prePrinted electronic recordsInDb communicatesWithDb : Bool) : Bool :=
  listedKind && (prePrinted || (electronic && !recordsInDb && !communicatesWithDb))

/-- Source: DL 28/2019 [corpo] art. 4 n.º 4 (vigor 1900-01-01). If the software is inoperative, pre-printed
documents are used and later recovered into the program. -/
def inoperabilityMeans (softwareOperative : Bool) : String :=
  if softwareOperative then "programa certificado" else "impressos pré-impressos, recuperados depois"

/-- Source: DL 28/2019 [corpo] art. 4-A n.º 1-2 (vigor 2025-07-01). AT applications may be used by any covered
taxpayer and must be used by those carrying out a single taxable operation (CIVA art. 2 n.º 1 a)). -/
def mustUseATApp (singleOperation : Bool) : Bool := singleOperation
def mayUseATApp (covered : Bool) : Bool := covered

/-- Source: DL 28/2019 [corpo] art. 4-A n.º 4 (vigor 2025-07-01). Documents of the last two years are available
immediately, older ones (within the art. 19 period) on request. -/
def immediateAccess (doc today : Date) : Bool := decide (addYears doc 2 ≥ today)

/-- Source: DL 28/2019 [corpo] art. 4-A n.º 5 (vigor 2025-07-01). On cancellation, the buyer identified by a
Portuguese NIF is notified electronically if it has an electronic mailbox or authorised e-mail, else by post. -/
def cancellationNotice (hasPtNif electronicChannel : Bool) : Option String :=
  if !hasPtNif then none else if electronicChannel then some "eletrónica" else some "via postal"

/-- Source: DL 28/2019 [corpo] art. 7 n.º 2 a)-f) (vigor 1900-01-01). Elements that software must insert in
documents for checking goods or services. -/
structure CheckDoc where
  seqNumber : Bool
  dateTime : Bool
  supplierNameNif : Bool
  descriptionQty : Bool
  priceAndTax : Bool
  notInvoiceMention : Bool

def checkDocValid (d : CheckDoc) : Bool :=
  d.seqNumber && d.dateTime && d.supplierNameNif && d.descriptionQty && d.priceAndTax && d.notInvoiceMention

/-- Source: DL 28/2019 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Within a series numbering is progressive and
continuous. -/
def continuousNumbering : List Nat → Bool
  | a :: b :: rest => b == a + 1 && continuousNumbering (b :: rest)
  | _ => true

/-- Source: DL 28/2019 [corpo] art. 7 n.º 4 (vigor 1900-01-01). A series runs for no less than one fiscal year. -/
def seriesPeriodOk (fiscalYears : Nat) : Bool := decide (1 ≤ fiscalYears)

/-- Source: DL 28/2019 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Printers keep requisitions and records for 4 years. -/
def printerRetentionYears : Nat := 4

/-- Source: DL 28/2019 [corpo] art. 16 n.º 4 e 6 (vigor 1900-01-01). A printer may print the forms only after
communicating to AT and only if the buyer is registered for a commercial, industrial or agricultural activity. -/
def mayPrintForms (communicatedBefore buyerRegistered : Bool) : Bool := communicatedBefore && buyerRegistered

/-- Source: DL 28/2019 [corpo] art. 19 n.º 1-2 (vigor 1900-01-01). Retention until 10 years after the start of the
period (unless a special provision sets another), extended to the end of the caducity period when the taxpayer
exercises a right with a longer term. -/
def retentionEnd (start : Nat) (longerRight : Bool) (caducityEnd : Nat) : Nat :=
  if longerRight then max (start + 10) caducityEnd else start + 10

theorem retention_at_least_10 (s c : Nat) (b : Bool) : s + 10 ≤ retentionEnd s b c := by
  cases b <;> simp [retentionEnd] <;> omega

/-- Source: DL 28/2019 [corpo] art. 43 n.º 1 (vigor 2020-08-04). Declaration of changes within 30 days of entry
into force (day numbers). -/
def changesDeclarationDeadline (entryIntoForce : Nat) : Nat := entryIntoForce + 30

/-- Source: DL 28/2019 [corpo] art. 43 n.º 8 (vigor 2020-08-04). In 2019, invoices are communicated by day 15 of
the month after issue. -/
def invoiceComm2019Deadline (m : Nat) : Date := dayOfNextMonth 2019 m 15

/-- Source: DL 28/2019 [corpo] art. 43 n.º 7 (vigor 2020-08-04). Authorisations under CIVA art. 36 n.º 12 and
52 n.º 5-6 may be kept at most five years after entry into force. -/
def oldAuthorisationMaxEnd (entryIntoForce : Date) : Date := addYears entryIntoForce 5

/-- Source: DL 28/2019 [corpo] art. 43 n.º 6 e 10 (vigor 2020-08-04). CIVA art. 36 n.º 12 / 52 n.º 5-6 apply until
31-12-2019; advanced e-signature or e-seal procedures may be used until 31-12-2020. -/
def oldCivaRulesApply (d : Date) : Bool := decide (d ≤ (⟨2019, 12, 31⟩ : Date))
def advancedSignatureAllowed (d : Date) : Bool := decide (d ≤ (⟨2020, 12, 31⟩ : Date))

/-! ## DL 84/97 -/

/-- Source: DL 84/1997 [decreto] art. 5 n.º 1, 3, 4 e 7 (vigor 2021-01-04). Whether notification to ACT and DGS is
due: first use of group 2-4 agents; each further group 4 agent and each new agent provisionally put in group 3 by
the employer (diagnostic labs of group 4 only notify initially); substantial process changes. -/
def notificationDue (firstUseGroup234 newGroup4Agent newProvisionalGroup3 diagnosticLab substantialChange : Bool) :
    Bool :=
  firstUseGroup234 || (!diagnosticLab && (newGroup4Agent || newProvisionalGroup3)) || substantialChange

/-- Source: DL 84/1997 [decreto] art. 5 n.º 1 (vigor 2021-01-04). Notification at least 30 days before starting. -/
def notificationTimely (notifiedDay startDay : Nat) : Bool := decide (notifiedDay + 30 ≤ startDay)

/-- Source: DL 84/1997 [decreto] art. 15 n.º 2 (vigor 2021-01-04) and art. 16 n.º 1 (vigor 1900-01-01). Handling a
group 2, 3 or 4 agent requires at least containment level 2, 3 or 4. -/
def minContainment (group : Nat) : Nat := if group < 2 then 0 else min group 4

/-- Source: DL 84/1997 [decreto] art. 15 n.º 3-4 (vigor 2021-01-04). Labs handling suspect material: level 2, or the
level 3/4 that proves or is presumed necessary unless the authorities accept a lower one. -/
def suspectLabMinLevel (neededLevel : Nat) (authorityAllowsLower : Bool) : Nat :=
  if 3 ≤ neededLevel && !authorityAllowsLower then min neededLevel 4 else 2

/-- Source: DL 84/1997 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Industrial activity with an agent that cannot be
conclusively assessed and seems to imply serious risk: level 3 or 4. -/
def industrialMinLevel (group : Nat) (inconclusiveSeriousRisk : Bool) : Nat :=
  if inconclusiveSeriousRisk then max 3 (minContainment group) else minContainment group

theorem suspect_lab_never_below_2 (n : Nat) (b : Bool) : 2 ≤ suspectLabMinLevel n b := by
  unfold suspectLabMinLevel
  split
  · rename_i h; simp only [Bool.and_eq_true, decide_eq_true_eq] at h; omega
  · omega

/-- Source: DL 84/1997 [decreto] art. 19 n.º 3-4 (vigor 2021-01-04). Records kept 10 years after exposure ends,
40 for persistent/latent or late-diagnosed infections. -/
def recordRetentionYears (persistentOrLatent : Bool) : Nat := if persistentOrLatent then 40 else 10

/-- Source: DL 84/1997 [decreto] art. 19 n.º 5 (vigor 2021-01-04). On closure, records go to ISS, clinical files to
the health authority. -/
def recordDestination (clinicalFile : Bool) : String :=
  if clinicalFile then "organismo competente da saúde" else "Instituto da Segurança Social"

/-- Publication date of DL 84/97 (DR n.º 89/1997 of 1997-04-16). -/
def pub84 : Date := ⟨1997, 4, 16⟩

/-- Source: DL 84/1997 [decreto] art. 23 (vigor 1900-01-01). Entry into force 180 days after publication. -/
def eiv84 : Date := pub84.addDays 180

theorem eiv84_date : eiv84 = ⟨1997, 10, 13⟩ := by decide +kernel

/-! ## Lei 53/2007 -/

/-- Source: Lei 53/2007 [corpo] art. 52 n.º 1 (vigor 1900-01-01). Director nacional chosen among
superintendentes-chefes or graduates of recognised idoneity and experience. -/
def directorEligible (superintendenteChefe graduate idoneityAndExperience : Bool) : Bool :=
  superintendenteChefe || (graduate && idoneityAndExperience)

/-- Source: Lei 53/2007 [corpo] art. 52 n.º 3 (vigor 1900-01-01) and art. 56 n.º 1, 58 n.º 1 (vigor 1900-01-01).
Commissions last three years. -/
def commissionEnd (start : Date) : Date := addYears start 3

/-- Facts at the end of a commission (day numbers). -/
structure RenewalFacts where
  endDay : Nat
  entityInformedDay : Option Nat    -- when the competent entity was informed of the end
  holderCommunicatedDay : Option Nat -- when renewal was communicated to the holder
  ministerExpressedIntent : Bool

def informedOnTime (f : RenewalFacts) : Bool :=
  match f.entityInformedDay with
  | some d => decide (d + 90 ≤ f.endDay)
  | none => false

/-- Source: Lei 53/2007 [corpo] art. 52 n.º 4-5 (vigor 1900-01-01). The director's commission is renewed only if the
entity was informed at least 90 days before and the minister expressly stated the intention to renew. -/
def renewedArt52 (f : RenewalFacts) : Bool := informedOnTime f && f.ministerExpressedIntent

/-- Source: Lei 53/2007 [corpo] art. 56 n.º 2-3 (vigor 1900-01-01). Commanders' commissions cease unless the entity
was informed at least 90 days before and renewal was communicated to the holder at least 30 days before the end. -/
def renewedArt56 (f : RenewalFacts) : Bool :=
  informedOnTime f &&
    match f.holderCommunicatedDay with
    | some d => decide (d + 30 ≤ f.endDay)
    | none => false

/-- Source: Lei 53/2007 [corpo] art. 52 n.º 4 e 56 n.º 2 (vigor 1900-01-01). After automatic cessation the holder
stays in current management until the successor is appointed (52) or takes office (56). -/
def currentManagementUntil (art52 : Bool) : String :=
  if art52 then "nomeação do novo titular" else "tomada de posse do novo titular"

/-- Minister intent without communication to the holder: art. 52 renews, art. 56 lets the commission lapse. -/
theorem art52_vs_art56 :
    let f : RenewalFacts := ⟨1000, some 800, none, true⟩
    renewedArt52 f = true ∧ renewedArt56 f = false := by decide

/-- Missing the 90-day information defeats renewal under both articles. -/
theorem late_information_ends_both (f : RenewalFacts) (h : informedOnTime f = false) :
    renewedArt52 f = false ∧ renewedArt56 f = false := by
  simp [renewedArt52, renewedArt56, h]

inductive Candidate | superintendente | funcionario | other
  deriving DecidableEq, Repr

/-- Source: Lei 53/2007 [corpo] art. 58 n.º 1-2 (vigor 1900-01-01). Intermediate 1st-grade directors: superintendents
or funcionários; only superintendents for services with technical-police attributions. -/
def intermediateEligible (c : Candidate) (technicalPolice : Bool) : Bool :=
  match c with
  | .superintendente => true
  | .funcionario => !technicalPolice
  | .other => false

/-- Source: Lei 53/2007 [corpo] art. 58 n.º 4 (vigor 1900-01-01). Renewal of intermediate directors follows
art. 56 n.º 2-4. -/
def renewedArt58 (f : RenewalFacts) : Bool := renewedArt56 f

end Law.Acts.Varios.P1813
