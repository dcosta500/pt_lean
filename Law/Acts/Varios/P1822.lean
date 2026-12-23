import Law.Common
import Law.Prazos.Counting

/-!
# Varios 1822: gas distribution coimas (DL 125/97), multimunicipal water and waste systems (DL 92/2013), biomass
# power plants (DL 64/2017), Madeira Economic and Social Council (DLR 2/2016/M), sale of social housing (DL 141/88)

## Articles formalized
* DL 125/1997 art. 14 (three coima frames in escudos, 750 000$00 cap for natural persons, negligence punishable,
  combined with the RGCO art. 17 n.º 4 halving), art. 16 (60 % State / 40 % instructing entity),
  art. 21 (entry into force 30 days after publication; one year / six months for arts. 9-10 per installation).
* DL 92/2013 art. 4 (45-day municipal opinion), art. 5 (complementary / ancillary activities: authorisation,
  cumulative requirements, tendential self-sufficiency with 1 % / 5 % caps and 70 % recovery, opinions of the
  Competition Authority and regulator), art. 9 (50-year maximum, end on 31 December of the last year, aggregated
  systems counted afresh), art. 10 (end-of-concession transfer, compensation for unplanned investments, option
  window, reversion to the State and 30-day payment, aggregation).
* DL 64/2017 art. 2 b), a) iii) (5 % fossil fuel cap; rotations under six years), art. 3-A (3-day request, 30-day
  opinion), art. 5 n.º 1 and 3 (capacity title first; licence 5 days after an accredited inspection report, then
  operation may start), art. 6 (MIBEL price plus market and fire premiums, 15 years, subsidy neutralisation,
  suspension), art. 6-B (carbon capture by 2026-01-01 unless infeasibility proven at the request), art. 7 n.º 2
  (annual report by 31 March).
* DLR 2/2016/M art. 4 (47 named seats plus the national CES members; 12-year limit applied at the end of the
  running mandate; 4-year bar), art. 5 (15 / 90 days), art. 6 (loss of mandate; 30-day substitution), art. 9
  (quorum: majority of members), art. 11 (2/3 of members in office for new permanent committees; casting vote),
  art. 18 (10 working days a year; 3 days' notice), art. 19 (regulation within 120 days).
* DL 141/1988 art. 2 n.º 1-2 (who may buy), art. 4 (price: 50 % Gulbenkian reduction excludes the deduction;
  rounding up to the thousand escudos; price fixed for one year), art. 7 n.º 3 (two years to settle with
  the municipality).

## Modelling choices and readings
* Escudo amounts stay in escudos (`Nat`) as printed. Money per MWh in DL 64/2017 art. 6 is `Cents`.
* DL 125/1997 art. 14 does not distinguish dolo from negligence in the maximum, so the RGCO art. 17 n.º 4 rule
  (negligence up to half the maximum, read from the DB, defined locally) is applied after the n.º 3 cap.
* Day periods: administrative-procedure deadlines of DGEG and ICNF (DL 64/2017 arts. 3-A, 5) use `cpaEnd` (CPA
  art. 87, business days); the other day periods are continuous day numbers (`Date.toDays`), as none says
  "úteis". Months and years use `addMonths` (CC 279 c)).
* DL 92/2013 art. 4: the text does not say what happens if a municipality does not answer within 45 days; the
  flag `silenceSuffices` selects whether creation may proceed after the term without an opinion.
* DL 92/2013 art. 5 n.º 6: "não podendo a atividade acessória exceder 1 %" is measured on the activity's revenue.
* DL 92/2013 art. 10 n.º 4 "No prazo de 18 meses antes do termo": reading A = at least 18 months before the term;
  reading B = at any time within the last 18 months.
* DLR 2/2016/M art. 4 n.º 3-4: years of consecutive service are whole years; the legislature length is a
  parameter (it is not in the text).
