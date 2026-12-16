import Law.Common

/-!
# Varios batch 1978: DLR 18/2025/A arts. 3, 4, 7, 8, 9; DL 40722/1956 art. 2; DL 594/1974 arts. 1, 4, 7;
# DL 254/1976 arts. 2, 4, 6, 7, 9; DL 430/1978 arts. 1, 5, 11; DL 220/1983 art. 6;
# DL 168/1985 [anexo] arts. 8, 9, 12, 13; DL 243/1986 [decreto] art. 4 and [anexo] art. 4

## Articles formalized
* DLR 18/2025/A (Azores cheque-dentista): art. 3 (priority ranking a) to f), d) revoked), art. 4 (95 % of the plan
  cost for the covered care types, orthodontics only under 18 at the prior assessment, strictly aesthetic excluded),
  art. 7 (30 days to pay the 5 % share and the plan difference, caducidade, 95 % invoice to the USI), art. 8 (invoice
  paid within 60 days of issue), art. 9 (90 days to start, two-year bar on failure).
* DL 40722/1956 art. 2: licence fees in escudos for public-service and 1.st category private installations.
* DL 594/1974: art. 1 (freedom of association from 18, special-law exceptions), art. 4 (legal personality by deposit
  after publication; copy to the MP within 8 days), art. 7 (30-day rescue of an extinction under art. 6 n.º 1 b), c)).
* DL 254/1976: art. 2 n.º 2 (no sale to or by under-18s), art. 4 n.ºs 2 and 5 (no entry for under-18s at
  pornographic films; quality films exempt from distribution and visa fees), art. 6 (penalty frames, doubling,
  minors 16-17 and under 16, non-remissible second recidivism), art. 7 n.º 3 (48 hours to submit a seizure to the
  judge), art. 9 (entry into force ten days after publication).
* DL 430/1978: art. 1 (revaluation deadline and balance sheet), art. 5 (permitted uses of the revaluation reserve),
  art. 11 (fine of 30 % of the reserve misused, joint liability).
* DL 220/1983 art. 6: loan caps (100 % of works and indirect costs; 85 % of valuation on acquisition).
* DL 168/1985 [anexo] (FLAD statutes): art. 8 (board of 3 to 5, 5-year mandate renewable once consecutively, quorum,
  majority of those present with casting vote, extraordinary meeting on request of two members), art. 9 (executive
  council of three board members, majority with casting vote), art. 12 (curadores 5 to 7, two indicated by the US
  Ambassador, 7-year mandate, first staggered 4-year group of three, exclusion by two-thirds, president by absolute
  majority, curadores ineligible for the board), art. 13 (fiscal único: 3-year mandate, eligible kinds).
* DL 243/1986: [decreto] art. 4 (Regulamento in force 180 days after publication), [anexo] art. 4 (space per worker).

## Modelling choices and readings
* Days are `Nat`; "N dias a contar de / após" a date does not count that date (last day = date + N).
* Ages are completed years. «maiores de 18 anos» (DL 594/1974 art. 1) is read as 18 completed years (the civil
  majority reading of `Law.Idades.Ages`, R1); «menores de 18» is age < 18; «menores de 18 anos e maiores de 16 anos»
  (DL 254/1976 art. 6 n.º 4) is 16 or 17 under the same reading (a 16-year-old is not «menor de 16»).
* Judgment calls (medical validation, «casos extremos», «estritamente estético», «grave dano social») are Bool inputs.
* DLR 18/2025/A: amounts in cents; shares kept exact in units of 10⁻⁵ cent via `Rate` (95 % = 95000). The cheque is
  95 % of the lower plan (art. 4 n.º 1 with art. 6 n.º 5, read in this session); the patient's choice of a dearer
  plan (art. 6 n.º 6) makes the patient bear «a diferença».
* DLR 18/2025/A art. 3: the article lists «critérios de prioridade» without saying they are ranked; we read the
  listing order as the ranking (first applicable letter wins) and also expose the set of criteria met.
