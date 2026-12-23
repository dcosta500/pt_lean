import Law.Common

/-!
# Varios — batch 1837 (Block 7)

## Articles formalized
* DL 357/1984 [corpo] (Estatutos da Academia Portuguesa da História) art. 49 (two-thirds approval of publication
  opinions) and art. 62 (revision of the statutes: who may request, 10-day notice, second call one hour later,
  quorum 20 / 10, voting mode).
* DL 141/2009 [corpo] (sports facilities) art. 13 n.º 4 (list of alvarás by the end of the 1st quarter), art. 19
  (lapse of the operating title), art. 22 n.º 2 (48 hours to send the auto de notícia), art. 26 (accessory sanctions,
  2-year cap, 30-day posting), art. 27 (suspension powers, extraordinary inspection within 5 days), art. 31
  (2 years for existing facilities), art. 34 (entry into force 60 days after publication on 2009-06-16).
* DL 101/2011 [corpo] (natural-gas social tariff) art. 3 (discount by despacho, published by 20 September for the next
  year), art. 5 (cumulative eligibility, ≤ 500 m3, one connection point), art. 6 (automatic attribution unless
  opposed within 30 days; September confirmation; 30 days to report loss of requirements), art. 8 (information duty
  towards low-pressure clients ≤ 500 m3), art. 10 (evaluation in 2013 and in the last six months of each later
  four-year period).
* DL 57/2011 [decreto] art. 12 (identify suppliers / customers over at least 10 years), art. 27 n.º 4 (provisional
  measure deemed justified after two months without objection).