* DL 141/1988 art. 2 n.º 1 "aos seus parentes ou afins ou a outras pessoas que com ele coabitem há mais de um ano":
  reading N = the cohabitation clause qualifies only "outras pessoas"; reading W = it qualifies relatives too.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* DL 125/1997 art. 14 n.º 3: the 750 000$00 cap is below the maximum of every frame, so it always binds for natural
  persons, and is above every minimum, so no frame becomes empty, even halved for negligence
  (`natural_cap_binds`, `frames_nonempty`).
* DL 92/2013 art. 9 n.º 2 (expressly reserved by n.º 1 "Sem prejuízo") lets a concession run past 50 years, by
  less than one more year (`term_may_exceed_50y`, `term_overrun_lt_one_year`).
* DL 92/2013 art. 5 n.º 6-7: the 1 % / 5 % size caps bind only an ancillary activity that uses the tendential
  self-sufficiency route; a fully self-sufficient ancillary activity has no size cap (`selfSufficient_uncapped`).
* DL 92/2013 art. 10 n.º 4: under reading B a late notification leaves an option window running past the term,
  while n.º 6 makes the assets revert at the term (`readingB_window_past_term`); under reading A the window always
  closes before the term (`readingA_window_before_term`). Reading A is the natural one; no rule is lost.
* DL 64/2017 art. 6 n.º 5 allows "uma redução ou mesmo à eliminação" of the premiums; n.º 6 suspends them during the
  same situation, so the outcome is always full suspension (`subsidy_means_zero_premium`). n.º 6 fixes the
  method; the 15-year clock is not stopped ("pelo período remanescente ... caso ainda esteja a decorrer").
* DLR 2/2016/M art. 4 n.º 4 lets consecutive service exceed 12 years by up to one legislature less a year
  (`service_may_exceed_12`). Art. 4 n.º 1 a) "Um presidente e vice-presidente" is counted as two seats.
* DL 141/1988 art. 2: readings N and W differ exactly for a non-cohabiting relative (`relative_readings_differ`).
* DL 125/1997 art. 16 c) is revoked; 60 % + 40 % = 100 % (`split_total`).

## Left out
DL 125/1997 art. 14 n.º 4 (accessory sanctions by reference) and art. 15 (competence, triaged); DL 92/2013 art. 5
n.º 1-2, 9-12 (object, permissive capital rules, ministerial powers), art. 10 n.º 2 conditions of the assets;
DL 64/2017 art. 5 n.º 2 and 5 (by reference / portaria), art. 6 n.º 3-4, 7, art. 7 n.º 1 and 3; DLR 2/2016/M art. 4
n.º 2, 6-8, art. 5 n.º 2-3, art. 11 n.º 3-5 b)-d); DL 141/1988 art. 2 n.º 3-5, art. 4 n.º 3, art. 7 n.º 1-2, 4.
-/

namespace Law.Acts.Varios.P1822

open Law Law.Prazos

/-! ## DL 125/1997 — gas distribution networks -/

inductive CoimaClass | a | b | c
  deriving DecidableEq, Repr

/-- Source: DL 125/1997 [corpo] art. 14 n.º 1 a), b) e c) (vigor 1900-01-01). Frame minima and maxima in escudos. -/
def frameMin : CoimaClass → Nat
  | .a => 50000 | .b => 100000 | .c => 250000
def frameMax : CoimaClass → Nat
  | .a => 2000000 | .b => 3500000 | .c => 6000000

/-- Source: DL 125/1997 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Maximum for a natural person: 750 000$00. -/
def naturalCap : Nat := 750000

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). Where the law does not distinguish dolo from
negligence in the maximum, negligence is punished up to half of it. -/
def negligenceMax (m : Nat) : Nat := m / 2

/-- Source: DL 125/1997 [corpo] art. 14 n.º 1, 2 e 3 (vigor 1900-01-01). Applicable maximum: the frame maximum,
capped at 750 000$00 for natural persons; negligence is punishable (n.º 2), up to half (RGCO 17 n.º 4). -/
def coimaMax (k : CoimaClass) (natural negligent : Bool) : Nat :=
  let m := if natural then min (frameMax k) naturalCap else frameMax k
  if negligent then negligenceMax m else m