* DL 40722/1956 art. 2 II c): «t = 10 P ... com um mínimo de 10» is read as a minimum fee of 10$00
  (`feeTractionMinFee`); the alternative (minimum power of 10 kVA) is `feeMinPower`, and they differ for every
  P < 10 kVA (`dl40722_min_readings_differ`). Fees in whole escudos, power in whole kVA.
* DL 254/1976 art. 6: prison in months, fines in escudos. The n.º 5 doubling is applied to the n.º 1 frame.
* DL 243/1986 [anexo] art. 4: lengths in cm, areas in cm², volumes in dm³.
* DL 168/1985: votes are counts; «maioria de votos presentes» is more yes than no among those present, a tie decided
  by the president's casting vote; «maioria dos seus membros» (quorum, absolute majority) is 2·k > n.

## Findings
None.

## Notes (not findings)
* DLR 18/2025/A art. 7 n.º 3: the patient pays «5 % do montante do plano de tratamento, bem como ... do valor da
  diferença referida no n.º 6 do artigo anterior», while the USI bears 95 % (art. 4 n.º 1) of the lower plan
  (art. 6 n.º 5). If «plano» in n.º 3 is the chosen (dearer) plan and «diferença» the full difference between the
  plans, the provider collects 5 % of the difference above the chosen plan's price
  (`dlr18_2025_literal_overpays_provider`); with the 5 % taken on the lower plan the payments add up exactly
  (`dlr18_2025_lower_plan_reading_exact`), and so they do if «diferença» is the difference of the 95 % cheques. A
  consistent reading exists, so this is an ambiguity, not a finding.
* DLR 18/2025/A art. 4 n.º 2 (strictly aesthetic treatments excluded) does not clash with n.º 1 c) and art. 3 f)
  (grave «estéticos» problems): grave aesthetic problems are not «estritamente estético». The 90-day start window of
  art. 9 n.º 1 runs from the authorisation, the 30-day payment window of art. 7 n.º 3 from its communication; no
  deadline is set for that communication, so the two windows are not formally ordered.
* DL 594/1974 art. 4 n.º 1 deposits at the «governo civil»; the MP copy deadline is computed regardless of that body.
* DL 254/1976 art. 9: with publication on 1976-04-07 (the act's header), entry into force is 1976-04-17.
* DL 168/1985 [anexo] art. 8 n.º 11 still speaks of a «conselho directivo», an organ the statutes no longer have
  (n.º 9 already covers the non-executive board members): a drafting remnant with no effect. With a three-member
  board the executive council (art. 9 n.º 1) is necessarily the whole board.
* DL 243/1986 [decreto] art. 4: publication 1986-08-20 (header) + 180 days = 1987-02-16.
* DL 430/1978 art. 1: the revaluation window closed on 1979-12-31; the reserve rules (arts. 5, 11) remain.

## Left out
* DLR 18/2025/A art. 7 n.ºs 1, 2 (submission and communication steps), DL 254/1976 art. 2 n.º 1 (reference),
  art. 4 n.ºs 1, 3, 4 (classification powers), art. 6 n.º 3 (co-authorship of media), art. 7 n.ºs 1, 2 (reporting
  duties), DL 168/1985 art. 8 n.º 4, art. 9 n.ºs 5, 6, art. 12 n.º 11 a), c), d), e) (competences).
-/

namespace Law.Acts.Varios.P1978
open Law

/-! ## DLR 18/2025/A — cheque-dentista -/

/-- The surviving priority criteria of art. 3 (d) revoked). -/
inductive DentalPriority | a_pregnant | b_under18 | c_healthImpact | e_unfinished | f_oralRehab
  deriving DecidableEq, Repr

/-- Inputs for the art. 3 priority criteria. -/
structure DentalApplicant where
  pregnantFollowedSRS : Bool
  /-- days since childbirth, if the applicant gave birth -/
  daysSinceBirth : Option Nat
  age : Nat
  healthImpactValidatedBySpecialist : Bool
  startedUnfinishedNotImputable : Bool
  oralRehabSevereValidated : Bool

