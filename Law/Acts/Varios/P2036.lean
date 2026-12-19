import Law.Common

/-!
# Varios, batch 2036 — TNSJ planning instruments (DL 159/2007), Cinemateca (DL 94/2007), ADSE
# beneficiaries (DL 122/2007), julgados de paz hours (DL 289/2009), air-traffic controllers' early pension
# (DL 155/2009), toll discounts (DL 67-A/2010), electronic prescription (DL 106-A/2010), Conselho Nacional do
# Desporto (DL 266-A/2012), INMLCF (DL 166/2012), price revision scope (DL 190/2012), DL 222/2009 entry into force

## Articles formalized
* DL 159/2007 [anexo] art. 17 (mandatory forecast-management instruments; plans with a three-year horizon).
* DL 94/2007 [corpo] art. 16 (option for the individual labour contract within 90 days of notification or of
  publication of the lists; written irrevocable declaration; link ends on publication in DR 2.ª série),
  art. 17 (internal regulations sent for approval within 90 days of entry into force).
* DL 122/2007 [corpo] art. 4 (holders: bond > six months, retired, special mobility; family members;
  dependent ascendants below 60 % of the IAS; survivors keep status; registration required).
* DL 289/2009 [corpo] art. 5 (open every working day, optionally weekends/holidays; hours within 8:30–22:00).
* DL 222/2009 [corpo] art. 12 (in force 90 days after publication on 2009-09-11 → 2009-12-10).
* DL 155/2009 [corpo] art. 3 (access age 60; 22 civil years of operational earnings records at that age),
  art. 5 (loss of the pension on operational ATC work, or on work in the same company/group within three years;
  30-day duty to report work in the sector), art. 6 (charges split 60 % employers / 40 % State).
* DL 67-A/2010 [decreto] art. 5 (annex I: 50 % discount, 75 % for electric/non-polluting; annex II: exempt).
* DL 106-A/2010 [corpo] art. 7 (portaria within 90 days of publication on 2010-10-01), art. 9 (old prescription
  forms usable up to 2011-02-28).
* DL 266-A/2012 [corpo] art. 5 n.º 3–4 and art. 6 n.º 1, 3, 5 (meetings, two-thirds extraordinary request,
  31 August / 15 September deadlines, eleven Comissão seats), art. 8 (regimentos within 90 days of taking
  office), art. 12 (two-year renewable term, loss of quality, prorogation up to six months, end with the
  minister's term, unpaid).
* DL 166/2012 [corpo] art. 8 (conselho médico-legal academic seats: 8 + 5; three-year renewable term),
  art. 13 (35 % supplement capped by the gestor público limit), art. 14 (eligibility for technical-service
  directors; six years' experience; 25 % supplement), arts. 15, 16 and 17 (coordinators: three-year renewable
  term, resignation with 60 days' notice, 10 % monthly allowance over 12 months).
* DL 190/2012 [corpo] art. 2 (scope: DL 59/99 contracts, and CCP contracts concluded up to 2016-07-01).

Triaged: DL 94/2007 art. 4 (organisational).

## Modelling choices and readings
* "no prazo de k dias" from a trigger `t` is met by an act on or before `t.addDays k` (trigger day not counted);
  "k dias após a publicação" is `pub.addDays k`. Years keep month and day.
* DL 122/2007 art. 4 n.º 3 b): an ascendant is a family member when own monthly income is below 60 % of the IAS
  ("iguais ou superiores" excludes). For a couple, «correspondentes ao respectivo montante, tratando-se de um
  casal» is unclear (same 60 % on joint income, or twice it); the couple threshold is a parameter
  (`coupleThreshold`). The IAS is a parameter.
* DL 289/2009 art. 5 n.º 2 «podendo compreender o período entre as 8 horas e 30 minutos e as 22 horas» is read
  as the outer bounds of the daily schedule (minutes after midnight).
* DL 155/2009 art. 5 n.º 1 b): the three years run from the date of access to the anticipated pension; work
  on the anniversary date is outside the window. N.º 2 covers any work in the air-traffic *sector*, a wider set
  than the operational functions of n.º 1 a) — not a conflict (reporting vs loss).