/-- Source: DL 125/1997 [corpo] art. 14 n.º 1, 2 e 3 (vigor 1900-01-01). A concrete coima is within the frame. -/
def coimaAdmissible (k : CoimaClass) (natural negligent : Bool) (x : Nat) : Bool :=
  decide (frameMin k ≤ x) && decide (x ≤ coimaMax k natural negligent)

theorem natural_cap_binds (k : CoimaClass) : naturalCap < frameMax k := by cases k <;> decide

theorem frames_nonempty (k : CoimaClass) (natural negligent : Bool) :
    frameMin k ≤ coimaMax k natural negligent := by
  cases k <;> cases natural <;> cases negligent <;> decide

/-- Source: DL 125/1997 [corpo] art. 16 a) e b) (vigor 2008-01-14). Split of the proceeds (in hundredths of the
amount, exact): 60 % State, 40 % instructing entity. -/
def proceedsSplit (x : Nat) : Nat × Nat := (60 * x, 40 * x)

theorem split_total (x : Nat) : (proceedsSplit x).1 + (proceedsSplit x).2 = 100 * x := by
  simp [proceedsSplit]; omega

/-- Source: DL 125/1997 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Entry into force 30 days after publication
(DR of 1997-05-23). -/
def publication125 : Date := ⟨1997, 5, 23⟩
def entryIntoForce125 : Date := Date.addDays publication125 30

theorem entryIntoForce125_eq : entryIntoForce125 = ⟨1997, 6, 22⟩ := by decide +kernel

inductive InstallationStatus
  | executedBeforePublication
  | startedBeforeCompletedAfter
  | newInstallation
  deriving DecidableEq

/-- Source: DL 125/1997 [corpo] art. 21 n.º 2 a) e b) (vigor 1900-01-01). Date from which the technical operation
rules of arts. 9 and 10 apply: one year for installations executed by publication, six months for those started
before and completed after it, counted from `start` (the text does not say from when); immediately otherwise. -/
def techRulesApplyFrom (s : InstallationStatus) (start : Date) : Date :=
  match s with
  | .executedBeforePublication => addMonths start 12
  | .startedBeforeCompletedAfter => addMonths start 6
  | .newInstallation => start

/-! ## DL 92/2013 — multimunicipal systems -/

/-- Source: DL 92/2013 [corpo] art. 4 n.º 2 e 3 (vigor 1900-01-01). Each municipality gives a reasoned opinion
within 45 days of receiving the project (day numbers). -/
def opinionTimely (received issued : Nat) : Bool := decide (issued ≤ received + 45)

/-- Source: DL 92/2013 [corpo] art. 4 n.º 1, 2 e 3 (vigor 1900-01-01). Creation must be preceded by the opinion of
every municipality concerned (`opinions`: received day and, if any, day of the opinion). Whether creation may go
ahead after 45 days without an opinion is the reading flag `silenceSuffices`. -/
def mayCreateSystem (projectSentComplete : Bool) (opinions : List (Nat × Option Nat)) (today : Nat)
    (silenceSuffices : Bool) : Bool :=
  projectSentComplete && opinions.all fun (r, o) =>
    match o with
    | some d => decide (d ≤ today)
    | none => silenceSuffices && decide (r + 45 < today)

inductive ActivityKind | complementary | ancillary
  deriving DecidableEq

structure SideActivity where
  kind : ActivityKind
  ministerAuthorised : Bool          -- n.º 3
  legalTechnicalCapacity : Bool      -- n.º 4 a)
  systemRemainsPrincipal : Bool      -- n.º 4 b)
  separateAccounts : Bool            -- n.º 4 c)
  selfSufficient : Bool              -- n.º 4 d) first part
  proportionalCostSharing : Bool     -- n.º 4 d) complementary activity
  competitionUnaffected : Bool       -- n.º 4 e)
  anticipatesInvestment : Bool       -- n.º 5
  publicInterestPurpose : Bool       -- n.º 6 environmental, social or reputational
  allMunicipalitiesFavourable : Bool -- n.º 6
  revenue : Int                      -- activity size measure
  turnover : Int                     -- turnover of the managing entity in the year
  surplusDeviation : Bool            -- n.º 7
  recovered : Int                    -- n.º 7 revenue over the concession
  investmentAndCosts : Int           -- n.º 7 investment + investment and operating costs
  inContract : Bool                  -- n.º 8
  grantorAuthorised : Bool           -- n.º 8
  competitionAndRegulatorOpinions : Bool -- n.º 8