/-- Source: DLR 18/2025/A [corpo] art. 3 (vigor 2026-11-10). a) pregnant women followed in the SRS, with the
indication lasting until 60 days after childbirth. -/
def criterionA (p : DentalApplicant) : Bool :=
  p.pregnantFollowedSRS ||
    (match p.daysSinceBirth with
     | some d => decide (d ≤ 60)
     | none => false)

/-- Source: DLR 18/2025/A [corpo] art. 3 (vigor 2026-11-10). The criteria of a), b), c), e), f) met by the
applicant, in the order listed. -/
def criteriaMet (p : DentalApplicant) : List DentalPriority :=
  (if criterionA p then [.a_pregnant] else []) ++
  (if p.age < 18 then [.b_under18] else []) ++
  (if p.healthImpactValidatedBySpecialist then [.c_healthImpact] else []) ++
  (if p.startedUnfinishedNotImputable then [.e_unfinished] else []) ++
  (if p.oralRehabSevereValidated then [.f_oralRehab] else [])

/-- Source: DLR 18/2025/A [corpo] art. 3 (vigor 2026-11-10). Priority rank (1 = highest) under the reading that the
listing order is the ranking; `none` when no criterion applies. -/
def priorityRank (p : DentalApplicant) : Option Nat :=
  match criteriaMet p with
  | [] => none
  | c :: _ => some (match c with
      | .a_pregnant => 1 | .b_under18 => 2 | .c_healthImpact => 3 | .e_unfinished => 5 | .f_oralRehab => 6)

/-- Kinds of oral care in art. 4 n.º 1. -/
inductive DentalCare | routine | preventive | orthodontic | removableProsthesis | fixedRehab
  deriving DecidableEq, Repr

/-- Source: DLR 18/2025/A [corpo] art. 4 n.º 1 e 2 (vigor 2026-11-10). Whether a care is covered: orthodontics only
under 18 at the prior assessment and for grave occlusion/phonetic/aesthetic problems; fixed rehabilitation only in
extreme, justified cases; strictly aesthetic treatment never. -/
def careCovered (c : DentalCare) (ageAtAssessment : Nat) (graveProblem extremeJustified strictlyAesthetic : Bool) :
    Bool :=
  !strictlyAesthetic &&
    match c with
    | .routine | .preventive | .removableProsthesis => true
    | .orthodontic => decide (ageAtAssessment < 18) && graveProblem
    | .fixedRehab => extremeJustified

/-- Source: DLR 18/2025/A [corpo] art. 4 n.º 1 (vigor 2026-11-10). Cheque value: 95 % of the plan cost (exact, units
of 10⁻⁵ cent). With art. 6 n.º 5 the plan is the lower of those presented. -/
def chequeValue (planCost : Cents) : Int := scaled planCost 95000

theorem dlr18_2025_orthodontic_needs_under18 (a : Nat) (g e s : Bool) (h : 18 ≤ a) :
    careCovered .orthodontic a g e s = false := by
  simp [careCovered]; intro _; omega

/-- Source: DLR 18/2025/A [corpo] art. 7 n.º 3 (vigor 2026-11-10). Last day for the patient's payment to the
provider: 30 days after the USI's communication. -/
def patientPaymentDeadline (communication : Date) : Date := Date.addDays communication 30

/-- Source: DLR 18/2025/A [corpo] art. 7 n.º 3 e 4 (vigor 2026-11-10). The plan lapses unless the patient paid by the
deadline (`paidOn = none`: not paid). -/
def planLapses (communication : Date) (paidOn : Option Date) : Bool :=
  match paidOn with
  | none => true
  | some d => decide (patientPaymentDeadline communication < d)

/-- Source: DLR 18/2025/A [corpo] art. 7 n.º 3 (vigor 2026-11-10). Literal reading: the patient pays 5 % of the plan
carried out (the chosen one) plus the difference between it and the lower plan (10⁻⁵ cent). -/
def patientShareLiteral (lower chosen : Cents) : Int := scaled chosen 5000 + (chosen - lower) * 100000

