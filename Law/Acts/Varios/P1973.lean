import Law.Common

/-!
# Varios batch 1973: Madeira health departments transition (DRR 17/2026/M), RETEX subprogramme C (DN 264/1993),
# Lajes / Flores extraordinary pension (Lei 32/1996), industrial waste (Lei 20/1999), immigrant associations
# (Lei 115/1999), school evaluation (Lei 31/2002), pensioners in public functions (Lei 11/2014), Joker prizes and
# draw (Portaria 550/2001)

## Articles formalized
* DRR 17/2026/M art. 27 (effects on entry into force, maintenance until the DRSL organic diploma, 45 days to submit
  the draft organic diplomas), with the entry date of art. 29 (day after publication on 2026-09-21).
* DN 264/1993 (anexo) art. 2 (promoter and project access conditions, 90-day dispensation for new entities, 30-day
  cadastre commitment, start after application, 25 % / 90-day advance rule), art. 12 (autonomy > 0,2, coverage > 1,
  own funds ≥ 25 %, C2b extras), art. 17 (60 / 15 / 15 / 15 / 30 / 30-day periods, annulment after 15 days without a
  reply), art. 19 (120-day decision, 15-day communication), art. 22 (60-day refund, APB rate at notification),
  art. 29 (no cumulation with other national schemes; cumulation with Subprogramme A up to 75 % of the investment).
* Lei 32/1996 art. 3 (eligibility), art. 4 (90-day application window and the transitional window), art. 5 (pension
  rate with a 10-year bonus, no penalties, capped by the maximum formation rate).
* Lei 20/1999 art. 2-A (30 days after publication), art. 2-B (deadline 2000-12-31), art. 6 n.º 2 (RIP licences lapse
  after 2 years; renewal only after the law is revised), art. 7 (public discussion ≥ 60 days including site choices).
* Lei 115/1999 art. 10 (regulation within 90 days, after hearing immigrant associations).
* Lei 31/2002 art. 8-A (expert eligibility; global fee = 50 % of TRU level 9 per evaluation and expert), art. 17 and
  art. 18 (120 days from entry into force; art. 18 must provide an appeal instance).
* Lei 11/2014 art. 5 (scope, 1,5 IAS exemption for invalidity pensioners, 10-day communication, day-20 monthly
  communication, suspension / top-up, joint liability, and via n.º 8 the option of art. 4 n.º 4).
* Portaria 550/2001 art. 5 (55 % of revenue to prizes, six categories by trailing digits, no accumulation, first-prize
  minimum and rollover, Departamento de Jogos redistribution option), art. 12 (seven digit balls, resumption rule).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Day periods: «no prazo de N dias a contar de» a date = on or
  before `date + N` days (`Date.addDays`); comparisons are done on `Date.toDays`. Years: same day N years later,
  clamped to the month end (`addYears`).
* Entry-into-force dates of Lei 115/1999, Lei 31/2002 and Lei 32/1996 are not in the DB text (only «nos termos
  gerais» or a production-of-effects rule), so they are parameters.
* DN 264/1993 art. 2 n.º 2 f) «Ter início após a data de apresentação»: strictly after. The «início» is the date of
  the oldest invoice (n.º 3), except a down payment of at most 25 % of the eligible cost it relates to, dated in the
  90 days before submission. Transitional projects (art. 30) and prior studies less than a year old are exempt.
* DN 264/1993 art. 17 / 19: a timeline counts days per phase; the reply time of art. 17 n.º 2 and
  the allegations period of art. 17 n.º 4 b) do not count towards the 120 days (see Findings for the
  wrong reference). `countedDays false` counts the allegations only to compare.
* DN 264/1993 art. 22: the statute fixes the rate (APB 180-day rate in force at notification) but not the interest
  period or formula; the interest amount is an input, the rate a function of the date.
* Lei 32/1996 art. 5: the general-regime formation rate as a function of years is a parameter (`grRate`).
* Lei 11/2014 art. 5 n.º 4 «suspende a pensão ou efetua o pagamento da pensão no montante correspondente à diferença
  entre a remuneração e a pensão»: read as a top-up — suspended when the remuneration reaches the pension, otherwise
  pension − remuneration is paid. The literal order «remuneração − pensão» gives a different, increasing amount
  (`art5_readings_differ`); kept as a note since the top-up is the only reading consistent with n.º 4's alternative.