* DL 266-A/2012 art. 12 n.º 3: «no prazo máximo de seis meses» is read as a cap on the prorogation after the
  term ends. Renewal (n.º 1) is modelled as a new term starting at a new tomada de posse.
* DL 166/2012 art. 13 n.º 3: the supplement is 35 % of the base pay of origin; total capped at the gestor
  público limit (parameter). Arts. 15–17 allowance: 10 % of the 1.º escalão of chefe de serviço de medicina
  legal in exclusive dedication (parameter), paid in 12 monthly instalments.
* Judgment calls ("casos devidamente fundamentados", "experiência e perfil adequados", "razões de
  funcionalidade", "adequado atendimento") are Bool inputs.

## Notes (not findings)
* DL 94/2007 art. 16 n.º 2 sends the declaration to the «presidente do conselho directivo», but art. 4 of the
  same decree gives the Cinemateca a director (with two subdirectors) and a fiscal único, no conselho directivo.
  The addressee is evidently the director; the deadline and the form of the option are unaffected. Note only.
* DL 166/2012 art. 15 n.º 1 repeats «de Química e de Química e Toxicologia Forenses»: drafting slip.
* DL 266-A/2012: the Plenário's proposals (31 August, art. 5 n.º 4) reach the Comissão 15 days before its own
  deadline to the minister (15 September, art. 6 n.º 5), which is to be "com base" in them
  (`plenario_before_comissao`).
* DL 106-A/2010: the portaria deadline (2010-12-30) falls 60 days before the old forms expire (2011-02-28)
  (`portaria_before_old_forms_expire`).

## Findings
None.

## Left out
* DL 266-A/2012 art. 5 n.º 1–2 and art. 6 n.º 2, 4, 6: composition lists and working groups without a decidable
  condition (the Plenário's size depends on the number of professional federations/leagues of alínea j)).
* DL 166/2012 art. 8 n.º 2, 3, 6, 7; art. 14 n.º 4, 5, 8, 9: procedure and status.
* DL 106-A/2010 art. 7 a)–b): orientations for the portaria's content.
-/

namespace Law.Acts.Varios.P2036

open Law

/-! ## Helpers -/

/-- An act on `act` meets a period of `k` days running from `start` (start day not counted). -/
def withinDays (start act : Date) (k : Nat) : Bool := decide (act ≤ start.addDays k)

/-- Add `k` years keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Add `k` months keeping the day of month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

/-! ## DL 159/2007 — TNSJ, E. P. E. -/

/-- Source: DL 159/2007 [anexo] art. 17 (vigor 2013-03-12). The forecast-management instruments of TNSJ. -/
inductive Instrument
  | multiannualPlans | annualInvestmentBudget | annualOperatingBudget | annualTreasuryBudget
  | forecastBalance
  deriving DecidableEq, Repr

/-- Source: DL 159/2007 [anexo] art. 17 (vigor 2013-03-12). Compliance: all five instruments present, the
plans a) have a three-year horizon, and the operating budget c) is split into income and cost budgets. -/
def planningCompliant (has : Instrument → Bool) (planHorizonYears : Nat)
    (operatingSplitIncomeCosts : Bool) : Bool :=
  has .multiannualPlans && has .annualInvestmentBudget && has .annualOperatingBudget &&
  has .annualTreasuryBudget && has .forecastBalance &&
  planHorizonYears == 3 && operatingSplitIncomeCosts

/-! ## DL 94/2007 — Cinemateca, I. P. -/

/-- Source: DL 94/2007 [corpo] art. 16 n.º 1 (vigor 2013-03-12). The 90-day option period starts on the
notification by the service or, when no selection methods apply, on the publication of the lists and maps
(Lei 53/2006 art. 14 n.º 3). -/
def optionStart (noSelectionMethods : Bool) (notification listsPublished : Date) : Date :=
  if noSelectionMethods then listsPublished else notification

/-- Source: DL 94/2007 [corpo] art. 16 n.º 1 n.º 2 (vigor 2013-03-12). A valid option for the individual
labour contract: a public servant of the staff, written individual declaration (irrevocable once made),
delivered within 90 days of the start. -/
def optionValid (publicServant written individual : Bool) (noSelectionMethods : Bool)
    (notification listsPublished declared : Date) : Bool :=
  publicServant && written && individual &&
  withinDays (optionStart noSelectionMethods notification listsPublished) declared 90