/-- Source: DLR 18/2025/A [corpo] art. 7 n.º 3 (vigor 2026-11-10). Alternative reading: 5 % of the attributed
(lower) plan plus the difference (10⁻⁵ cent). -/
def patientShareLowerPlan (lower chosen : Cents) : Int := scaled lower 5000 + (chosen - lower) * 100000

/-- Source: DLR 18/2025/A [corpo] art. 7 n.º 5 (vigor 2026-11-10). The provider invoices the USI for 95 % of the plan
amount borne by the USI (the lower plan, art. 6 n.º 5) (10⁻⁵ cent). -/
def usiInvoice (lower : Cents) : Int := chequeValue lower

/-- Under the chosen-plan reading the provider collects 5 % of the difference above the chosen plan's price. -/
theorem dlr18_2025_literal_overpays_provider (lower chosen : Cents) :
    patientShareLiteral lower chosen + usiInvoice lower - chosen * 100000 = (chosen - lower) * 5000 := by
  simp only [patientShareLiteral, usiInvoice, chequeValue, scaled]; unfold Cents at *
  rw [Int.sub_mul, Int.sub_mul]; omega

theorem dlr18_2025_lower_plan_reading_exact (lower chosen : Cents) :
    patientShareLowerPlan lower chosen + usiInvoice lower = chosen * 100000 := by
  simp only [patientShareLowerPlan, usiInvoice, chequeValue, scaled]; unfold Cents at *
  rw [Int.sub_mul]; omega

/-- Source: DLR 18/2025/A [corpo] art. 8 (vigor 1900-01-01). Last day to pay the provider's invoice: 60 days from its
issue date. -/
def invoicePaymentDeadline (issued : Date) : Date := Date.addDays issued 60

/-- Source: DLR 18/2025/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Last day to start the treatment plan: 90 days after
the authorisation of the expense. -/
def startDeadline (authorisation : Date) : Date := Date.addDays authorisation 90

/-- Source: DLR 18/2025/A [corpo] art. 9 n.º 2 (vigor 1900-01-01). Missing the start deadline bars the patient from
the cheque in the two following years: blocked when the request year is one of the two years after the year of the
missed deadline. -/
def barredByLateStart (authorisation : Date) (startedOn : Option Date) (requestYear : Nat) : Bool :=
  let late := match startedOn with
    | none => true
    | some d => decide (startDeadline authorisation < d)
  let y := (startDeadline authorisation).y
  late && decide (y < requestYear ∧ requestYear ≤ y + 2)

/-! ## DL 40722/1956 — licence fees for electrical installations -/

/-- Installation kinds of art. 2 (I: public service; II: private service of 1.st category, alíneas a), b), c)). -/
inductive Installation
  | pubPowerStation | pubHighVoltageLine | pubTransformerPost | pubLowVoltageOrTraction | pubTelecom | pubOther
  | priv1a | priv1b | priv1c
  deriving DecidableEq, Repr

/-- Source: DL 40722/1956 [corpo] art. 2 (vigor 1900-01-01). Supplementary and establishment-licence fee in escudos;
for II c) t = 10 P (P in kVA) with a minimum of 10$00 (our reading). -/
def feeTractionMinFee (k : Installation) (kVA : Nat) : Nat :=
  match k with
  | .pubPowerStation => 800 | .pubHighVoltageLine => 200 | .pubTransformerPost => 150
  | .pubLowVoltageOrTraction => 300 | .pubTelecom => 400 | .pubOther => 100
  | .priv1a => 400 | .priv1b => 100
  | .priv1c => max (10 * kVA) 10

/-- Source: DL 40722/1956 [corpo] art. 2 (vigor 1900-01-01). II c) under the alternative reading «mínimo de 10» kVA. -/
def feeMinPower (kVA : Nat) : Nat := 10 * max kVA 10

theorem dl40722_min_readings_differ (p : Nat) (h : p < 10) :
    feeTractionMinFee .priv1c p < feeMinPower p := by
  simp only [feeTractionMinFee, feeMinPower]; omega

/-! ## DL 594/1974 — right of association -/