* Portaria 550/2001 art. 5: a bet's category is fixed by the number of trailing digits equal to the JOKER number
  (7 → 1.º, …, 2 → 6.º); n.º 3 is the choice of a single category. The first-prize pot = 55 % of revenue − fixed prizes
  paid + rollover; per winning bet the share, but at least 500 000 €.

## Findings
* DN 264/1993 [anexo] art. 19 n.º 2 has a wrong reference: the decision is taken in 120 days «tendo
  em conta o disposto no n.º 2 e na alínea b) do n.º 4 do artigo 18.º», but art. 18 has only three
  numbers. The rules meant are those of art. 17: n.º 2, by which «O tempo de resposta não é
  considerado para efeitos do decurso dos prazos referidos no número anterior e no n.º 2 do artigo
  19.º», and n.º 4 b), the 30 days for «alegações contrárias». Read so, the allegations do not count
  and every unfavourable timeline within the periods of art. 17, with a reappraisal of up to 15
  days, fits in the 120 days (`unfavourable_corrected_fits_120`).
  `unfavourable_with_allegations_exceeds_120` only shows that they would not always fit if the
  allegations counted.

## Notes (not findings)
* DN 264/1993 art. 2 n.º 3 says «Para os efeitos da alínea e) do número anterior»; the start-of-project rule belongs
  to alínea f) (alínea e) is about public procurement and environment). Applied to f).
* DRR 17/2026/M art. 27 n.º 1 says the creation of DRSL and IRAS is «prevista no artigo 23.º»; it is art. 24 that
  creates them (art. 23 is a maintenance rule). No effect on the rule. The DB gives art. 27 vigor 2026-10-28, while
  art. 29 (entry the day after publication) gives 2026-09-22; the 45 days run from the latter (`drr_submit_deadline`).
* Portaria 550/2001 art. 5: nothing says what happens when the fixed prizes of categories 2-6 exceed the 55 % pool
  (`fixed_prizes_can_exceed_pool`); outside the text.
* Lei 32/1996 art. 4: n.º 1 and n.º 2 overlap for workers who ceased before publication; either window suffices.

## Left out
DRR 17/2026/M arts. 15, 16, 23 (organisational, triaged). Lei 20/1999 art. 6 n.º 1 and n.º 3 (periodic evaluation with
no decidable trigger; the art. 5 n.º 6 legislation is outside the batch). Portaria 550/2001 art. 12 n.º 2, 4, 5.
-/

namespace Law.Acts.Varios.P1973

open Law

/-- Same calendar day `n` years later, clamped to the end of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- `act` is on or before `n` days after `start` (and not before `start`). -/
def withinDays (start act : Date) (n : Nat) : Bool :=
  start.toDays ≤ act.toDays && act.toDays ≤ start.toDays + n

/-! ## DRR 17/2026/M -/

/-- Source: DRR 17/2026/M [decreto] art. 29 (vigor 1900-01-01). Entry into force the day after publication
(published 2026-09-21). -/
def drrEntry : Date := Date.addDays ⟨2026, 9, 21⟩ 1

/-- Source: DRR 17/2026/M [decreto] art. 27 n.º 4 (vigor 2026-10-28). Draft organic diplomas of DRSL and IRAS go to
the Conselho do Governo Regional within 45 days of entry into force. -/
def drrSubmitDeadline : Date := Date.addDays drrEntry 45

/-- Source: DRR 17/2026/M [decreto] art. 27 n.º 1-3 (vigor 2026-10-28). On a date `t`: creation of DRSL / IRAS and
extinction of DRS / DRPPIL take effect from entry into force; the DRS / DRPPIL organic acts and service commissions
stay in force until the DRSL organic diploma and structure are approved. -/
structure DrrState where
  createdAndExtinct : Bool
  oldActsMaintained : Bool
  deriving DecidableEq, Repr

def drrState (t : Date) (drslOrganicApproved : Bool) : DrrState :=
  { createdAndExtinct := decide (drrEntry.toDays ≤ t.toDays)
    oldActsMaintained := decide (drrEntry.toDays ≤ t.toDays) && !drslOrganicApproved }