/-- Source: DL 92/2013 [corpo] art. 5 n.º 6 e 7 (vigor 2021-03-01). Size cap of an ancillary activity (milli-percent
of turnover): 1 %, or 5 % with a surplus cost-recovery deviation and revenues recovering at least 70 % of the
investment and associated costs. -/
def ancillaryCap (surplus : Bool) (recovered investmentAndCosts : Int) : Rate :=
  if surplus && decide (100 * recovered ≥ 70 * investmentAndCosts) then 5000 else 1000

/-- Source: DL 92/2013 [corpo] art. 5 n.º 4 d) e 6 (vigor 2021-03-01). Self-sufficiency (and, for complementary
activities, proportional cost sharing); for an ancillary activity of public interest with the favourable opinion of
all user municipalities, a tendential self-sufficiency suffices if the activity stays within its cap. -/
def selfSufficiencyMet (s : SideActivity) : Bool :=
  match s.kind with
  | .complementary => s.selfSufficient && s.proportionalCostSharing
  | .ancillary =>
    s.selfSufficient ||
      (s.publicInterestPurpose && s.allMunicipalitiesFavourable &&
        decide (s.revenue * 100000 ≤ ancillaryCap s.surplusDeviation s.recovered s.investmentAndCosts * s.turnover))

/-- Source: DL 92/2013 [corpo] art. 5 n.º 3, 4, 5 e 8 (vigor 2021-03-01). A side activity may be carried on when
authorised by the minister, all cumulative requirements hold, a complementary activity does not anticipate
investment, and, if not in the contract, the grantor authorises it after the Competition Authority and regulator
opinions (not needed for public-interest ancillary activities of n.º 6). -/
def sideActivityAllowed (s : SideActivity) : Bool :=
  s.ministerAuthorised && s.legalTechnicalCapacity && s.systemRemainsPrincipal && s.separateAccounts &&
    selfSufficiencyMet s && s.competitionUnaffected &&
    (s.kind == .ancillary || !s.anticipatesInvestment) &&
    (s.inContract || (s.grantorAuthorised &&
      ((s.kind == .ancillary && s.publicInterestPurpose) || s.competitionAndRegulatorOpinions)))

theorem ancillaryCap_bounds (s : Bool) (r t : Int) :
    1000 ≤ ancillaryCap s r t ∧ ancillaryCap s r t ≤ 5000 := by
  unfold ancillaryCap; split <;> decide

theorem selfSufficient_uncapped (s : SideActivity) (hk : s.kind = .ancillary) (h : s.selfSufficient = true) :
    selfSufficiencyMet s = true := by
  simp [selfSufficiencyMet, hk, h]

/-- Source: DL 92/2013 [corpo] art. 9 n.º 1, 2 e 3 (vigor 1900-01-01). The contracted end `term` (including
extensions) may not exceed 50 years from signing (for an aggregated system, signing of its own contract: time
under the extinct concessions does not count); the actual end may be moved to 31 December of the last year. -/
def termLawful (signing term : Date) : Bool := decide (term ≤ addMonths signing 600)
def actualEndAllowed (signing term actualEnd : Date) : Bool :=
  termLawful signing term && (actualEnd == term || actualEnd == ⟨term.y, 12, 31⟩)

theorem term_may_exceed_50y :
    actualEndAllowed ⟨2020, 1, 2⟩ ⟨2070, 1, 2⟩ ⟨2070, 12, 31⟩ = true ∧
      addMonths ⟨2020, 1, 2⟩ 600 < ⟨2070, 12, 31⟩ := by decide