/-- Source: DL 594/1974 [corpo] art. 1 n.º 1 e 2 (vigor 1900-01-01). Free exercise of the right of association
(no prior authorisation): citizens of 18 or more in enjoyment of civil rights, or younger ones when a special law
allows it. -/
def mayAssociate (age : Nat) (civilRights specialLawAllows : Bool) : Bool :=
  civilRights && (decide (18 ≤ age) || specialLawAllows)

/-- Source: DL 594/1974 [corpo] art. 4 n.º 1 (vigor 1977-03-02). Legal personality is acquired on the deposit of the
constitutive act and statutes, provided the notarised extract was previously published in the Diário da República
and in a widely read daily newspaper of the region (`none`: not done). -/
def acquiresPersonality (publishedDR publishedPaper deposit : Option Date) : Bool :=
  match publishedDR, publishedPaper, deposit with
  | some a, some b, some d => decide (a < d) && decide (b < d)
  | _, _, _ => false

/-- Source: DL 594/1974 [corpo] art. 4 n.º 2 (vigor 1977-03-02). Last day to send the notarised copy to the Ministério
Público: eight days from the deposit. -/
def mpCopyDeadline (deposit : Date) : Date := Date.addDays deposit 8

/-- Grounds of art. 6 n.º 1 (read in this session). -/
inductive ExtinctionGround | assemblyResolution | termExpired | statutoryCause
  deriving DecidableEq, Repr

/-- Source: DL 594/1974 [corpo] art. 7 (vigor 1900-01-01). An extinction under art. 6 n.º 1 b) (term) or c)
(statutory cause) does not take effect if the general assembly resolves to extend the association or amend the
statutes within 30 days after the date it should have occurred; `rescueResolution` is the date of that resolution. -/
def extinctionTakesEffect (g : ExtinctionGround) (due : Date) (rescueResolution : Option Date) : Bool :=
  match g with
  | .assemblyResolution => true
  | _ => match rescueResolution with
    | some r => !(decide (due < r) && decide (r ≤ Date.addDays due 30))
    | none => true

/-! ## DL 254/1976 — pornographic material -/

/-- Source: DL 254/1976 [corpo] art. 2 n.º 2 (vigor 2012-09-01). Sale of pornographic material is barred to or by
anyone under 18. -/
def pornSaleAllowed (buyerAge sellerAge : Nat) : Bool := decide (18 ≤ buyerAge) && decide (18 ≤ sellerAge)

/-- Source: DL 254/1976 [corpo] art. 4 n.º 2 (vigor 1976-08-05). Entry to showings of films classified pornographic
is forbidden to under-18s. -/
def pornFilmEntryAllowed (pornographic : Bool) (age : Nat) : Bool := !pornographic || decide (18 ≤ age)

/-- Source: DL 254/1976 [corpo] art. 4 n.º 5 (vigor 1976-08-05). Quality films are exempt from distribution and visa
fees. -/
def distributionAndVisaFeesDue (qualityFilm : Bool) : Bool := !qualityFilm

/-- A penalty frame: prison up to `maxPrisonMonths` (minimum 0) and a fine between `minFine` and `maxFine` escudos. -/
structure PenaltyFrame where
  minPrisonMonths : Nat
  maxPrisonMonths : Nat
  minFine : Nat
  maxFine : Nat
  deriving DecidableEq, Repr

/-- Source: DL 254/1976 [corpo] art. 6 n.º 1 e 5 (vigor 1900-01-01). General frame: prison up to six months and fine
of 1000$00 to 200000$00; the n.º 5 aggravating circumstances (sale to or through under-18s, grave social harm)
double the minimum and maximum limits. -/
def generalFrame (aggravated : Bool) : PenaltyFrame :=
  let k := if aggravated then 2 else 1
  ⟨0, 6 * k, 1000 * k, 200000 * k⟩

/-- Outcome for a seller who is a minor (art. 6 n.º 4). -/
inductive MinorSellerOutcome | adultRegime | prisonUpTo (months : Nat) | preventionMeasures
  deriving DecidableEq, Repr