theorem drr_submit_deadline : drrSubmitDeadline = ⟨2026, 11, 6⟩ := by decide +kernel

/-! ## DN 264/1993 (RETEX subprogramme C) -/

structure Invoice where
  date : Date
  amount : Cents
  /-- down payment (sinalização) -/
  isAdvance : Bool
  /-- eligible cost of the expense the invoice relates to -/
  eligibleCost : Cents
  deriving Repr

/-- Source: DN 264/1993 [anexo] art. 2 n.º 3 (vigor 1900-01-01). A down payment of at most 25 % of the eligible cost
of its expense, with documents in the 90 days before submission, does not mark the start of the project. -/
def permittedAdvance (app : Date) (i : Invoice) : Bool :=
  i.isAdvance && decide (i.amount * 100 ≤ 25 * i.eligibleCost) &&
    decide (i.date.toDays < app.toDays) && decide (app.toDays ≤ i.date.toDays + 90)

/-- Source: DN 264/1993 [anexo] art. 2 n.º 2 f) (vigor 1900-01-01). The project starts after the application (start
= oldest invoice not a permitted advance), unless transitional under art. 30 or a prior study under one year old. -/
def startCondition (app : Date) (invs : List Invoice) (transitional priorStudyUnderOneYear : Bool) : Bool :=
  transitional || priorStudyUnderOneYear ||
    invs.all (fun i => permittedAdvance app i || decide (app.toDays < i.date.toDays))

structure Promoter where
  /-- n.º 1 a), b), c): judgment inputs -/
  capacityAdequate : Bool
  humanResourcesAdequate : Bool
  accountsAdequate : Bool
  /-- n.º 1 d) -/
  noDebtsOrSecured : Bool
  constitution : Date
  /-- n.º 1 e) -/
  cadastreApplicable : Bool
  cadastreRequested : Bool
  cadastreCommitted30 : Bool
  deriving Repr

/-- Source: DN 264/1993 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Promoter conditions; entities legally constituted
in the 90 days before the application are dispensed from proof of no debts; cadastre registration requested or
committed within 30 days, when applicable. -/
def promoterOk (app : Date) (p : Promoter) : Bool :=
  p.capacityAdequate && p.humanResourcesAdequate && p.accountsAdequate &&
    (p.noDebtsOrSecured ||
      (decide (p.constitution.toDays ≤ app.toDays) && decide (app.toDays ≤ p.constitution.toDays + 90))) &&
    (!p.cadastreApplicable || p.cadastreRequested || p.cadastreCommitted30)

structure Project where
  inAnnexINute : Bool
  fitsProgramme : Bool
  generalInterest : Bool
  adequateFinancing : Bool
  legalComplianceWhenApplicable : Bool
  transitional : Bool
  priorStudyUnderOneYear : Bool
  invoices : List Invoice
  deriving Repr

/-- Source: DN 264/1993 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Project conditions a)-f). -/
def projectOk (app : Date) (j : Project) : Bool :=
  j.inAnnexINute && j.fitsProgramme && j.generalInterest && j.adequateFinancing &&
    j.legalComplianceWhenApplicable &&
    startCondition app j.invoices j.transitional j.priorStudyUnderOneYear

theorem advance_over_quarter_starts_project (app : Date) (i : Invoice) (h : i.amount * 100 > 25 * i.eligibleCost) :
    permittedAdvance app i = false := by
  have : ¬ (i.amount * 100 ≤ 25 * i.eligibleCost) := by unfold Cents at *; omega
  simp [permittedAdvance, this]

theorem new_entity_dispensed (app : Date) (p : Promoter) (h1 : p.capacityAdequate ∧ p.humanResourcesAdequate ∧
    p.accountsAdequate) (hc : p.constitution.toDays ≤ app.toDays ∧ app.toDays ≤ p.constitution.toDays + 90)
    (hcad : p.cadastreApplicable = false) : promoterOk app p = true := by
  obtain ⟨a, b, c⟩ := h1
  simp [promoterOk, a, b, c, hcad, hc.1, hc.2]