theorem term_overrun_lt_one_year (s t e : Date) (h : actualEndAllowed s t e = true) :
    e < addMonths s 612 := by
  simp only [actualEndAllowed, termLawful, Bool.and_eq_true, decide_eq_true_eq, Bool.or_eq_true,
    beq_iff_eq] at h
  obtain ⟨h1, h2⟩ := h
  have h1' : t.key ≤ (addMonths s 600).key := h1
  show e.key < (addMonths s 612).key
  have hd : ∀ y m, 28 ≤ Date.daysInMonth y m ∧ Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have a := hd (s.y + (s.m - 1 + 600) / 12) ((s.m - 1 + 600) % 12 + 1)
  have b := hd (s.y + (s.m - 1 + 612) / 12) ((s.m - 1 + 612) % 12 + 1)
  have ht : t.y * 10000 ≤ t.key := by simp only [Date.key]; omega
  rcases h2 with rfl | rfl <;>
  · simp only [addMonths, Date.key] at *
    omega

inductive Destination | municipalities | state | newManager
  deriving DecidableEq, Repr

/-- Source: DL 92/2013 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Compensation due to the manager: corrected book
value net of tax amortisation of the expansion / modernisation investments not provided for in the contract,
made at its own cost and approved or imposed by the grantor. Items: (value, notInContract, ownCost, approved). -/
def compensation (items : List (Cents × Bool × Bool × Bool)) : Cents :=
  (items.filter fun (_, n, o, a) => n && o && a).foldl (fun acc i => acc + i.1) 0

/-- Source: DL 92/2013 [corpo] art. 10 n.º 2, 6 e 7 (vigor 1900-01-01). Destination of the assets at the end of the
concession: to the new manager when the concession ends by aggregation; to the municipalities (or their
intermunicipal entity) if the option was exercised in time and the amount paid by the term; else to the State. -/
def destination (aggregation optionExercised paidByTerm : Bool) : Destination :=
  if aggregation then .newManager else if optionExercised && paidByTerm then .municipalities else .state

/-- Source: DL 92/2013 [corpo] art. 10 n.º 6 (vigor 1900-01-01). On reversion to the State, the State pays the
compensation within 30 days of the end of the concession (day numbers). -/
def statePaymentDeadline (endDay : Nat) : Nat := endDay + 30

/-- Source: DL 92/2013 [corpo] art. 10 n.º 4 (vigor 1900-01-01). The option is exercised by registered letter
sent within six months of receiving the grantor's notification. -/
def optionTimely (received sent : Date) : Bool := decide (sent ≤ addMonths received 6)

/-- Source: DL 92/2013 [corpo] art. 10 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Notification "No prazo de 18 meses antes do termo": reading A, at
least 18 months before the term; reading B, within the last 18 months. -/
def notifiedReadingA (notified term : Date) : Bool := decide (notified ≤ mesesAntes term 18)
def notifiedReadingB (notified term : Date) : Bool :=
  decide (term ≤ addMonths notified 18) && decide (notified ≤ term)

/-- Notified on 31 August for a term on 28 February: the last day was 28 August. -/
example : notifiedReadingA ⟨2039, 8, 31⟩ ⟨2041, 2, 28⟩ = false := by decide

theorem readingB_window_past_term :
    notifiedReadingB ⟨2040, 11, 1⟩ ⟨2040, 12, 31⟩ = true ∧ optionTimely ⟨2040, 11, 1⟩ ⟨2041, 3, 1⟩ = true ∧
      (⟨2040, 12, 31⟩ : Date) < ⟨2041, 3, 1⟩ := by decide

theorem readingA_window_before_term (n t : Date) (h : notifiedReadingA n t = true)
    (hv : n.valid = true) (ht : t.valid = true) (hy : 2 ≤ t.y) : addMonths n 6 < t := by
  simp only [notifiedReadingA, decide_eq_true_eq] at h
  have h' : n.key ≤ (mesesAntes t 18).key := h
  show (addMonths n 6).key < t.key
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv ht
  have hd : ∀ y m, 28 ≤ Date.daysInMonth y m ∧ Date.daysInMonth y m ≤ 31 := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have a := hd (n.y + (n.m - 1 + 6) / 12) ((n.m - 1 + 6) % 12 + 1)
  have b := hd n.y n.m
  simp only [addMonths, mesesAntes, Date.key] at h' ⊢
  omega