/-- Source: DL 94/2007 [corpo] art. 16 n.º 3 (vigor 2013-03-12). Concluding the contract entails leaving the
post of origin and the public-service link; this takes effect on publication in the DR 2.ª série. -/
def publicLinkEnded (contractConcluded : Bool) (published : Option Date) (d : Date) : Bool :=
  contractConcluded && match published with
    | some p => decide (p ≤ d)
    | none => false

/-- Source: DL 94/2007 [corpo] art. 17 (vigor 2013-03-12). Internal regulations are sent to the finance and
culture ministers for approval within 90 days of the decree's entry into force (`vigor`, a parameter). -/
def regulationsSentInTime (vigor sent : Date) : Bool := withinDays vigor sent 90

/-! ## DL 122/2007 — ADSE beneficiaries -/

/-- Source: DL 122/2007 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Situation of a would-be holder. -/
inductive HolderKind
  | worker (bondMonths : Nat)   -- a) bond to a direct/indirect State administration service
  | retired                     -- b) retired from those services
  | specialMobility             -- c) staff in special mobility
  | other
  deriving DecidableEq, Repr

/-- Source: DL 122/2007 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Holders: workers bound for more than six
months (any kind of bond), retired staff of those services, staff in special mobility. -/
def isHolder : HolderKind → Bool
  | .worker m => 6 < m
  | .retired | .specialMobility => true
  | .other => false

/-- Source: DL 122/2007 [corpo] art. 4 n.º 3 b) (vigor 1900-01-01). A dependent ascendant (who does not
contribute to the common economy) counts if own monthly income is below 60 % of the IAS; for a couple the
threshold is `coupleThreshold` (see header). Money in cents. -/
def ascendantQualifies (dependent couple : Bool) (income ias coupleThreshold : Cents) : Bool :=
  dependent && if couple then decide (income < coupleThreshold)
               else decide (income * 100000 < ias * 60000)

/-- Source: DL 122/2007 [corpo] art. 4 n.º 2 n.º 3 n.º 4 n.º 5 (vigor 1900-01-01). Family beneficiary:
member of the household (spouse/partner and descendants under a), or qualifying ascendant under b)) of a
holder, or of a deceased holder while the registration conditions remain; benefits need registration. -/
def familyBenefitGranted (holderAliveIsHolder holderDeceasedWasHolder : Bool)
    (spouseOrDescendant ascendantOk conditionsStillMet registered : Bool) : Bool :=
  (holderAliveIsHolder || (holderDeceasedWasHolder && conditionsStillMet)) &&
  (spouseOrDescendant || ascendantOk) && registered

theorem six_months_exactly_not_holder : isHolder (.worker 6) = false ∧ isHolder (.worker 7) = true := by
  decide

theorem ascendant_at_60pct_excluded (k : Int) (t : Cents) :
    ascendantQualifies true false (60 * k) (100 * k) t = false := by
  simp [ascendantQualifies]; omega

/-! ## DL 289/2009 — julgados de paz -/

/-- Source: DL 289/2009 [corpo] art. 5 n.º 1 n.º 2 (vigor 1900-01-01). A day's schedule (minutes after
midnight) is admissible within 8:30–22:00; working days must be open, weekends and holidays may be. -/
def dayScheduleOk (workingDay openDay : Bool) (opens closes : Nat) : Bool :=
  if openDay then 8 * 60 + 30 ≤ opens && opens < closes && closes ≤ 22 * 60
  else !workingDay

theorem closed_working_day_not_ok (o c : Nat) : dayScheduleOk true false o c = false := by
  simp [dayScheduleOk]

/-! ## DL 222/2009 -/

/-- Source: DL 222/2009 [corpo] art. 12 (vigor 1900-01-01). Published 2009-09-11 (DR n.º 177/2009); in
force 90 days after publication. -/
def dl222_2009_inForce : Date := (⟨2009, 9, 11⟩ : Date).addDays 90