structure C2Firm where
  equity : Cents
  totalAssets : Cents
  permanentCapital : Cents
  netFixedAssets : Cents
  ownFundsInProject : Cents
  projectTotalCost : Cents
  groundedPlan : Bool
  externalSupervision : Bool
  deriving Repr

/-- Source: DN 264/1993 [anexo] art. 12 n.º 1 (vigor 1998-09-06). Measure C2: equity / total assets > 0,2, permanent
capital / net fixed assets > 1, own funds ≥ 25 % of total cost, grounded plan, external supervision. -/
def c2Ok (f : C2Firm) : Bool :=
  decide (5 * f.equity > f.totalAssets) && decide (f.permanentCapital > f.netFixedAssets) &&
    decide (4 * f.ownFundsInProject ≥ f.projectTotalCost) && f.groundedPlan && f.externalSupervision

/-- Source: DN 264/1993 [anexo] art. 12 n.º 2 (vigor 1998-09-06). Submeasure C2b adds demonstration effects,
co-responsible external entity and commitment to demonstration and visits. -/
def c2bOk (f : C2Firm) (demonstrative coResponsibleEntity demoCommitment : Bool) : Bool :=
  c2Ok f && demonstrative && coResponsibleEntity && demoCommitment

theorem c2_autonomy_boundary_fails (f : C2Firm) (h : 5 * f.equity = f.totalAssets) : c2Ok f = false := by
  have : ¬ (5 * f.equity > f.totalAssets) := by unfold Cents at *; omega
  simp [c2Ok, this]

/-- Days per phase of the appraisal (each clarification reply listed separately). -/
structure Timeline where
  dgiDays : Nat
  replies : List Nat
  opinionDays : Nat
  commissionDays : Nat
  favourable : Bool
  homologationDays : Nat
  allegationsDays : Nat
  reappraisalDays : Nat
  ministerialDays : Nat
  deriving Repr

/-- Source: DN 264/1993 [anexo] art. 17 n.º 2 (vigor 1900-01-01). A reply over 15 days annuls the application. -/
def annulled (t : Timeline) : Bool := t.replies.any (· > 15)

/-- Source: DN 264/1993 [anexo] art. 17 n.º 1-4 (vigor 1900-01-01). Periods: DGI 60, opinions 15, Commission 15;
unfavourable path: allegations 30, ministerial decision 30. -/
def periodsRespected (t : Timeline) : Bool :=
  !annulled t && decide (t.dgiDays ≤ 60) && decide (t.opinionDays ≤ 15) && decide (t.commissionDays ≤ 15) &&
    (t.favourable || (decide (t.allegationsDays ≤ 30) && decide (t.ministerialDays ≤ 30)))

/-- Source: DN 264/1993 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Days counted towards the 120-day
decision, reply time excluded (art. 17 n.º 2). `excludeAllegations = true` is the rule: the
reference is to art. 17 n.º 4 b), not to art. 18. `false` counts the allegations, only to compare.
Opinions run inside the DGI analysis. -/
def countedDays (excludeAllegations : Bool) (t : Timeline) : Nat :=
  if t.favourable then t.dgiDays + t.commissionDays + t.homologationDays
  else t.dgiDays + t.commissionDays + (if excludeAllegations then 0 else t.allegationsDays) +
    t.reappraisalDays + t.ministerialDays

/-- Source: DN 264/1993 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Decision within 120 days of the application. -/
def decisionTimely (excludeAllegations : Bool) (t : Timeline) : Bool := decide (countedDays excludeAllegations t ≤ 120)

/-- Source: DN 264/1993 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Communication within 15 days of the decision. -/
def communicationTimely (decision comm : Date) : Bool := withinDays decision comm 15

/-- Unfavourable path with every period of art. 17 used in full and an immediate reappraisal. -/
def fullUnfavourable : Timeline :=
  { dgiDays := 60, replies := [15], opinionDays := 15, commissionDays := 15, favourable := false,
    homologationDays := 0, allegationsDays := 30, reappraisalDays := 0, ministerialDays := 30 }