/-! ## DL 64/2017 — biomass power plants -/

/-- Source: DL 64/2017 [corpo] art. 2 b) (vigor 2026-12-13). A biomass plant produces electricity and heat in
cogeneration or trigeneration from biomass, with at most 5 % fossil fuel (annual, auxiliary and start-up). -/
def isBiomassPlant (cogenOrTrigen biomassFuel : Bool) (fossil total : Int) : Bool :=
  cogenOrTrigen && biomassFuel && decide (100 * fossil ≤ 5 * total)

/-- Source: DL 64/2017 [corpo] art. 2 a) iii) (vigor 2026-12-13). Energy crops: fast-growing forest crops with
rotations under six years, industrially dedicated to electricity or heat. -/
def isEnergyCrop (rotationYears : Nat) (forFastGrowing dedicatedToEnergy : Bool) : Bool :=
  forFastGrowing && dedicatedToEnergy && decide (rotationYears < 6)

/-- Source: DL 64/2017 [corpo] art. 3-A n.º 1 e 2 (vigor 2023-11-18). DGEG asks ICNF for the binding opinion
within 3 days of the request of art. 2-A; ICNF issues it within 30 days (CPA counting). -/
def icnfRequestDeadline (C : Cal) (requestReceived : Nat) : Nat := cpaEnd C false requestReceived 3
def icnfOpinionDeadline (C : Cal) (asked : Nat) : Nat := cpaEnd C false asked 30

/-- Source: DL 64/2017 [corpo] art. 5 n.º 1 (vigor 2023-11-18). The production licence request requires a prior
title of grid injection capacity reserve. -/
def productionRequestAdmissible (hasCapacityTitle : Bool) : Bool := hasCapacityTitle

/-- Source: DL 64/2017 [corpo] art. 5 n.º 3 (vigor 2023-11-18). After an accredited inspection report attesting
conformity, DGEG issues the licence within five days; once that period ends, operation may start anyway. -/
def mayStartOperation (C : Cal) (licenceIssued accreditedReportOk : Bool) (reportDay today : Nat) : Bool :=
  licenceIssued || (accreditedReportOk && decide (cpaEnd C false reportDay 5 < today))

/-- Source: DL 64/2017 [corpo] art. 6 n.º 1, 2, 5 e 6 (vigor 2022-10-25). Remuneration per MWh injected: MIBEL
price plus the market premium (from the start of production) and the fire-management premium (from the year after
the start, only if the forest biomass comes from vulnerable territories), both for 15 years from the start; the
premiums are suspended during subsidy neutralisation or breach of art. 7 n.º 2-3. Premium values are set by
portaria (parameters). -/
def remunerationPerMWh (mibel marketPremium firePremium : Cents) (start today : Date)
    (fromVulnerable subsidyNeutralising art7Breach : Bool) : Cents :=
  let active := decide (today < addMonths start 180) && !subsidyNeutralising && !art7Breach
  mibel + (if active then marketPremium else 0) +
    (if active && fromVulnerable && decide (start.y < today.y) then firePremium else 0)

theorem after_15y_market_price (p m f : Cents) (s t : Date) (v n b : Bool) (h : addMonths s 180 ≤ t) :
    remunerationPerMWh p m f s t v n b = p := by
  have : ¬ (t < addMonths s 180) := fun h' => by
    have h1 : (addMonths s 180).key ≤ t.key := h
    have h2 : t.key < (addMonths s 180).key := h'
    omega
  simp [remunerationPerMWh, this]

theorem subsidy_means_zero_premium (p m f : Cents) (s t : Date) (v b : Bool) :
    remunerationPerMWh p m f s t v true b = p := by
  simp [remunerationPerMWh]