theorem dl222_in_force_date : dl222_2009_inForce = ⟨2009, 12, 10⟩ := by decide +kernel

/-! ## DL 155/2009 — air-traffic controllers -/

/-- Source: DL 155/2009 [corpo] art. 3 n.º 1 (vigor 2025-01-01). Access age of the anticipated old-age
pension of air-traffic controllers who are social-security beneficiaries. -/
def atcAccessAge : Nat := 60

/-- Source: DL 155/2009 [corpo] art. 3 n.º 2 (vigor 2025-01-01). Entitlement: guarantee period met, and on
the date of turning 60 at least 22 civil years of earnings records in operational functions. -/
def atcEarlyPensionEntitled (age : Nat) (guaranteeMet : Bool) (operationalYearsAt60 : Nat) : Bool :=
  atcAccessAge ≤ age && guaranteeMet && 22 ≤ operationalYearsAt60

/-- Source: DL 155/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Loss of the anticipated pension: earnings from
operational ATC work (any time), or from work of any kind in the same company or group within three years of
access to the pension (`access`, work date `work`). -/
def atcPensionLost (operationalAtcWork sameCompanyOrGroup : Bool) (access work : Date) : Bool :=
  operationalAtcWork || (sameCompanyOrGroup && decide (work < addYears access 3))

/-- Source: DL 155/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Pensioners working in the air-traffic sector
must report the start and the employer to ISS within 30 days; `none` = no duty. -/
def atcReportOk (workInSector : Bool) (start : Date) (report : Option Date) : Option Bool :=
  if workInSector then some (match report with
    | some r => withinDays start r 30
    | none => false)
  else none

/-- Source: DL 155/2009 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Pensions during the anticipation period are
paid 60 % by employers and 40 % by the State (exact, units 10⁻⁵ cent). -/
def atcChargeSplit (charges : Cents) : Int × Int := (scaled charges 60000, scaled charges 40000)

theorem atc_split_exhaustive (c : Cents) :
    (atcChargeSplit c).1 + (atcChargeSplit c).2 = c * 100000 := by
  simp only [atcChargeSplit, scaled]; omega

theorem atc_same_company_free_after_three_years (a : Date) :
    atcPensionLost false true a (addYears a 3) = false := by
  unfold atcPensionLost; simp; exact Nat.lt_irrefl _

/-! ## DL 67-A/2010 — toll discounts -/

/-- Source: DL 67-A/2010 [decreto] art. 5 (vigor 2021-01-01). Annex classification of a toll segment. -/
inductive SegmentAnnex | annexI | annexII | none deriving DecidableEq, Repr

/-- Source: DL 67-A/2010 [decreto] art. 5 n.º 1 n.º 2 (vigor 2021-01-01). Toll paid per transaction (exact,
units 10⁻⁵ cent): annex I 50 % discount (75 % for electric/non-polluting vehicles); annex II exempt. -/
def tollDue (a : SegmentAnnex) (electric : Bool) (toll : Cents) : Int :=
  match a with
  | .annexI => scaled toll (if electric then 25000 else 50000)
  | .annexII => 0
  | .none => scaled toll 100000

theorem toll_ordering (t : Cents) (ht : 0 ≤ t) :
    tollDue .annexII true t ≤ tollDue .annexI true t ∧
    tollDue .annexI true t ≤ tollDue .annexI false t ∧
    tollDue .annexI false t ≤ tollDue .none false t := by
  simp only [Cents] at ht
  simp only [tollDue, scaled, if_true, Bool.false_eq_true, if_false]; omega

/-! ## DL 106-A/2010 — electronic prescription -/

/-- Source: DL 106-A/2010 [corpo] art. 7 (vigor 1900-01-01). The portaria on electronic prescription is due
within 90 days of publication (2010-10-01, DR n.º 192/2010). -/
def portariaDeadline : Date := (⟨2010, 10, 1⟩ : Date).addDays 90

/-- Source: DL 106-A/2010 [corpo] art. 9 (vigor 1900-01-01). Prescription forms approved before the decree may
be used up to 28 February 2011. -/
def oldFormUsable (approvedBeforeDecree : Bool) (d : Date) : Bool :=
  approvedBeforeDecree && decide (d ≤ ⟨2011, 2, 28⟩)