* DL 117-A/2012 [corpo] (ESPAP) art. 7 (CIC: two ordinary meetings a year, extraordinary on request of one third,
  5 working days of notice, unpaid), art. 9-A (pay caps 75 / 65 / 50 % of the vogal's total pay), art. 19
  (extinction of GeRAP and ANCP within 90 working days), art. 24-A n.º 3 (authorisation above the reference pay).
* DL 74/2012 [corpo] (end of regulated gas tariffs) art. 1 (scope ≤ 10 000 m3; vulnerable clients = DL 101/2011
  social-tariff clients), art. 2 (extinction dates 2012-07-01 / 2013-01-01; free prices; vulnerable clients may stay
  with the last-resort supplier), art. 4 (transitional tariff = energy + access + commercialisation + aggravation
  factor; no aggravation for vulnerable clients; no indexation by free-market suppliers).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Cents`, `Law.Rate`); volumes in whole m3.
* Periods in months / years end on the corresponding day of the final month, or on its last day if there is none
  (`addMonths`); "60 dias após a sua publicação" is publication date + 60 days (DL 141/2009 → 2009-08-15).
* Working days: Monday–Friday that are not holidays; holidays are an input `hol`. The minimum
  notice of DL 117-A/2012 art. 7 n.º 7 is counted back: at least five from the day of the
  convocation, which counts, to the eve of the meeting.
* DL 357/1984 art. 49 n.º 2: "no mínimo, por dois terços" read as `3 · signatories ≥ 2 · members`.
  Art. 62 n.º 4: the second call one hour after the first exists only "se os avisos desta assim o indicarem"; a
  second call is otherwise not available (`secondCallAllowed`).
* DL 141/2009 art. 19 n.º 1 a): "período superior a seis meses" is strict; closure for conservation / rehabilitation
  works never counts. Art. 22 n.º 2 measured in whole hours from the verification of the infraction. Art. 26 n.º 2:
  "duração máxima de dois anos contados a partir da decisão condenatória". Art. 27 n.º 5: 5 calendar days from the
  communication of the suspension decision.
* DL 101/2011 art. 6 n.º 4: 30 calendar days from receipt of the individual information; no opposition in time →
  automatic attribution. Art. 2 (vulnerability) is outside the batch and is a `Bool` input. Art. 10: "cada período
  subsequente de quatro anos" read as the four-year periods following 2013 (2014–2017, 2018–2021, …), so the
  evaluation windows are 1 July – 31 December of 2017, 2021, …; a reading counting periods from 2013 itself would
  shift the windows to 2016, 2020, … (the text does not fix the start).
* DL 57/2011 art. 12: the duty covers supplies dated no earlier than 10 years before the request.
* DL 117-A/2012 art. 9-A: pay ≤ rate × vogal total pay, exact (`100000 · pay ≤ rate · vogal`). The n.º 4 option for
  the pay of the category of origin needs prior board authorisation; the text does not say whether the n.º 2 caps
  then still apply (modelled as an alternative, uncapped, subject to authorisation; noted, not a finding).
  Art. 7 n.º 6: an extraordinary meeting is convened by the president on his initiative or on the request of at least
  one third of the members (`3 · requesters ≥ members`). The reference pay of art. 24-A n.º 3 (DL 80/2025 art. 4) is a
  parameter; the entry-into-force date of DL 117-A/2012 (art. 19) is a parameter.
* DL 74/2012 art. 4 n.º 2: the aggravation amount is fixed by a portaria (n.º 3) and is an input.

## Theorems of interest
* `socialTariff_client_informed`: every client eligible under DL 101/2011 art. 5 is within the art. 8 information
  duty (same 500 m3 threshold, both low pressure).
* `socialTariff_client_late_extinction`: every art. 5-eligible client falls in the later (2013-01-01) extinction band
  of DL 74/2012 art. 2.
* `vulnerable_tariff_le`: DL 74/2012 art. 4 n.º 8 never makes the vulnerable client pay more.
* `pay_caps_ordered`, `quorum_second_call_lower`, `entryIntoForce_value`, `regularisation_deadline_value`.

## Notes (not findings)
* DL 141/2009 art. 27 n.º 3 says "Sem prejuízo do disposto no número anterior, quando ocorram as situações nele
  previstas" and n.º 4 "Nos casos previstos no número anterior"; the chain of references works (n.º 4 → n.º 3 → n.º 2
  health-risk situations); encoded as such.
* DL 57/2011 art. 27 n.º 1 d)–e) reads "; ee)" in the DB text (DB artefact).
* DL 117-A/2012 art. 19 is a spent transitional rule (2012 extinctions); encoded with its deadline anyway.

## Findings
None.

## Left out
DL 141/2009 art. 13 n.º 1–3, art. 22 n.º 1, art. 19 n.º 2 (competences and a reference to DL 48/2011);
DL 101/2011 art. 6 n.º 1–3 (data flows), art. 5 n.º 3 (principles); DL 117-A/2012 art. 7 n.º 1–5 (composition and
competences), art. 24-A n.º 1, 2, 4; DL 57/2011 art. 27 n.º 1–3 (content of the notification).
-/

namespace Law.Acts.Varios.P1837

open Law

/-! ## Calendar helpers -/

/-- Monday–Friday and not a holiday (`hol` is an input). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := Date.weekday t < 5 && !hol t

/-- First working day strictly after `t` (search bounded at 31 days). -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : Date :=
  let rec go : Nat → Nat → Date
    | 0, k => Date.addDays t k
    | fuel + 1, k => if isWorkingDay hol (Date.addDays t k) then Date.addDays t k else go fuel (k + 1)
  go 31 1

/-- The `k`-th working day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay hol (addWorkingDays hol t k)

/-- `t` plus `k` months: same day of the target month, or its last day if it has none. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## DL 357/1984 — Academia Portuguesa da História -/

/-- Source: DL 357/1984 [corpo] art. 49 n.º 2 (vigor 1900-01-01). A favourable opinion on publication is approved iff
signed by at least two thirds of the members of the commission. -/
def opinionApproved (members signatories : Nat) (favourable : Bool) : Bool :=
  favourable && signatories ≤ members && decide (2 * members ≤ 3 * signatories)

theorem opinion_three_members_two_suffice : opinionApproved 3 2 true = true := by decide
theorem opinion_four_members_two_fail : opinionApproved 4 2 true = false := by decide

/-- More signatories never undo an approval (within the commission size). -/
theorem opinion_monotone (n s s' : Nat) (h : s ≤ s') (hs : s' ≤ n) (ha : opinionApproved n s true = true) :
    opinionApproved n s' true = true := by
  simp [opinionApproved] at *; omega

/-- Source: DL 357/1984 [corpo] art. 62 n.º 1 (vigor 1900-01-01). A revision of the Statutes or internal regulation
may be requested only by the academic council or by 15 académicos de número. -/
def revisionRequestValid (byCouncil : Bool) (numerarySignatories : Nat) : Bool :=
  byCouncil || decide (15 ≤ numerarySignatories)

/-- Source: DL 357/1984 [corpo] art. 62 n.º 4 (vigor 1900-01-01). Convocations sent at least 10 days in advance. -/
def revisionNoticeOk (sent session : Date) : Bool := decide (Date.addDays sent 10 ≤ session)

/-- Source: DL 357/1984 [corpo] art. 62 n.º 4 (vigor 1900-01-01). The second call, one hour after the first, is
possible only if the notices of the first call so indicate. -/
def secondCallAllowed (noticeIndicatesSecondCall : Bool) : Bool := noticeIndicatesSecondCall

/-- Source: DL 357/1984 [corpo] art. 62 n.º 4 (vigor 1900-01-01). Minutes after the first call at which the second
call opens. -/
def secondCallDelayMinutes : Nat := 60

/-- Source: DL 357/1984 [corpo] art. 62 n.º 5 (vigor 1900-01-01). Quorum: 20 at the first call, 10 at the second. -/
def revisionQuorum (secondCall : Bool) : Nat := if secondCall then 10 else 20

/-- Source: DL 357/1984 [corpo] art. 62 n.º 4 e 5 (vigor 1900-01-01). The revision session can deliberate. -/
def revisionSessionQuorate (secondCall noticeIndicatesSecondCall : Bool) (present : Nat) : Bool :=
  (!secondCall || secondCallAllowed noticeIndicatesSecondCall) && decide (revisionQuorum secondCall ≤ present)

inductive VoteMode | byArticle | whole
  deriving DecidableEq, Repr

/-- Source: DL 357/1984 [corpo] art. 62 n.º 6 (vigor 1900-01-01). Voting the project as a whole excludes discussion. -/
def discussionAllowed : VoteMode → Bool
  | .byArticle => true
  | .whole => false

theorem quorum_second_call_lower : revisionQuorum true < revisionQuorum false := by decide

/-- Without a second-call notice, 10 present never suffice, even after the hour has passed. -/
theorem second_call_needs_notice (p : Nat) (hp : p < 20) :
    revisionSessionQuorate true false p = false ∧ revisionSessionQuorate false false p = false := by
  simp [revisionSessionQuorate, secondCallAllowed, revisionQuorum]; omega

/-! ## DL 141/2009 — instalações desportivas -/

/-- Source: DL 141/2009 [corpo] art. 34 (vigor 1900-01-01). Publication date (DR n.º 114/2009, 2009-06-16). -/
def dl141Publication : Date := ⟨2009, 6, 16⟩

/-- Source: DL 141/2009 [corpo] art. 34 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def dl141EntryIntoForce : Date := Date.addDays dl141Publication 60

theorem entryIntoForce_value : dl141EntryIntoForce = ⟨2009, 8, 15⟩ := by decide +kernel

/-- Source: DL 141/2009 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Existing facilities: two years from entry into force
to issue the art. 18 declaration. -/
def regularisationDeadline : Date := addYears dl141EntryIntoForce 2

/-- Source: DL 141/2009 [corpo] art. 31 n.º 1, 2 e 4 (vigor 1900-01-01). An existing facility (municipal ones
included) regularised in time. -/
def existingFacilityTimely (declared : Date) : Bool := decide (declared ≤ regularisationDeadline)

theorem regularisation_deadline_value : regularisationDeadline = ⟨2011, 8, 15⟩ := by decide +kernel

/-- Source: DL 141/2009 [corpo] art. 13 n.º 4 (vigor 1900-01-01). The municipality sends the list of alvarás to the
IDP by the end of the 1st quarter of each year. -/
def alvaraListDeadline (y : Nat) : Date := ⟨y, 3, 31⟩

def alvaraListTimely (y : Nat) (sent : Date) : Bool := decide (sent ≤ alvaraListDeadline y)

structure FacilityStatus where
  closedSince : Option Date      -- start of an ongoing closure
  closureForWorks : Bool         -- closure due to conservation / rehabilitation works
  alteringWorks : Bool           -- works altering morphology / functional or use conditions
  worksAdaptToNewNorms : Bool    -- those works result from adaptation to new technical / safety norms

/-- Source: DL 141/2009 [corpo] art. 19 n.º 1 (vigor 2012-05-26). The operating title lapses (a) after a closure
longer than six months not due to conservation/rehabilitation works, or (b) after altering works not resulting from
adaptation to new technical and safety norms. -/
def titleLapsed (s : FacilityStatus) (today : Date) : Bool :=
  (match s.closedSince with
   | some c => !s.closureForWorks && decide (addMonths c 6 < today)
   | none => false)
  || (s.alteringWorks && !s.worksAdaptToNewNorms)

theorem works_closure_never_lapses (c today : Date) :
    titleLapsed ⟨some c, true, false, false⟩ today = false := by simp [titleLapsed]

/-- Exactly six months closed is not yet "superior a seis meses". -/
theorem six_months_exact_no_lapse : titleLapsed ⟨some ⟨2024, 1, 10⟩, false, false, false⟩ ⟨2024, 7, 10⟩ = false ∧
    titleLapsed ⟨some ⟨2024, 1, 10⟩, false, false, false⟩ ⟨2024, 7, 11⟩ = true := by decide

/-- Source: DL 141/2009 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The auto de notícia is sent to the municipality /
ASAE within at most 48 hours. -/
def autoSentTimely (hoursAfterVerification : Nat) : Bool := decide (hoursAfterVerification ≤ 48)

inductive AccessorySanction | interdiction | closureAndCassation | suspension
  deriving DecidableEq, Repr

inductive Publicity | posting | newspaper
  deriving DecidableEq, Repr

/-- Source: DL 141/2009 [corpo] art. 26 n.º 2 (vigor 1900-01-01). An accessory sanction lasts at most two years from
the conviction decision. -/
def accessorySanctionLawful (_s : AccessorySanction) (decision endDate : Date) : Bool :=
  decide (endDate ≤ addYears decision 2)

/-- Source: DL 141/2009 [corpo] art. 26 n.º 2 e 3 (vigor 1900-01-01). After the sanction a new declaration of opening is
required; a suspension is entered in the register for its duration and the title is cassated. -/
def newDeclarationRequired (_s : AccessorySanction) : Bool := true

def suspensionRegistered (s : AccessorySanction) : Bool := s == .suspension

/-- Source: DL 141/2009 [corpo] art. 26 n.º 4 (vigor 1900-01-01). Posting lasts 30 days; newspaper publication is paid
by the entity responsible for the facility. -/
def postingDays : Nat := 30

def publicityPaidByOperator : Publicity → Bool
  | .posting => false
  | .newspaper => true

structure SuspensionCase where
  exceptionalOrGraveRisk : Bool  -- n.º 1 exceptional situations / risk to users' safety
  accident : Bool
  breachOfRules : Bool
  gravePublicHealthRisk : Bool   -- n.º 2

/-- Source: DL 141/2009 [corpo] art. 27 n.º 1 (vigor 1900-01-01). ASAE may suspend the facility immediately. -/
def asaeMaySuspend (c : SuspensionCase) : Bool := c.exceptionalOrGraveRisk || c.accident || c.breachOfRules

/-- Source: DL 141/2009 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Health authorities may suspend for grave public-health
risk. -/
def healthAuthorityMaySuspend (c : SuspensionCase) : Bool := c.gravePublicHealthRisk

/-- Source: DL 141/2009 [corpo] art. 27 n.º 3 e 4 (vigor 1900-01-01). In the n.º 2 cases the owner informs the
municipality, which may suspend and order an extraordinary inspection. -/
def municipalityMaySuspend (c : SuspensionCase) : Bool := c.gravePublicHealthRisk

/-- Source: DL 141/2009 [corpo] art. 27 n.º 5 (vigor 1900-01-01). The extraordinary inspection takes place within five
days of the communication of the decision. -/
def inspectionTimely (communicated inspected : Date) : Bool :=
  decide (communicated ≤ inspected) && decide (inspected ≤ Date.addDays communicated 5)

/-! ## DL 101/2011 — tarifa social de gás natural -/

/-- Source: DL 101/2011 [corpo] art. 3 n.º 4 (vigor 2016-03-31). The discount despacho for tariffs of year `y + 1`
is published by 20 September of year `y`. -/
def discountDespachoDeadline (tariffYear : Nat) : Date := ⟨tariffYear - 1, 9, 20⟩

/-- Source: DL 101/2011 [corpo] art. 3 n.º 1, 2 e 4 (vigor 2016-03-31). The social tariff: access tariff minus the
discount fixed by despacho, applicable for the next year only if published in time. -/
def socialAccessTariff (accessTariff discount : Cents) (published : Date) (tariffYear : Nat) : Option Cents :=
  if published ≤ discountDespachoDeadline tariffYear then some (accessTariff - discount) else none

structure GasClient where
  holdsSupplyContract : Bool
  domesticPermanentHome : Bool    -- exclusively domestic use in permanent housing
  lowPressure : Bool
  annualConsumptionM3 : Nat
  vulnerable : Bool               -- DL 101/2011 art. 2 (outside the batch)

/-- Source: DL 101/2011 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Cumulative conditions for the social tariff
(annual consumption ≤ 500 m3). -/
def socialTariffEligible (c : GasClient) : Bool :=
  c.vulnerable && c.holdsSupplyContract && c.domesticPermanentHome && c.lowPressure
    && decide (c.annualConsumptionM3 ≤ 500)

/-- Source: DL 101/2011 [corpo] art. 5 n.º 2 (vigor 1900-01-01). At most one connection point per client. -/
def connectionPointsOk (pointsWithSocialTariff : Nat) : Bool := decide (pointsWithSocialTariff ≤ 1)

/-- Source: DL 101/2011 [corpo] art. 6 n.º 4 (vigor 2016-03-31). The tariff is attributed automatically unless the
beneficiary opposes within 30 days of the information. -/
def automaticallyAttributed (informed : Date) (opposition : Option Date) : Bool :=
  match opposition with
  | some o => !decide (o ≤ Date.addDays informed 30)
  | none => true

theorem no_opposition_attributed (d : Date) : automaticallyAttributed d none = true := rfl

/-- Source: DL 101/2011 [corpo] art. 6 n.º 5 (vigor 2016-03-31). The tariff is maintained in year `y` only if the
vulnerability is confirmed in September of `y`. -/
def maintained (y : Nat) (confirmation : Option Date) : Bool :=
  match confirmation with
  | some d => d.y == y && d.m == 9
  | none => false

/-- Source: DL 101/2011 [corpo] art. 6 n.º 7 (vigor 2016-03-31). Loss of requirements reported within 30 days. -/
def lossReportedTimely (lost reported : Date) : Bool := decide (reported ≤ Date.addDays lost 30)

/-- Source: DL 101/2011 [corpo] art. 8 (vigor 2016-03-31). Suppliers must inform low-pressure clients with annual
consumption ≤ 500 m3 about the social tariff in the invoice documentation. -/
def mustReceiveTariffInfo (c : GasClient) : Bool := c.lowPressure && decide (c.annualConsumptionM3 ≤ 500)

theorem socialTariff_client_informed (c : GasClient) (h : socialTariffEligible c = true) :
    mustReceiveTariffInfo c = true := by
  simp only [socialTariffEligible, mustReceiveTariffInfo, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1.2, h.2⟩

/-- Source: DL 101/2011 [corpo] art. 10 (vigor 1900-01-01). Evaluation in 2013, then in the last six months of each
subsequent four-year period (reading: periods 2014–2017, 2018–2021, …). -/
def evaluationWindow : Nat → Date × Date
  | 0 => (⟨2013, 1, 1⟩, ⟨2013, 12, 31⟩)
  | k + 1 => (⟨2013 + 4 * (k + 1), 7, 1⟩, ⟨2013 + 4 * (k + 1), 12, 31⟩)

theorem evaluation_windows_example : evaluationWindow 1 = (⟨2017, 7, 1⟩, ⟨2017, 12, 31⟩) := rfl

/-! ## DL 57/2011 — equipamentos sob pressão transportáveis -/

/-- Source: DL 57/2011 [decreto] art. 12 n.º 1 (vigor 1900-01-01). On request, economic operators identify their
suppliers and customers for a period of at least 10 years: the duty covers supplies within 10 years of the request. -/
def identificationDue (supply request : Date) : Bool :=
  decide (supply ≤ request) && decide (addYears supply 10 ≥ request)

/-- Source: DL 57/2011 [decreto] art. 27 n.º 4 (vigor 1900-01-01). A provisional measure is deemed justified if no
objection is raised by the Commission or any Member State within two months of receipt of the information. -/
def measureDeemedJustified (received today : Date) (objection : Option Date) : Bool :=
  decide (addMonths received 2 < today) &&
    match objection with
    | some o => !decide (o ≤ addMonths received 2)
    | none => true

/-! ## DL 117-A/2012 — ESPAP -/

/-- Source: DL 117-A/2012 [corpo] art. 7 n.º 6 (vigor 2024-11-29). At least two ordinary meetings per year. -/
def cicOrdinaryOk (ordinaryMeetingsInYear : Nat) : Bool := decide (2 ≤ ordinaryMeetingsInYear)

/-- Source: DL 117-A/2012 [corpo] art. 7 n.º 6 (vigor 2024-11-29). Grounds for an extraordinary meeting: the
president's initiative or the request of at least one third of the members. -/
def cicExtraordinaryGround (presidentInitiative : Bool) (members requesters : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesters)

/-- Convocation at least five working days before the meeting, counted back from it.

Source: DL 117-A/2012 [corpo] art. 7 n.º 7 (vigor 2024-11-29); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def cicNoticeOk (hol : Date → Bool) (convened meeting : Date) : Bool :=
  decide (addWorkingDays hol (Date.ofDays (convened.toDays - 1)) 5 < meeting)

/-- For a meeting on Friday 20 March 2026 (no holidays), Sunday the 15th is too late and Friday the
13th is in time. -/
example :
    let convenedOn := fun convened : Date => cicNoticeOk (fun _ => false) convened ⟨2026, 3, 20⟩
    convenedOn ⟨2026, 3, 15⟩ = false ∧ convenedOn ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: DL 117-A/2012 [corpo] art. 7 n.º 8 (vigor 2024-11-29). CIC functions are unpaid. -/
def cicPay : Cents := 0

inductive EspapPost | diretor | coordenador | chefeEquipa
  deriving DecidableEq, Repr

/-- Source: DL 117-A/2012 [corpo] art. 9-A n.º 2 (vigor 2026-11-03). Cap as a share of the vogal's total pay. -/
def payCapRate : EspapPost → Rate
  | .diretor => 75000
  | .coordenador => 65000
  | .chefeEquipa => 50000

/-- Source: DL 117-A/2012 [corpo] art. 9-A n.º 2, 3 e 4 (vigor 2026-11-03). Total pay (all components) within the
cap, unless the holder opted, with prior board authorisation, for the pay of the category of origin. -/
def espapPayLawful (p : EspapPost) (vogalTotal pay : Cents) (optOrigin boardAuthorised : Bool) : Bool :=
  if optOrigin then boardAuthorised else decide (100000 * pay ≤ payCapRate p * vogalTotal)

theorem pay_caps_ordered :
    payCapRate .chefeEquipa < payCapRate .coordenador ∧ payCapRate .coordenador < payCapRate .diretor ∧
    payCapRate .diretor < 100000 := by decide

/-- No capped post can lawfully earn as much as a (positively paid) vogal. -/
theorem capped_below_vogal (p : EspapPost) (v : Cents) (hv : 0 < v) :
    espapPayLawful p v v false false = false := by
  unfold Cents at *
  cases p <;> simp [espapPayLawful, payCapRate] <;> omega

/-- Source: DL 117-A/2012 [corpo] art. 19 n.º 2 e 6 (vigor 1900-01-01). Extinction of GeRAP and ANCP (and their
accounts) within 90 working days after entry into force. -/
def extinctionDeadline (hol : Date → Bool) (entryIntoForce : Date) : Date := addWorkingDays hol entryIntoForce 90

/-- Source: DL 117-A/2012 [corpo] art. 19 n.º 4 e 5 (vigor 1900-01-01). Mandates cease on entry into force but board
members stay in office as liquidators until the extinction is concluded. -/
def boardInOffice (entryIntoForce concluded today : Date) : Bool :=
  decide (today < entryIntoForce) || decide (today ≤ concluded)

/-- Source: DL 117-A/2012 [corpo] art. 24-A n.º 3 (vigor 2026-05-27). Agreements with pay above the DL 80/2025 art. 4
reference need the legally required authorisations. -/
def cedenciaNeedsAuthorisation (agreedPay referencePay : Cents) : Bool := decide (referencePay < agreedPay)

/-! ## DL 74/2012 — extinção das tarifas reguladas de gás natural -/

/-- Source: DL 74/2012 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Scope: final clients with annual consumption ≤ 10 000 m3. -/
def inScope74 (annualM3 : Nat) : Bool := decide (annualM3 ≤ 10000)

/-- Source: DL 74/2012 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Economically vulnerable clients are those who can
benefit from the DL 101/2011 social tariff. -/
def vulnerable74 (c : GasClient) : Bool := socialTariffEligible c

/-- Source: DL 74/2012 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Extinction date of the regulated tariff:
2012-07-01 above 500 m3, 2013-01-01 up to 500 m3; none outside scope. -/
def regulatedTariffExtinction (annualM3 : Nat) : Option Date :=
  if annualM3 ≤ 500 then some ⟨2013, 1, 1⟩
  else if annualM3 ≤ 10000 then some ⟨2012, 7, 1⟩
  else none

/-- Source: DL 74/2012 [corpo] art. 2 n.º 2 e 3 (vigor 1900-01-01). A new contract on `d` with the last-resort
supplier at a non-free price is allowed only before extinction, or for a vulnerable client. -/
def lastResortContractAllowed (c : GasClient) (d : Date) : Bool :=
  vulnerable74 c ||
    match regulatedTariffExtinction c.annualConsumptionM3 with
    | some e => decide (d < e)
    | none => true

theorem socialTariff_client_late_extinction (c : GasClient) (h : socialTariffEligible c = true) :
    regulatedTariffExtinction c.annualConsumptionM3 = some ⟨2013, 1, 1⟩ := by
  simp [socialTariffEligible] at h
  simp [regulatedTariffExtinction, h.2]

/-- Source: DL 74/2012 [corpo] art. 4 n.º 1 (vigor 2015-01-31). Last-resort suppliers keep supplying in-scope clients
who did not switch, until the date fixed by portaria (`endDate`). -/
def lastResortSupplyDue (annualM3 : Nat) (switched : Bool) (endDate today : Date) : Bool :=
  inScope74 annualM3 && !switched && decide (today < endDate)

/-- Source: DL 74/2012 [corpo] art. 4 n.º 2 e 8 (vigor 2015-01-31). Transitional tariff: energy + access +
commercialisation plus the aggravation amount, which is not added for vulnerable clients. -/
def transitionalTariff (energy access commercial aggravation : Cents) (vulnerable : Bool) : Cents :=
  energy + access + commercial + (if vulnerable then 0 else aggravation)

/-- Source: DL 74/2012 [corpo] art. 4 n.º 5 e 6 (vigor 2015-01-31). A free-market price clause indexed to the
transitional tariff, or revised by indexation to the aggravation mechanism, is not allowed (n.º 6: null). -/
def freeMarketClauseValid (indexedToTransitional revisedByMechanism : Bool) : Bool :=
  !indexedToTransitional && !revisedByMechanism

theorem vulnerable_tariff_le (e a c g : Cents) (hg : 0 ≤ g) :
    transitionalTariff e a c g true ≤ transitionalTariff e a c g false := by
  unfold Cents at *
  simp [transitionalTariff]; omega

end Law.Acts.Varios.P1837