/-- Source: DL 254/1976 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Sellers aged 16 or 17: prison up to three months
(n.º 2 not applicable); under 16: criminal prevention measures. -/
def minorSellerOutcome (age : Nat) : MinorSellerOutcome :=
  if age < 16 then .preventionMeasures else if age < 18 then .prisonUpTo 3 else .adultRegime

/-- Source: DL 254/1976 [corpo] art. 6 n.º 2 e 4 (vigor 1900-01-01). The prison sentence may not be declared
remissible on a second or later recidivism (`recidivismNumber`: 0 none, 1 first, ...), except for sellers aged 16 or 17. -/
def remissionBarred (recidivismNumber : Nat) (sellerAge : Nat) : Bool :=
  decide (2 ≤ recidivismNumber) && !(decide (16 ≤ sellerAge ∧ sellerAge < 18))

theorem dl254_aggravated_frame : generalFrame true = ⟨0, 12, 2000, 400000⟩ := rfl

/-- Source: DL 254/1976 [corpo] art. 7 n.º 3 (vigor 1900-01-01). A preventive seizure must be submitted to the
competent judicial authority within 48 hours (time in hours from the seizure). -/
def seizureSubmittedInTime (hoursAfterSeizure : Nat) : Bool := decide (hoursAfterSeizure ≤ 48)

/-- Source: DL 254/1976 [corpo] art. 9 (vigor 1900-01-01). Entry into force ten days after publication
(1976-04-07, Diário do Governo n.º 83/1976). -/
def dl254EntryIntoForce : Date := Date.addDays ⟨1976, 4, 7⟩ 10

example : dl254EntryIntoForce = ⟨1976, 4, 17⟩ := by decide

/-! ## DL 430/1978 — asset revaluation -/

/-- Source: DL 430/1978 [corpo] art. 1 n.º 1 (vigor 1979-07-07). Companies that did not revalue under DL 126/77 may
revalue not fully depreciated tangible fixed assets, reported to 1978-12-31, until 1979-12-31. -/
def revaluationAllowed (revaluedUnder126_77 : Bool) (fullyDepreciated : Bool) (done : Date) : Bool :=
  !revaluedUnder126_77 && !fullyDepreciated && decide (done ≤ ⟨1979, 12, 31⟩)

/-- Source: DL 430/1978 [corpo] art. 1 n.º 2 (vigor 1979-07-07). Balance sheet year carrying the revaluation: 1978
unless made too late for it, then 1979. -/
def revaluationBalanceYear (fitsIn1978Balance : Bool) : Nat := if fitsIn1978Balance then 1978 else 1979

/-- Uses of the revaluation reserve (art. 5). -/
inductive ReserveUse | coverLosses | capitalIncrease | dissolution | other
  deriving DecidableEq, Repr

/-- Source: DL 430/1978 [corpo] art. 5 n.º 2 (vigor 1979-07-07). Ceiling for loss cover: losses accumulated to
1978-12-31 net of the undistributed profits to that date (cents, never negative). -/
def lossCoverCeiling (accumulatedLosses undistributedProfits : Cents) : Cents :=
  max (accumulatedLosses - undistributedProfits) 0

/-- Source: DL 430/1978 [corpo] art. 5 n.º 2 a 4 (vigor 1979-07-07). A use of `amount` of the reserve is lawful when it
covers losses within the ceiling, increases capital, or occurs on dissolution, and in every case only after the date
of the balance sheet showing the revaluation. -/
def reserveUseLawful (u : ReserveUse) (amount losses profits : Cents) (balanceDate useDate : Date) : Bool :=
  decide (balanceDate < useDate) &&
    match u with
    | .coverLosses => decide (amount ≤ lossCoverCeiling losses profits)
    | .capitalIncrease | .dissolution => true
    | .other => false

/-- Source: DL 430/1978 [corpo] art. 11 (vigor 1900-01-01). Fine for misuse of the reserve against art. 5 n.º 3: 30 %
of the reserve improperly used (exact, 10⁻⁵ cent), owed jointly by the taxpayer and its officers in office. -/
def misuseFine (misused : Cents) : Int := scaled misused 30000