/-- Finding (wrong reference): the periods of art. 17 in full fit in the 120 days when the
allegations are left out, as the right reference orders; they would add up to 135 days if the
allegations counted, which the text does not say. -/
theorem unfavourable_with_allegations_exceeds_120 :
    periodsRespected fullUnfavourable = true ∧ countedDays false fullUnfavourable = 135 ∧
      decisionTimely false fullUnfavourable = false ∧ decisionTimely true fullUnfavourable = true := by decide

/-- With the reference corrected to art. 17, an unfavourable timeline within its periods fits in the
120 days if the reappraisal takes at most 15. -/
theorem unfavourable_corrected_fits_120 (t : Timeline) (h : periodsRespected t = true) (hf : t.favourable = false)
    (hr : t.reappraisalDays ≤ 15) : decisionTimely true t = true := by
  simp [periodsRespected, hf] at h
  simp [decisionTimely, countedDays, hf]; omega

/-- Source: DN 264/1993 [anexo] art. 22 (vigor 1900-01-01). Refund of the contribution within 60 days of the
notification of rescission. -/
def refundDeadline (notification : Date) : Date := Date.addDays notification 60

/-- Source: DN 264/1993 [anexo] art. 22 (vigor 1900-01-01). Amount to refund: contribution received, plus interest
if charged; the interest rate is the APB 180-day rate in force on the notification date. -/
def refundAmount (received : Cents) (chargeInterest : Bool) (interest : Cents) : Cents :=
  received + (if chargeInterest then interest else 0)

def interestRate (apb180 : Date → Rate) (notification : Date) : Rate := apb180 notification

/-- Source: DN 264/1993 [anexo] art. 29 (vigor 1900-01-01). No cumulation with other national aid of the same
nature for the same expenses; cumulation with Subprogramme A only if the total ≤ 75 % of the investment. -/
def cumulationOk (otherNationalSameExpenses : Bool) (thisAid subA investment : Cents) : Bool :=
  !otherNationalSameExpenses && (decide (subA = 0) || decide ((thisAid + subA) * 100 ≤ 75 * investment))

/-! ## Lei 32/1996 -/

structure Worker where
  /-- art. 1: Lajes US detachment or Flores French station -/
  inScope : Bool
  postExtinction : Bool
  generalRegime : Bool
  ageAtCessation : Nat
  recordYears : Nat
  serviceYearsImmediatelyBefore : Nat
  deriving Repr

/-- Source: Lei 32/1996 [corpo] art. 3 (vigor 1900-01-01). Extraordinary pension: contract ended by extinction of
posts; general regime; age ≥ 45 at cessation; ≥ 15 years of records; ≥ 10 years of service just before. -/
def eligible (w : Worker) : Bool :=
  w.inScope && w.postExtinction && w.generalRegime && decide (w.ageAtCessation ≥ 45) &&
    decide (w.recordYears ≥ 15) && decide (w.serviceYearsImmediatelyBefore ≥ 10)

/-- Source: Lei 32/1996 [corpo] art. 1 (vigor 1900-01-01) and the act header: publication date 1996-08-16. -/
def lei32Publication : Date := ⟨1996, 8, 16⟩

/-- Source: Lei 32/1996 [corpo] art. 4 n.º 1-2 (vigor 1900-01-01). Application within 90 days of cessation; those who
ceased between 1991-12-01 and publication may apply until 90 days after entry into force. -/
def applicationTimely (entry cessation filing : Date) : Bool :=
  withinDays cessation filing 90 ||
    (decide ((⟨1991, 12, 1⟩ : Date).toDays ≤ cessation.toDays) && decide (cessation.toDays ≤ lei32Publication.toDays) &&
      decide (filing.toDays ≤ entry.toDays + 90))

/-- Source: Lei 32/1996 [corpo] art. 5 (vigor 2024-01-01). Formation years carry a 10-year bonus; penalties and
reducing factors are not applied; the rate never exceeds the general regime's maximum formation rate. -/
def extraordinaryRate (grRate : Nat → Rate) (maxRate : Rate) (recordYears : Nat) : Rate :=
  min (grRate (recordYears + 10)) maxRate

def extraordinaryPension (grRate : Nat → Rate) (maxRate : Rate) (refEarnings : Cents) (recordYears : Nat) : Int :=
  scaled refEarnings (extraordinaryRate grRate maxRate recordYears)