/-- Source: DL 64/2017 [corpo] art. 6-B n.º 1, 2 e 3 (vigor 2022-10-25). Carbon capture and use is mandatory and
must operate by 1 January 2026, unless market, technical or economic infeasibility was proven with the
installation request. -/
def ccuDeadline : Date := ⟨2026, 1, 1⟩
def ccuCompliant (infeasibilityProvenAtRequest : Bool) (operatingSince : Option Date) (today : Date) : Bool :=
  infeasibilityProvenAtRequest ||
    match operatingSince with
    | some d => decide (d ≤ ccuDeadline) || decide (today < ccuDeadline)
    | none => decide (today < ccuDeadline)

/-- Source: DL 64/2017 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The annual supply report for year `y` is due by
31 March of year `y + 1`. -/
def supplyReportTimely (y : Nat) (filed : Date) : Bool := decide (filed ≤ ⟨y + 1, 3, 31⟩)

/-! ## DLR 2/2016/M — Madeira Economic and Social Council -/

/-- Source: DLR 2/2016/M [corpo] art. 4 n.º 1 (vigor 2025-08-02). Number of members: a) 2, b)-e) 4, f) 9, g) 1,
h) 3, i)-y) 17, aa) 2, bb)-jj) 9, plus z) the Madeira members of the national CES (`nCES`). -/
def councilSize (nCES : Nat) : Nat := 2 + 4 + 9 + 1 + 3 + 17 + nCES + 2 + 9

/-- Source: DLR 2/2016/M [corpo] art. 9 n.º 3 (vigor 2025-08-02). The plenary works with a majority of members. -/
def plenaryQuorum (nCES present : Nat) : Bool := decide (councilSize nCES < 2 * present)

theorem quorum_min (n : Nat) : plenaryQuorum n (24 + n / 2 + 1) = true := by
  simp [plenaryQuorum, councilSize]; omega

/-- Source: DLR 2/2016/M [corpo] art. 4 n.º 3, 4 e 5 (vigor 2025-08-02). A representative may be designated for a
new mandate if their consecutive service is under 12 years, or if at least 4 years have passed since the last
mandate; the limit reached during a mandate takes effect only at its end. -/
def mayBeDesignated (consecutiveYears yearsSinceLastMandate : Nat) : Bool :=
  decide (consecutiveYears < 12) || decide (4 ≤ yearsSinceLastMandate)
def maxConsecutiveService (legislature : Nat) : Nat := 11 + legislature

theorem service_may_exceed_12 (L : Nat) (hL : 1 < L) :
    mayBeDesignated 11 0 = true ∧ 12 < maxConsecutiveService L := by
  simp [mayBeDesignated, maxConsecutiveService]; omega

/-- Source: DLR 2/2016/M [corpo] art. 5 n.º 1 (vigor 2025-08-02). The president starts the designation process
within 15 days of election; designation is completed within 90 days (day numbers). -/
def designationOnTime (election started completed : Nat) : Bool :=
  decide (started ≤ election + 15) && decide (completed ≤ election + 90)

inductive LossGround | withdrawnRecognition | regimentBreach | resignation | presidentResignation
  deriving DecidableEq

/-- Source: DLR 2/2016/M [corpo] art. 6 n.º 1 e 2 (vigor 1900-01-01). Loss of mandate; only on the regiment ground
(b) may the member appeal to the plenary. Written form is required for a), c), d). -/
def lossEffective (g : LossGround) (inWriting : Bool) : Bool :=
  match g with
  | .regimentBreach => true
  | _ => inWriting
def appealToPlenary (g : LossGround) : Bool := g == .regimentBreach

/-- Source: DLR 2/2016/M [corpo] art. 6 n.º 3 (vigor 1900-01-01). Substitution within 30 days of the president's
request. -/
def substitutionOnTime (requested replaced : Nat) : Bool := decide (replaced ≤ requested + 30)

/-- Source: DLR 2/2016/M [corpo] art. 11 n.º 2 b) (vigor 2025-08-02). A further permanent committee needs two
thirds of the members in office. -/
def newPermanentCommittee (votesFor inOffice : Nat) : Bool := decide (2 * inOffice ≤ 3 * votesFor)