/-! ## DL 220/1983 — housing loans -/

/-- Source: DL 220/1983 [corpo] art. 6 (vigor 1900-01-01). Maximum loan (10⁻⁵ cent): 100 % of works and indirect
costs (a)), or 85 % of the valuation on acquisition (b)). -/
def maxLoan (acquisition : Bool) (worksAndIndirectCost valuation : Cents) : Int :=
  if acquisition then scaled valuation 85000 else scaled worksAndIndirectCost 100000

/-! ## DL 168/1985 [anexo] — FLAD statutes -/

/-- Source: DL 168/1985 [anexo] art. 8 n.º 1 (vigor 2013-08-05). The board has three to five members. -/
def boardSizeValid (n : Nat) : Bool := decide (3 ≤ n ∧ n ≤ 5)

/-- Source: DL 168/1985 [anexo] art. 8 n.º 3 (vigor 2013-08-05). Five-year mandate, renewable consecutively only once:
at most two consecutive mandates (10 years). -/
def boardConsecutiveMandatesValid (k : Nat) : Bool := decide (1 ≤ k ∧ k ≤ 2)

/-- Source: DL 168/1985 [anexo] art. 8 n.º 5 (vigor 2013-08-05). An extraordinary meeting is convened by the president
on his own initiative, at the request of at least two members, or at the executive council's request. -/
def boardExtraordinaryMeeting (presidentInitiative : Bool) (requestingMembers : Nat) (executiveRequest : Bool) : Bool :=
  presidentInitiative || decide (2 ≤ requestingMembers) || executiveRequest

/-- Majority of those present with the president's casting vote on a tie. -/
def majorityWithCasting (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (no < yes) || (decide (yes = no) && presidentYes)

/-- Source: DL 168/1985 [anexo] art. 8 n.º 6 e 7 (vigor 2013-08-05). A board resolution passes when a majority of the
members is present and a majority of the votes present is in favour, the president breaking ties. -/
def boardResolutionPasses (members present yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (members < 2 * present) && decide (yes + no ≤ present) && majorityWithCasting yes no presidentYes

/-- Source: DL 168/1985 [anexo] art. 9 n.º 1 e 4 (vigor 2013-08-05). The executive council: three board members;
majority with the president's casting vote. -/
def executiveValid (executive board : List Nat) : Bool :=
  executive.length == 3 && executive.Nodup && executive.all (· ∈ board)

/-- Source: DL 168/1985 [anexo] art. 9 n.º 4 (vigor 2013-08-05). Executive resolution: majority, president's casting
vote on a tie. -/
def executiveResolutionPasses (yes no : Nat) (presidentYes : Bool) : Bool := majorityWithCasting yes no presidentYes

/-- Source: DL 168/1985 [anexo] art. 12 n.º 1 e 2 (vigor 2013-08-05). The board of curadores has five to seven
members, two of them indicated by the US Ambassador. -/
def curadoresValid (n usIndicated : Nat) : Bool := decide (5 ≤ n ∧ n ≤ 7 ∧ usIndicated = 2)

/-- Source: DL 168/1985 [anexo] art. 12 n.º 3 e 4 (vigor 2013-08-05). Mandate length in years: seven, except four for
the three members of the first designation's short group, which must include the two US-indicated members. -/
def curadorMandateYears (firstDesignationShortGroup : Bool) : Nat := if firstDesignationShortGroup then 4 else 7

/-- Source: DL 168/1985 [anexo] art. 12 n.º 4 (vigor 2013-08-05). The first short group: exactly three members, both
US-indicated members among them (members as ids). -/
def firstShortGroupValid (shortGroup usIndicated : List Nat) : Bool :=
  shortGroup.length == 3 && shortGroup.Nodup && usIndicated.all (· ∈ shortGroup)

/-- Source: DL 168/1985 [anexo] art. 12 n.º 5 d) (vigor 2013-08-05). Exclusion by secret ballot needs two thirds of the
council (read as two thirds of its members) and a ground (indignity, grave fault, manifest disinterest). -/
def curadorExcluded (members votesFor : Nat) (ground : Bool) : Bool := ground && decide (2 * members ≤ 3 * votesFor)

/-- Source: DL 168/1985 [anexo] art. 12 n.º 6 e 9 (vigor 2013-08-05). The president is elected by an absolute majority
of the members; ordinary resolutions by majority with the president's casting vote. -/
def curadoresPresidentElected (members votesFor : Nat) : Bool := decide (members < 2 * votesFor)

/-- Source: DL 168/1985 [anexo] art. 12 n.º 9 (vigor 2013-08-05). Ordinary resolution of the curadores. -/
def curadoresResolutionPasses (yes no : Nat) (presidentYes : Bool) : Bool := majorityWithCasting yes no presidentYes

/-- Source: DL 168/1985 [anexo] art. 12 n.º 10 e 11 b) (vigor 2013-08-05). Board members chosen by the curadores may
not be curadores themselves; board members sit in the curadores' meetings without a vote. -/
def boardChoiceValid (chosen curadores : List Nat) : Bool := chosen.all (fun x => !(x ∈ curadores))