theorem pension_capped (grRate : Nat → Rate) (maxRate : Rate) (e : Cents) (he : 0 ≤ e) (y : Nat) :
    extraordinaryPension grRate maxRate e y ≤ scaled e maxRate := by
  unfold extraordinaryPension extraordinaryRate scaled
  exact Int.mul_le_mul_of_nonneg_left (Int.min_le_right _ _) he

theorem eligible_formation_years (w : Worker) (h : eligible w = true) : w.recordYears + 10 ≥ 25 := by
  simp [eligible] at h; omega

/-! ## Lei 20/1999 -/

/-- Source: Lei 20/1999 [corpo] art. 2-A (vigor 2000-08-15). The Government revises DL 321/99 within 30 days of the
publication of the law (publication date is an input). -/
def revisionDeadline (publication : Date) : Date := Date.addDays publication 30

/-- Source: Lei 20/1999 [corpo] art. 2-B (vigor 2000-08-15). Authorisation and award of all landfills by 2000-12-31. -/
def landfillsTimely (done : Date) : Bool := decide (done ≤ ⟨2000, 12, 31⟩)

/-- Source: Lei 20/1999 [corpo] art. 6 n.º 2 (vigor 2000-08-15). An RIP treatment licence lapses after two years;
renewal requires the law to have been revised after the periodic evaluation. -/
def ripLicenceValid (grant t : Date) : Bool := decide (t < addYears grant 2)

def ripRenewalAllowed (lawRevisedAfterEvaluation : Bool) : Bool := lawRevisedAfterEvaluation

/-- Source: Lei 20/1999 [corpo] art. 7 (vigor 2000-08-15). Public discussion of at least 60 days, which must include
the choice of sites for the RIP treatment infrastructures. -/
def publicDiscussionOk (days : Nat) (includesSites : Bool) : Bool := decide (days ≥ 60) && includesSites

theorem rip_leap_grant : addYears ⟨2024, 2, 29⟩ 2 = ⟨2026, 2, 28⟩ := by decide

/-! ## Lei 115/1999 -/

/-- Source: Lei 115/1999 [corpo] art. 10 (vigor 1900-01-01). Regulation within 90 days of entry into force, after
hearing the immigrant associations. -/
def regulationOk (entry regulation : Date) (associationsHeard : Bool) : Bool :=
  withinDays entry regulation 90 && associationsHeard

/-! ## Lei 31/2002 -/

inductive Degree | doctor | master | licenciado | other
  deriving DecidableEq, Repr

/-- Source: Lei 31/2002 [corpo] art. 8-A n.º 3 (vigor 2013-01-01). Experts: higher-education teachers or researchers,
preferably doctors; masters or licenciados only with a recognised, especially relevant curriculum. -/
def expertEligible (teacherOrResearcher : Bool) (d : Degree) (relevantCurriculum : Bool) : Bool :=
  teacherOrResearcher && match d with
    | .doctor => true
    | .master | .licenciado => relevantCurriculum
    | .other => false

/-- Source: Lei 31/2002 [corpo] art. 8-A n.º 5 (vigor 2013-01-01). Global fee: per external evaluation and per expert,
50 % of TRU level 9 (`expertsPerEvaluation` lists the experts of each evaluation). Units of 10⁻⁵ cent. -/
def globalFee (tru9 : Cents) (expertsPerEvaluation : List Nat) : Int :=
  scaled tru9 50000 * (expertsPerEvaluation.foldl (· + ·) 0 : Nat)

/-- Source: Lei 31/2002 [corpo] art. 17 (vigor 1900-01-01). The CNE standing committee is set up within 120 days of
entry into force. -/
def committeeTimely (entry setup : Date) : Bool := withinDays entry setup 120

/-- Source: Lei 31/2002 [corpo] art. 18 (vigor 2013-01-01). The external-evaluation regime within 120 days of entry
into force, providing for an appeal instance. -/
def evaluationRegimeOk (entry adopted : Date) (hasAppeal : Bool) : Bool := withinDays entry adopted 120 && hasAppeal

/-! ## Lei 11/2014 -/