theorem portaria_before_old_forms_expire :
    portariaDeadline = ⟨2010, 12, 30⟩ ∧ portariaDeadline.addDays 60 = ⟨2011, 2, 28⟩ := by decide +kernel

/-! ## DL 266-A/2012 — Conselho Nacional do Desporto -/

/-- Source: DL 266-A/2012 [corpo] art. 5 n.º 3 art. 6 n.º 3 (vigor 2013-11-06). Extraordinary meetings may
be requested by at least two thirds of the members. -/
def extraordinaryRequestValid (requesters members : Nat) : Bool := 2 * members ≤ 3 * requesters

/-- Source: DL 266-A/2012 [corpo] art. 5 n.º 3 art. 6 n.º 3 (vigor 2013-11-06). Ordinary meetings a year:
two for the Plenário, five for the Comissão Permanente. -/
inductive Body | plenario | comissao deriving DecidableEq, Repr

/-- Source: DL 266-A/2012 [corpo] art. 5 n.º 3 art. 6 n.º 3 (vigor 2013-11-06). Required ordinary meetings. -/
def ordinaryMeetings : Body → Nat
  | .plenario => 2
  | .comissao => 5

/-- Source: DL 266-A/2012 [corpo] art. 5 n.º 4 (vigor 2013-11-06). Plenário → Comissão proposals by 31 August.
Source: DL 266-A/2012 [corpo] art. 6 n.º 5 (vigor 2013-11-06). Comissão → minister by 15 September. -/
def proposalDeadline (b : Body) (year : Nat) : Date :=
  match b with
  | .plenario => ⟨year, 8, 31⟩
  | .comissao => ⟨year, 9, 15⟩

/-- Source: DL 266-A/2012 [corpo] art. 6 n.º 1 (vigor 2013-11-06). Fixed seats of the Comissão Permanente
(alíneas a) to k)). -/
def comissaoSeats : Nat := 11

theorem plenario_before_comissao :
    (proposalDeadline .plenario 2025).addDays 15 = proposalDeadline .comissao 2025 ∧
    (proposalDeadline .plenario 2028).addDays 15 = proposalDeadline .comissao 2028 := by decide +kernel

theorem two_thirds_of_comissao : extraordinaryRequestValid 8 comissaoSeats = true ∧
    extraordinaryRequestValid 7 comissaoSeats = false := by decide +kernel

/-- Source: DL 266-A/2012 [corpo] art. 8 (vigor 1900-01-01). Regimentos approved within 90 days of the members
taking office. -/
def regimentoInTime (posse approved : Date) : Bool := withinDays posse approved 90

/-- Source: DL 266-A/2012 [corpo] art. 12 n.º 1 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). End of a member's
mandate: two years after taking office (renewal = new posse), prorogued for a body representative until the
substitute's designation is communicated, at most six months; earlier on loss of the qualifying status
(representatives) or when the sports minister ceases functions. -/
def mandateEnd (posse : Date) (representative : Bool) (substituteCommunicated lostQuality ministerCeased :
    Option Date) : Date :=
  let term := addYears posse 2
  let base :=
    if representative then
      let cap := addMonths term 6
      match substituteCommunicated with
      | some s => if term ≤ s then minDate s cap else term
      | none => cap
    else term
  let withQuality := match lostQuality with
    | some q => if representative then minDate q base else base
    | none => base
  match ministerCeased with
  | some m => minDate m withQuality
  | none => withQuality

/-- Source: DL 266-A/2012 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Work in the Conselho is unpaid. -/
def councilPay : Cents := 0

theorem le_addMonths_six (t : Date) : t ≤ addMonths t 6 := by
  show Date.key _ ≤ Date.key _
  simp only [addMonths, Date.key]
  have h1 := Nat.div_add_mod (t.m - 1 + 6) 12
  have h2 := Nat.mod_lt (t.m - 1 + 6) (by decide : 12 > 0)
  rcases Nat.lt_or_ge (t.m - 1 + 6) 12 with h | h
  · rw [Nat.div_eq_of_lt h, Nat.mod_eq_of_lt h]; omega
  · have : (t.m - 1 + 6) / 12 ≥ 1 := Nat.div_pos h (by decide)
    have : (t.m - 1 + 6) / 12 * 10000 ≥ 10000 := by omega
    rw [Nat.add_mul]; omega