/-- Fiscal único eligible kinds (art. 13 n.º 2). -/
inductive AuditorKind | roc | sroc | auditFirm | other
  deriving DecidableEq, Repr

/-- Source: DL 168/1985 [anexo] art. 13 n.º 1 e 2 (vigor 2013-08-05). The fiscal único is a ROC, a SROC or an audit
firm, appointed by the board on the executive council's proposal, for a three-year mandate. -/
def fiscalUnicoValid (k : AuditorKind) (proposedByExecutive : Bool) (mandateYears : Nat) : Bool :=
  k != .other && proposedByExecutive && mandateYears == 3

/-- With a seven-member council, exclusion needs five votes. -/
theorem flad_exclusion_seven_needs_five (v : Nat) :
    curadorExcluded 7 v true = true ↔ 5 ≤ v := by
  simp [curadorExcluded]; omega

/-! ## DL 243/1986 — health and safety in commercial establishments and offices -/

/-- Source: DL 243/1986 [decreto] art. 4 (vigor 1900-01-01). The Regulamento enters into force 180 days after
publication (1986-08-20, DR n.º 190/1986). -/
def dl243RegulationInForce : Date := Date.addDays ⟨1986, 8, 20⟩ 180

example : dl243RegulationInForce = ⟨1987, 2, 16⟩ := by decide

/-- A workplace, lengths in cm, area in cm², volume in dm³. -/
structure Workplace where
  freeAreaPerWorker : Nat
  spacingBetweenPosts : Nat
  volumePerWorker : Nat
  ceilingHeight : Nat
  adaptedBuilding : Bool
  storageOnlyNoPermanence : Bool

/-- Source: DL 243/1986 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Minimum ceiling height: 3 m; 2,70 m in adapted
buildings; 2,20 m for storage-only rooms without permanence of workers. -/
def minCeiling (w : Workplace) : Nat :=
  if w.storageOnlyNoPermanence then 220 else if w.adaptedBuilding then 270 else 300

/-- Source: DL 243/1986 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Requirements a) to d): free area ≥ 2 m², spacing ≥
80 cm, volume ≥ 10 m³ per worker, ceiling height not below the applicable minimum. -/
def workplaceCompliant (w : Workplace) : Bool :=
  decide (20000 ≤ w.freeAreaPerWorker) && decide (80 ≤ w.spacingBetweenPosts) &&
    decide (10000 ≤ w.volumePerWorker) && decide (minCeiling w ≤ w.ceilingHeight)

/-- Source: DL 243/1986 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Establishments already operating when the diploma
entered into force with a ceiling below the n.º 2 c) minimum must have complementary air-renewal means. -/
def needsAirRenewal (w : Workplace) (preexisting : Bool) : Bool :=
  preexisting && decide (w.ceilingHeight < (if w.adaptedBuilding then 270 else 300))

end Law.Acts.Varios.P1978