/-- Source: Lei 11/2014 [corpo] art. 5 n.º 5 (vigor 2019-02-01). Invalidity / incapacity pensioners whose total
pension is below 1,5 IAS are outside the article. -/
def exempt (invalidity : Bool) (pension ias : Cents) : Bool := invalidity && decide (2 * pension < 3 * ias)

/-- Source: Lei 11/2014 [corpo] art. 5 n.º 1, 5 (vigor 2019-02-01). Applies to public pensioners authorised (or
renewed) to exercise public functions, unless exempt. -/
def applies (publicPensionerInFunctions invalidity : Bool) (pension ias : Cents) : Bool :=
  publicPensionerInFunctions && !exempt invalidity pension ias

/-- Source: Lei 11/2014 [corpo] art. 5 n.º 2 (vigor 2019-02-01). Start of functions and pay communicated within 10
days of the start. -/
def startCommunicationTimely (start comm : Date) : Bool := withinDays start comm 10

/-- Source: Lei 11/2014 [corpo] art. 5 n.º 6 (vigor 2019-02-01). Paying entities report each month's amounts by day
20 of that month. -/
def monthlyReportTimely (month report : Date) : Bool :=
  report.y == month.y && report.m == month.m && decide (report.d ≤ 20)

/-- Source: Lei 11/2014 [corpo] art. 5 n.º 4 (vigor 2019-02-01). Pension paid while in functions: suspended when the
remuneration reaches the pension, otherwise the difference (top-up reading). -/
def pensionPaid (pension remuneration : Cents) : Cents :=
  if remuneration ≥ pension then 0 else pension - remuneration

/-- Literal order of n.º 4 («diferença entre a remuneração e a pensão»), for comparison only. -/
def pensionPaidLiteral (pension remuneration : Cents) : Cents := max (remuneration - pension) 0

/-- Source: Lei 11/2014 [corpo] art. 5 n.º 7 (vigor 2019-02-01). On a missed communication the head of the entity is
personally and jointly liable with the beneficiary for the undue amounts paid. -/
def jointlyLiable (communicationMissed : Bool) (undue : Cents) : Bool := communicationMissed && decide (undue > 0)

/-- Source: Lei 11/2014 [corpo] art. 5 n.º 8 (vigor 2019-02-01) and art. 4 n.º 4 (vigor 2017-06-01). Excepted
categories (art. 4 n.º 3) choose: full pension + 1/3 of base pay, or full pay + 1/3 of pension. Returns 3 × total. -/
def optionTotal3 (pension basePay : Cents) (keepPension : Bool) : Int :=
  if keepPension then 3 * pension + basePay else 3 * basePay + pension

theorem top_up_total_is_max (p r : Cents) : r + pensionPaid p r = max r p := by
  unfold pensionPaid; unfold Cents at *; split <;> omega

theorem option_beats_top_up (p r : Cents) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    3 * (r + pensionPaid p r) ≤ max (optionTotal3 p r true) (optionTotal3 p r false) := by
  unfold pensionPaid optionTotal3
  simp only [ite_true, Bool.false_eq_true, ite_false]; unfold Cents at *; split <;> omega

theorem art5_readings_differ : pensionPaid 100000 150000 = 0 ∧ pensionPaidLiteral 100000 150000 = 50000 := by decide

theorem exempt_boundary (ias : Cents) (hias : ias % 2 = 0) :
    exempt true (3 * ias / 2) ias = false := by
  unfold Cents at *; simp [exempt]; omega

/-! ## Portaria 550/2001 (Joker) -/

/-- Number of trailing digits (out of `n`) where `a` and `b` agree. -/
def trailingMatch : Nat → Nat → Nat → Nat
  | 0, _, _ => 0
  | n + 1, a, b => if a % 10 = b % 10 then 1 + trailingMatch n (a / 10) (b / 10) else 0

/-- Source: Portaria 550/2001 [corpo] art. 5 n.º 2-3 (vigor 2017-07-28). Category of a bet: 7 matching trailing
digits → 1.º, 6 → 2.º, 5 → 3.º, 4 → 4.º, 3 → 5.º, 2 → 6.º; only the highest category (no accumulation). -/
def category (bet joker : Nat) : Option Nat :=
  let k := trailingMatch 7 bet joker
  if k ≥ 2 then some (8 - k) else none