theorem minDate_le_right (a b : Date) : minDate a b ≤ b := by
  unfold minDate; split
  · assumption
  · exact Nat.le_refl _

theorem prorogation_capped (p : Date) (s : Option Date) :
    mandateEnd p true s none none ≤ addMonths (addYears p 2) 6 := by
  unfold mandateEnd
  cases s with
  | none => exact Nat.le_refl _
  | some s =>
    simp only [if_true]
    split
    · exact minDate_le_right _ _
    · exact le_addMonths_six _

/-! ## DL 166/2012 — INMLCF -/

/-- Source: DL 166/2012 [corpo] art. 8 n.º 1 c) d) (vigor 1900-01-01). Academic seats on the conselho
médico-legal: two per area in c) (four areas) and one per area in d) (five areas). -/
def academicSeats : Nat := 2 * 4 + 1 * 5

/-- Source: DL 166/2012 [corpo] art. 8 n.º 4 n.º 5 (vigor 1900-01-01). Members under c) and d) (and their
substitutes) are designated for three years, renewable. -/
def councilTermEnd (designated : Date) : Date := addYears designated 3

/-- Source: DL 166/2012 [corpo] art. 13 n.º 3 (vigor 1900-01-01). A board member opting for the pay of origin
gets a 35 % supplement on base pay, the total capped by the gestor público limit (cents). -/
def boardPayWithOption (basePay limit : Cents) : Cents :=
  min (basePay + basePay * 35 / 100) limit

/-- Source: DL 166/2012 [corpo] art. 14 n.º 2 (vigor 2012-08-01). Categories qualifying for technical-service
director (alíneas a) to e)). -/
inductive DirCategory
  | professorOrResearcher (years : Nat)   -- a)
  | chefeOrAssistenteSenior               -- b) (chefe de serviço / assistente graduado sénior)
  | assistenteGraduado                    -- b) only in duly justified cases
  | assessor                              -- c)
  | especialistaPrincipal                 -- d)
  | especialista1aClasse (years : Nat)    -- e) only in duly justified cases
  | other
  deriving DecidableEq, Repr

/-- Source: DL 166/2012 [corpo] art. 14 n.º 2 (vigor 2012-08-01). Eligibility (with an adequate academic
degree): a) ≥ 6 years; b) graduated assistants and e) (≥ 6 years in the career) only when duly justified. -/
def technicalDirectorEligible (degree justified : Bool) : DirCategory → Bool
  | .professorOrResearcher y => degree && 6 ≤ y
  | .chefeOrAssistenteSenior => degree
  | .assistenteGraduado => degree && justified
  | .assessor | .especialistaPrincipal => degree
  | .especialista1aClasse y => degree && justified && 6 ≤ y
  | .other => false

/-- Source: DL 166/2012 [corpo] art. 14 n.º 3 (vigor 2012-08-01). The Clinical and Forensic Pathology director
must hold a category of n.º 2 b). -/
def clinicalDirectorEligible (degree justified : Bool) : DirCategory → Bool
  | .chefeOrAssistenteSenior => degree
  | .assistenteGraduado => degree && justified
  | _ => false

/-- Source: DL 166/2012 [corpo] art. 14 n.º 6 (vigor 2012-08-01). Forensic Technologies director: higher
qualification, adequate training/profile, at least six years' professional experience. -/
def techForensicsDirectorEligible (higherQual adequate : Bool) (years : Nat) : Bool :=
  higherQual && adequate && 6 ≤ years

/-- Source: DL 166/2012 [corpo] art. 14 n.º 7 (vigor 2012-08-01). Technical-service directors opting for the
pay of origin get a monthly 25 % supplement on base salary (no cap stated). -/
def techDirectorPayWithOption (basePay : Cents) : Cents := basePay + basePay * 25 / 100

theorem clinical_implies_technical (deg j : Bool) (c : DirCategory) :
    clinicalDirectorEligible deg j c = true → technicalDirectorEligible deg j c = true := by
  cases c <;> simp [clinicalDirectorEligible, technicalDirectorEligible]