/-- Source: DLR 2/2016/M [corpo] art. 11 n.º 5 a) (vigor 2025-08-02). Committee vote with the chair's casting
vote. -/
def committeeAdopts (yes no : Nat) (chairYes : Bool) : Bool :=
  decide (no < yes) || (yes == no && chairYes)

/-- Source: DLR 2/2016/M [corpo] art. 18 n.º 1 e 2 (vigor 2025-08-02). Release from work for meetings: up to 10
working days a year in total, with written notice at least 3 days ahead. -/
def releaseGranted (usedThisYear requested noticeDay meetingDay : Nat) (written : Bool) : Bool :=
  decide (usedThisYear + requested ≤ 10) && written && decide (noticeDay + 3 ≤ meetingDay)

/-- Source: DLR 2/2016/M [corpo] art. 19 (vigor 2025-08-02). Regulation by the Regional Government within 120 days
of the president's election. -/
def regulationOnTime (election adopted : Nat) : Bool := decide (adopted ≤ election + 120)

/-! ## DL 141/1988 — sale of social housing -/

inductive Buyer | tenant | spouse | relative (cohabitsOverYear : Bool) | otherCohabitant (overYear : Bool)

/-- Source: DL 141/1988 [corpo] art. 2 (vigor 1993-09-19). Who may buy a rented dwelling: the tenant or spouse;
on their request, relatives (reading N: any; reading W: only cohabiting for over a year) and other persons
cohabiting for over a year. -/
def eligibleBuyer (wide : Bool) (b : Buyer) (onRequest : Bool) : Bool :=
  match b with
  | .tenant | .spouse => true
  | .relative c => onRequest && (!wide || c)
  | .otherCohabitant c => onRequest && c

/-- Source: DL 141/1988 [corpo] art. 2 (vigor 1993-09-19). Cohabitation "há mais de um ano". -/
def cohabitsOverYear (since today : Date) : Bool := decide (addMonths since 12 < today)

theorem relative_readings_differ :
    eligibleBuyer false (.relative false) true = true ∧ eligibleBuyer true (.relative false) true = false := by
  decide

inductive BlockBuyer | publicLaw | publicUtility | ipss | other
  deriving DecidableEq

/-- Source: DL 141/1988 [corpo] art. 2 n.º 2 (vigor 1993-09-19). Direct sale of whole blocks or neighbourhoods only
to public-law entities, public-utility private entities and IPSS. -/
def blockSaleAllowed (b : BlockBuyer) : Bool := b != .other

/-- Source: DL 141/1988 [corpo] art. 4 n.º 5 (vigor 1993-09-19). Rounding up to the next thousand escudos. -/
def roundUpThousand (x : Nat) : Nat := (x + 999) / 1000 * 1000

/-- Source: DL 141/1988 [corpo] art. 4 n.º 1, 2, 4 e 5 (vigor 1993-09-19). Sale price in escudos: updated value
(art. 5, parameter) less the deduction of the portaria; for Gulbenkian-funded IGAPHE dwellings optionally halved,
in which case no deduction; then rounded up to the thousand. -/
def salePrice (updatedValue deduction : Nat) (gulbenkianReduction : Bool) : Nat :=
  roundUpThousand (if gulbenkianReduction then updatedValue / 2 else updatedValue - deduction)

theorem roundUp_bounds (x : Nat) : x ≤ roundUpThousand x ∧ roundUpThousand x < x + 1000 := by
  unfold roundUpThousand; omega

/-- Source: DL 141/1988 [corpo] art. 4 n.º 5 (vigor 1993-09-19). The price stays fixed for one year from the
acceptance of the proposal; after that it may be updated. -/
def priceMayBeUpdated (accepted today : Date) : Bool := decide (addMonths accepted 12 < today)

/-- Source: DL 141/1988 [corpo] art. 7 n.º 3 (vigor 1900-01-01). IGAPHE / IGFSS settle the amounts owed to the
municipality, with interest, within two years of registering the land in their name. -/
def landSettlementDeadline (registered : Date) : Date := addMonths registered 24

end Law.Acts.Varios.P1822