/-- Source: Portaria 550/2001 [corpo] art. 5 n.º 2 b)-f) (vigor 2017-07-28). Fixed prizes, in cents. -/
def fixedPrize : Nat → Cents
  | 2 => 5000000
  | 3 => 500000
  | 4 => 50000
  | 5 => 5000
  | 6 => 500
  | _ => 0

/-- Source: Portaria 550/2001 [corpo] art. 5 n.º 2 a) (vigor 2017-07-28). Minimum first prize per bet, cents. -/
def firstMinimum : Cents := 50000000

/-- Source: Portaria 550/2001 [corpo] art. 5 n.º 1 (vigor 2017-07-28). Prize pool = 55 % of revenue (admitted bets +
annulled bets without refund), units of 10⁻⁵ cent. -/
def prizePool (admitted annulledNoRefund : Cents) : Int := scaled (admitted + annulledNoRefund) 55000

/-- Source: Portaria 550/2001 [corpo] art. 5 n.º 2 a), 4 (vigor 2017-07-28). First-prize pot: pool − fixed prizes paid
+ rollover from the previous contest; per winning bet the share, at least 500 000 €. Cents. -/
def firstPot (pool fixedPaid rollover : Cents) : Cents := pool - fixedPaid + rollover

def firstPerBet (pot : Cents) (winners : Nat) : Cents := max (pot / winners) firstMinimum

/-- Source: Portaria 550/2001 [corpo] art. 5 n.º 4-5 (vigor 2017-07-28). With no first-prize winner the pot rolls to
the next contest, unless the Departamento de Jogos, publicised before bets open, has decided to distribute it to the
next lower category with a winner. Returns the amount rolled over. -/
def rollover (firstWinners : Nat) (deptDecided publicisedBefore : Bool) (pot : Cents) : Cents :=
  if firstWinners = 0 ∧ !(deptDecided && publicisedBefore) then pot else 0

theorem fixed_prizes_decrease : ∀ c ∈ [2, 3, 4, 5], fixedPrize c = 10 * fixedPrize (c + 1) := by decide

theorem first_prize_at_least_ten_seconds (pot : Cents) (w : Nat) : firstPerBet pot w ≥ 10 * fixedPrize 2 := by
  rw [show fixedPrize 2 = 5000000 from rfl]; unfold firstPerBet firstMinimum; unfold Cents at *; omega

theorem jackpot_bet_first : category 1234567 1234567 = some 1 ∧ category 9234567 1234567 = some 2 ∧
    category 1234500 1234567 = none ∧ category 1234560 1234567 = none ∧ category 1234467 1234567 = some 6 := by decide

/-- 1000 bets each winning the 2.º prize exceed the pool of a 40 M€ revenue (fixed prizes can exceed the pool). -/
theorem fixed_prizes_can_exceed_pool :
    1000 * fixedPrize 2 * 100000 > prizePool 4000000000 0 := by decide

/-- Source: Portaria 550/2001 [corpo] art. 12 n.º 1, 3 (vigor 2013-03-22). Seven balls 0-9 form the JOKER number;
after an interruption the draw resumes as soon as possible, or the next day if it exceeds two hours; balls already
drawn stay valid. -/
def jokerNumber (balls : List Nat) : Option Nat :=
  if balls.length = 7 ∧ balls.all (· ≤ 9) then some (balls.foldl (fun acc d => 10 * acc + d) 0) else none

def resumptionDay (drawDay : Date) (interruptionMinutes : Nat) : Date :=
  if interruptionMinutes > 120 then Date.addDays drawDay 1 else drawDay

theorem joker_number_bound (balls : List Nat) (n : Nat) (h : jokerNumber balls = some n) : n ≤ 9999999 := by
  unfold jokerNumber at h
  split at h
  · rename_i hb
    obtain ⟨hl, ha⟩ := hb
    injection h with h; subst h
    match balls, hl with
    | [a, b, c, d, e, f, g], _ =>
      simp at ha; simp [List.foldl]; omega
  · cases h

end Law.Acts.Varios.P1973