/-- Source: DL 166/2012 [corpo] art. 15 n.º 2 art. 16 n.º 2 art. 17 n.º 1 (vigor 1900-01-01). Coordinators are
designated for three years, renewable for equal periods. -/
def coordinatorTermEnd (designated : Date) : Date := addYears designated 3

/-- Source: DL 166/2012 [corpo] art. 15 n.º 4 art. 16 n.º 4 art. 17 n.º 3 (vigor 1900-01-01). Ways a
coordination ends. -/
inductive CoordEnd
  | termExpired (renewed : Bool)
  | resignation (requested intendedEnd : Date)
  | ministerialDispatch (reasoned : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 166/2012 [corpo] art. 15 n.º 4 art. 16 n.º 4 art. 17 n.º 3 (vigor 1900-01-01). Whether a cause
of cessation operates: expiry without renewal; resignation requested at least 60 days ahead (the coordinator
stays until replaced); reasoned ministerial dispatch at any time. -/
def coordinationCeases : CoordEnd → Bool
  | .termExpired r => !r
  | .resignation req e => decide (req.addDays 60 ≤ e)
  | .ministerialDispatch r => r

/-- Source: DL 166/2012 [corpo] art. 15 n.º 5 art. 16 n.º 5 art. 17 n.º 4 (vigor 1900-01-01). Monthly
allowance, 12 months a year: 10 % of the 1.º escalão of chefe de serviço de medicina legal in exclusive
dedication (`ref`, cents; exact, units 10⁻⁵ cent). -/
def coordinatorAllowanceMonthly (ref : Cents) : Int := scaled ref 10000

/-- Source: DL 166/2012 [corpo] art. 15 n.º 5 art. 16 n.º 5 art. 17 n.º 4 (vigor 1900-01-01). Annual allowance
(12 instalments) equals 1.2 times the monthly reference pay. -/
def coordinatorAllowanceAnnual (ref : Cents) : Int := 12 * coordinatorAllowanceMonthly ref

theorem annual_allowance (ref : Cents) : coordinatorAllowanceAnnual ref = ref * 120000 := by
  simp only [coordinatorAllowanceAnnual, coordinatorAllowanceMonthly, scaled]; omega

/-- Source: DL 166/2012 [corpo] art. 15 n.º 1 n.º 3 (vigor 2012-08-01). A coordinator of a functional extension
(genetics, chemistry/toxicology, forensic technologies) may be designated when functional reasons require an
extension outside the delegation, from forensic specialists or graduates with adequate experience. -/
def extensionCoordinatorAllowed (functionalNeed outsideDelegation : Bool)
    (specialistOrGraduate adequate : Bool) : Bool :=
  functionalNeed && outsideDelegation && specialistOrGraduate && adequate

/-- Source: DL 166/2012 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Unit coordinators: physicians specialised in
legal medicine with adequate experience. Source: DL 166/2012 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Office
coordinators: specialist physicians (legal medicine preferred). -/
def physicianCoordinatorEligible (officeCoordinator specialist legalMedicine adequate : Bool) : Bool :=
  specialist && adequate && (officeCoordinator || legalMedicine)

/-! ## DL 190/2012 -/

/-- Source: DL 190/2012 [corpo] art. 2 (vigor 2013-01-01). Legal basis of a public-works (sub)contract. -/
inductive WorksBasis | dl59_99 | ccp | other deriving DecidableEq, Repr

/-- Source: DL 190/2012 [corpo] art. 2 (vigor 2013-01-01). Scope: (sub)contracts for public works under
DL 59/99, and those under the CCP concluded up to 1 July 2016. -/
def inScope (b : WorksBasis) (concluded : Date) : Bool :=
  match b with
  | .dl59_99 => true
  | .ccp => decide (concluded ≤ ⟨2016, 7, 1⟩)
  | .other => false

theorem ccp_cutoff : inScope .ccp ⟨2016, 7, 1⟩ = true ∧ inScope .ccp ⟨2016, 7, 2⟩ = false := by decide +kernel

end Law.Acts.Varios.P2036
