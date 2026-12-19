import Law.Common

/-!
# DL 111/2012 (parcerias público-privadas) — scope, preconditions, project team, approvals, adjudication,
# increases of charges, monitoring

## Articles formalized (`DL 111/2012 [corpo]`)
2, 6, 10, 14, 18, 20, 23, 26, 27.

## Triage
None.

## Modelling choices and readings
* Money is in cents (`Cents`). "Encargo bruto" and "investimento" of art. 2 n.º 5 a) and the increase of charges of
  art. 20 n.º 2 a) are inputs already expressed "a valores atualizados" (the discount rates are set by despacho of the
  finance minister, outside the text).
* Whether a contract fits the definition of art. 2 n.º 1 (durable obligation, collective need, risk on the private
  partner) is a judgment input (`fitsDefinition`). The instruments of n.º 4 are an illustrative list ("entre outros") and
  do not decide scope.
* All periods ("no prazo de N dias", "nos cinco dias subsequentes") are counted as calendar days from the day after the
  trigger with `Date.addDays`; the decree states no business-day rule in these articles.
* Art. 6 n.º 1: each of the sixteen preconditions is a supplied `Bool` (they all turn on judgment); c) and e) apply only
  "quando for o caso" / when authorisations are required, so they are modelled as satisfied when not applicable.
  The caducity periods of art. 21 n.º 1 and 2 of DL 69/2000 are not in the DB; only the extended value (three years)
  is encoded, as 36 months.
* Art. 10 n.º 3 is read together with art. 9 n.º 2 (sector minister indicates two or three members and one or two
  substitutes), encoded locally with its own source line.
* Art. 20 n.º 2 a): «exceto se o respetivo valor não exceder, em termos anuais, 1 milhão de euros brutos ou em termos
  acumulados 10 milhões» is read literally as a disjunction (exempt if either bound holds). The conjunctive reading is
  also encoded; `art20_readings_differ` gives the cases where they part. Kept as a note: the text is ambiguous, not
  contradictory.

## Notes (not findings)
* Art. 2 n.º 5 c) ends with «;» and no further alínea follows in the DB text (DB/drafting artefact).
* Art. 2 n.º 7 makes the partnerships excluded by n.º 5 still subject to arts. 4.º to 7.º (`excluded_n5_still_arts4to7`);
  the military contracts of n.º 8 are outside the regime altogether (`military_outside_everything`).
* Art. 10 names the head of the unit «diretor da Unidade Técnica de Acompanhamento de Projetos» in n.º 1 and
  «Coordenador da Unidade Técnica» in n.º 2 (naming drift, harmless).
* Art. 10: the sector ministry never has a majority of the effective members (`sector_members_minority`).

## Findings
None.

## Left out
Art. 6 n.º 2, 3 and 6 (method of studies; no decidable condition), art. 14 n.º 2 (content of the report),
art. 20 n.º 3 (documents of the request), art. 23 n.º 2, art. 26 n.º 1 and 3 (competences, data access).
-/

namespace Law.Acts.DL_111_2012.P007

open Law

/-- A period of `days` days after `t`, counted from the next day; last day. -/
def deadlineAfter (t : Date) (days : Nat) : Date := t.addDays days

/-- An act on `act` is within `days` days of `t`. -/
def withinDays (t : Date) (days : Nat) (act : Date) : Bool :=
  decide (act.toDays ≤ (deadlineAfter t days).toDays)

/-! ## Art. 2 — scope -/

/-- Kinds of partner on the public side. -/
inductive PublicSide where
  | estado                 -- a)
  | entidadePublicaEstatal -- b)
  | fundoServicoAutonomo   -- c)
  | empresaPublica         -- d)
  | entidadeConstituida    -- e) set up by a) to d) for needs of general interest
  | none                   -- not a public partner
  deriving DecidableEq, Repr

/-- Source: DL 111/2012 [corpo] art. 2 n.º 2 (vigor 2020-03-19). The public partners are those of alíneas a) to e). -/
def isPublicPartner : PublicSide → Bool
  | .none => false
  | _ => true

/-- Source: DL 111/2012 [corpo] art. 2 n.º 2 (vigor 2020-03-19). Entities of alíneas b) to e) (used by arts. 14 and 9). -/
def isEntityBtoE : PublicSide → Bool
  | .entidadePublicaEstatal | .fundoServicoAutonomo | .empresaPublica | .entidadeConstituida => true
  | _ => false

/-- Source: DL 111/2012 [corpo] art. 2 n.º 2 (vigor 2020-03-19). Entities of alíneas d) and e) (used by art. 18 n.º 1). -/
def isEntityDorE : PublicSide → Bool
  | .empresaPublica | .entidadeConstituida => true
  | _ => false

/-- A candidate partnership. -/
structure Partnership where
  /-- Fits the definition of art. 2 n.º 1 (judgment). -/
  fitsDefinition : Bool
  publicSide : PublicSide
  /-- n.º 3: the party in the place of the "non-public" partner is a cooperative or a private non-profit institution. -/
  coopOrNonProfit : Bool
  /-- Forecast gross charge for the public sector over the whole partnership, updated values. -/
  grossCharge : Cents
  /-- Forecast investment excluding maintenance etc., updated values. -/
  investment : Cents
  /-- Maintenance, conservation, repair and replacement costs of assets allocated to the partnership. -/
  maintenanceCosts : Cents
  /-- n.º 5 b): multimunicipal water/sanitation/waste concession under DL 379/93. -/
  multimunicipalConcession : Bool
  /-- n.º 5 c): concession granted by the State by legal act to a public or wholly-public-capital entity. -/
  legalConcessionToPublic : Bool
  /-- n.º 8: military equipment contract under DL 104/2011. -/
  militaryContract : Bool
  deriving Repr

/-- Source: DL 111/2012 [corpo] art. 2 n.º 6 (vigor 2020-03-19). Investment for n.º 5 includes maintenance, conservation, repair and replacement costs. -/
def investmentN5 (p : Partnership) : Cents := p.investment + p.maintenanceCosts

/-- Source: DL 111/2012 [corpo] art. 2 n.º 5 a) (vigor 2020-03-19). Small partnership: gross charge < 10 M€ and investment < 25 M€, cumulatively. -/
def isSmall (p : Partnership) : Bool :=
  decide (p.grossCharge < 1000000000) && decide (investmentN5 p < 2500000000)

/-- Source: DL 111/2012 [corpo] art. 2 n.º 5 (vigor 2020-03-19). Excluded by alíneas a), b) or c). -/
def excludedN5 (p : Partnership) : Bool :=
  isSmall p || p.multimunicipalConcession || p.legalConcessionToPublic

/-- Source: DL 111/2012 [corpo] art. 2 n.º 1 (vigor 2020-03-19). Within the definitional perimeter (n.º 1 to 3). -/
def inPerimeter (p : Partnership) : Bool :=
  p.fitsDefinition && (isPublicPartner p.publicSide || p.coopOrNonProfit)

/-- Source: DL 111/2012 [corpo] art. 2 n.º 3 (vigor 2020-03-19). Full regime applies (n.º 1–3, minus exclusions of n.º 5 and n.º 8). -/
def fullRegimeApplies (p : Partnership) : Bool :=
  inPerimeter p && !excludedN5 p && !p.militaryContract

/-- Source: DL 111/2012 [corpo] art. 2 n.º 7 (vigor 2020-03-19). Partnerships excluded by n.º 5 must still observe arts. 4.º to 7.º; the n.º 8 contracts are outside altogether. -/
def arts4to7Apply (p : Partnership) : Bool :=
  inPerimeter p && !p.militaryContract

/-- Source: DL 111/2012 [corpo] art. 2 n.º 8 (vigor 2020-03-19). Military contracts under DL 104/2011 are outside the regime. -/
def regimeExcludedMilitary (p : Partnership) : Bool := p.militaryContract

theorem excluded_n5_still_arts4to7 (p : Partnership)
    (h : inPerimeter p = true) (hx : excludedN5 p = true) (hm : p.militaryContract = false) :
    fullRegimeApplies p = false ∧ arts4to7Apply p = true := by
  simp [fullRegimeApplies, arts4to7Apply, h, hx, hm]

theorem military_outside_everything (p : Partnership) (hm : p.militaryContract = true) :
    fullRegimeApplies p = false ∧ arts4to7Apply p = false := by
  simp [fullRegimeApplies, arts4to7Apply, hm]

/-- Cumulative test: a large charge alone keeps the partnership in, even with tiny investment. -/
theorem large_charge_alone_not_small (p : Partnership) (h : p.grossCharge ≥ 1000000000) :
    isSmall p = false := by
  have : ¬ p.grossCharge < 1000000000 := Int.not_lt.mpr h
  simp [isSmall, this]

/-- Counting maintenance as investment (n.º 6) can only take a partnership out of the small-partnership exclusion. -/
theorem maintenance_only_removes_exclusion (p : Partnership) (hm : 0 ≤ p.maintenanceCosts)
    (h : isSmall p = true) : decide (p.investment < 2500000000) = true := by
  simp only [isSmall, investmentN5, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  simp only [decide_eq_true_eq]; omega

/-! ## Art. 6 — preconditions -/

/-- The judgments of art. 6 n.º 1 a) to p). -/
structure Preconditions where
  a_publicBenefitAndPrivateReturn : Bool
  b_budgetImpactStudied : Bool
  c_multiannualRulesApply : Bool
  c_multiannualRulesMet : Bool
  d_legalAdequacy : Bool
  e_authorisationsRequired : Bool
  e_authorisationsObtained : Bool
  f_publicObjectives : Bool
  g_privateResults : Bool
  h_termAdequate : Bool
  i_minimiseUnilateralChanges : Bool
  j_effortSpreadAndInterestKept : Bool
  k_competitiveDiligence : Bool
  l_risksIdentified : Bool
  m_riskSharing : Bool
  n_benefitSharingIdentified : Bool
  o_payingEntityAndFunds : Bool
  p_managingEntity : Bool
  deriving Repr

/-- Source: DL 111/2012 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Launching and adjudication presuppose all of a) to p); c) and e) only when applicable. -/
def preconditionsMet (q : Preconditions) : Bool :=
  q.a_publicBenefitAndPrivateReturn && q.b_budgetImpactStudied &&
  (!q.c_multiannualRulesApply || q.c_multiannualRulesMet) && q.d_legalAdequacy &&
  (!q.e_authorisationsRequired || q.e_authorisationsObtained) &&
  q.f_publicObjectives && q.g_privateResults && q.h_termAdequate && q.i_minimiseUnilateralChanges &&
  q.j_effortSpreadAndInterestKept && q.k_competitiveDiligence && q.l_risksIdentified && q.m_riskSharing &&
  q.n_benefitSharingIdentified && q.o_payingEntityAndFunds && q.p_managingEntity

/-- Source: DL 111/2012 [corpo] art. 6 n.º 4 (vigor 1900-01-01). When an environmental impact declaration is required it must be obtained before launch. -/
def diaConditionMet (diaRequired : Bool) (diaDate? : Option Date) (launch : Date) : Bool :=
  !diaRequired || match diaDate? with
    | some d => decide (d < launch)
    | none => false

/-- Source: DL 111/2012 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Launch allowed: n.º 1 preconditions and the prior DIA of n.º 4. -/
def mayLaunch (q : Preconditions) (diaRequired : Bool) (diaDate? : Option Date) (launch : Date) : Bool :=
  preconditionsMet q && diaConditionMet diaRequired diaDate? launch

/-- Source: DL 111/2012 [corpo] art. 6 n.º 5 (vigor 1900-01-01). In the n.º 4 cases the caducity periods of art. 21 n.º 1–2 of DL 69/2000 become three years (months); otherwise the ordinary period (parameter). -/
def diaCaducityMonths (n4Case : Bool) (ordinaryMonths : Nat) : Nat :=
  if n4Case then 36 else ordinaryMonths

/-- Who bears the risks of a bid variant. -/
inductive RiskBearer where
  | privatePartner
  | perContract
  deriving DecidableEq, Repr

/-- Source: DL 111/2012 [corpo] art. 6 n.º 7 (vigor 1900-01-01). Risks of variants based on assumptions different from the DIA's are borne exclusively by the private partner. -/
def variantRiskBearer (variantDeviatesFromDia : Bool) : RiskBearer :=
  if variantDeviatesFromDia then .privatePartner else .perContract

theorem launch_needs_prior_dia (q : Preconditions) (launch : Date) :
    mayLaunch q true none launch = false := by
  simp [mayLaunch, diaConditionMet]

/-! ## Art. 10 — project team (with art. 9 n.º 2) -/

/-- Source: DL 111/2012 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The sector minister indicates two or three effective members and one or two substitutes, respectively. -/
def sectorSubstitutes : Nat → Option Nat
  | 2 => some 1
  | 3 => some 2
  | _ => none

/-- Source: DL 111/2012 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The proposal for the team is due within five days of the determination of art. 9 n.º 3. -/
def teamProposalDeadline (determination : Date) : Date := deadlineAfter determination 5

/-- Source: DL 111/2012 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Team composition (effective, substitutes) given the number of effective members indicated by the sector minister. -/
def teamComposition : Nat → Option (Nat × Nat)
  | 2 => some (5, 2)
  | 3 => some (7, 4)
  | _ => none

/-- Source: DL 111/2012 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The president is the one proposed under n.º 1 unless the finance minister designates the Coordinator of the Unit. -/
def presidentIsCoordinator (designatedByDespacho : Bool) : Bool := designatedByDespacho

/-- The sector ministry's members are always a minority of the effective members, and the other side fills 3 or 4 seats. -/
theorem sector_members_minority (k : Nat) (e s : Nat) (h : teamComposition k = some (e, s)) :
    2 * k < e ∧ (e - k = 3 ∨ e - k = 4) := by
  match k, h with
  | 2, h => simp [teamComposition] at h; omega
  | 3, h => simp [teamComposition] at h; omega

/-- Arts. 9 n.º 2 and 10 n.º 3 fit: the non-sector substitutes are 1 or 2, matching the sector's. -/
theorem substitutes_consistent (k : Nat) (e s ss : Nat)
    (h : teamComposition k = some (e, s)) (h9 : sectorSubstitutes k = some ss) : s - ss = ss := by
  match k, h, h9 with
  | 2, h, h9 => simp [teamComposition, sectorSubstitutes] at h h9; omega
  | 3, h, h9 => simp [teamComposition, sectorSubstitutes] at h h9; omega

/-! ## Art. 14 — approval of launch -/

/-- Source: DL 111/2012 [corpo] art. 14 n.º 1 (vigor 2020-03-19). The management body of the interested entity must be heard when it is one of alíneas b) to e) of art. 2 n.º 2. -/
def mustHearManagementBody (s : PublicSide) : Bool := isEntityBtoE s

/-- Source: DL 111/2012 [corpo] art. 14 n.º 3 (vigor 2020-03-19). The ministers decide on launch within 30 days of the report's presentation. -/
def launchDecisionDeadline (reportPresented : Date) : Date := deadlineAfter reportPresented 30

/-- Contents of the joint despacho approving launch (n.º 4 a) to i)). -/
structure LaunchDespacho where
  programa : Bool
  cadernoEncargos : Bool
  juri : Bool
  analiseOpcoes : Bool
  descricaoFinanciamento : Bool
  interessePublico : Bool
  justificacaoModelo : Bool
  comportabilidade : Bool
  dia : Bool
  deriving Repr

/-- Source: DL 111/2012 [corpo] art. 14 n.º 4 (vigor 2020-03-19). The despacho (or annexes) must contain a) to h), and i) the DIA when required. -/
def launchDespachoComplete (d : LaunchDespacho) (diaRequired : Bool) : Bool :=
  d.programa && d.cadernoEncargos && d.juri && d.analiseOpcoes && d.descricaoFinanciamento &&
  d.interessePublico && d.justificacaoModelo && d.comportabilidade && (!diaRequired || d.dia)

/-! ## Art. 18 — adjudication and termination -/

/-- Who adjudicates. -/
inductive Adjudicator where
  | jointDespachoMinisters
  | managementBodyAfterFavourableDespacho
  deriving DecidableEq, Repr

/-- Source: DL 111/2012 [corpo] art. 18 n.º 1 (vigor 2020-03-19). Adjudication by joint despacho, or by the management body of a d)/e) entity after a favourable joint despacho. -/
def adjudicator (launchedBy : PublicSide) : Adjudicator :=
  if isEntityDorE launchedBy then .managementBodyAfterFavourableDespacho else .jointDespachoMinisters

/-- Source: DL 111/2012 [corpo] art. 18 n.º 2 (vigor 2020-03-19). The joint despacho is issued within 30 days of receipt of the jury report. -/
def adjudicationDespachoDeadline (juryReportReceived : Date) : Date := deadlineAfter juryReportReceived 30

/-- Source: DL 111/2012 [corpo] art. 18 n.º 3 (vigor 2020-03-19). The procedure may be ended at any time, with no indemnity, when results do not satisfactorily meet the public-interest aims (judgment). -/
def mayTerminate (resultsUnsatisfactory : Bool) : Bool := resultsUnsatisfactory

/-- Source: DL 111/2012 [corpo] art. 18 n.º 3 (vigor 2020-03-19). Indemnity due to bidders on termination under n.º 3. -/
def terminationIndemnity : Cents := 0

/-- Source: DL 111/2012 [corpo] art. 18 n.º 5 (vigor 2020-03-19). Termination is mandatory with a single bidder, unless an express reasoned decision of the ministers says otherwise. -/
def mustTerminate (bidders : Nat) (expressReasonedDecisionToContinue : Bool) : Bool :=
  decide (bidders = 1) && !expressReasonedDecisionToContinue

/-- Source: DL 111/2012 [corpo] art. 18 n.º 4 (vigor 2020-03-19). The termination decision follows the formalities of n.º 1 (same decider). -/
def terminationDecider (launchedBy : PublicSide) : Adjudicator := adjudicator launchedBy

theorem mustTerminate_only_single (n : Nat) (b : Bool) (h : mustTerminate n b = true) : n = 1 := by
  simp [mustTerminate] at h; exact h.1

/-! ## Art. 20 — increases and reductions of charges -/

/-- Source: DL 111/2012 [corpo] art. 20 n.º 2 a) (vigor 2020-03-19). Literal (disjunctive) reading: an increase is exempt if annual ≤ 1 M€ or cumulative ≤ 10 M€ (updated, gross). -/
def increaseExemptOr (annual cumulative : Cents) : Bool :=
  decide (annual ≤ 100000000) || decide (cumulative ≤ 1000000000)

/-- Source: DL 111/2012 [corpo] art. 20 n.º 2 a) (vigor 2020-03-19). Alternative (conjunctive) reading: exempt only if both bounds hold. -/
def increaseExemptAnd (annual cumulative : Cents) : Bool :=
  decide (annual ≤ 100000000) && decide (cumulative ≤ 1000000000)

/-- Effect of a decision of the public partner during execution. -/
structure ChargeEffect where
  increasesPublicCharges : Bool
  annualIncrease : Cents
  cumulativeIncrease : Cents
  reducesPrivateCharges : Bool
  deriving Repr

/-- Source: DL 111/2012 [corpo] art. 20 n.º 2 (vigor 2020-03-19). A prior joint despacho of concordance is needed for a) a non-exempt increase of public charges or b) a reduction of the private partner's charges (literal reading of a)). -/
def needsPriorDespacho (c : ChargeEffect) : Bool :=
  (c.increasesPublicCharges && !increaseExemptOr c.annualIncrease c.cumulativeIncrease) || c.reducesPrivateCharges

/-- Source: DL 111/2012 [corpo] art. 20 n.º 2 (vigor 2020-03-19). The concordance despacho is due within 20 days of receipt of the Unit's opinion. -/
def concordanceDeadline (opinionReceived : Date) : Date := deadlineAfter opinionReceived 20

/-- Source: DL 111/2012 [corpo] art. 20 n.º 4 (vigor 2020-03-19). When the budget is not accepted, the despacho authorising a unilateral decision is due within 30 days of receipt of the new opinion (n.º 5). -/
def unilateralDespachoDeadline (newOpinionReceived : Date) : Date := deadlineAfter newOpinionReceived 30

/-- Source: DL 111/2012 [corpo] art. 20 n.º 6 (vigor 2020-03-19). The Unit issues its opinions within 15 days of receiving all required elements. -/
def unitOpinionDeadline (allElementsReceived : Date) : Date := deadlineAfter allElementsReceived 15

/-- Source: DL 111/2012 [corpo] art. 20 n.º 1 (vigor 2020-03-19). Before a unilateral determination that may ground a rebalancing claim, the public partner must estimate its effects and check budget affordability. -/
def mayIssueUnilateralDetermination (effectsEstimated affordabilityChecked : Bool) : Bool :=
  effectsEstimated && affordabilityChecked

/-- Source: DL 111/2012 [corpo] art. 20 n.º 4 (vigor 2020-03-19). Unilateral decision allowed if the ministers did not accept the budget/conditions, a new Unit opinion was issued (n.º 5) and a concordance despacho obtained. -/
def mayDecideUnilaterally (budgetRejected newOpinionIssued concordanceObtained : Bool) : Bool :=
  budgetRejected && newOpinionIssued && concordanceObtained

/-- The two readings of art. 20 n.º 2 a) differ exactly when one bound holds and the other fails. -/
theorem art20_readings_differ (a c : Cents) :
    increaseExemptOr a c ≠ increaseExemptAnd a c ↔
      ((a ≤ 100000000 ∧ ¬ c ≤ 1000000000) ∨ (¬ a ≤ 100000000 ∧ c ≤ 1000000000)) := by
  unfold increaseExemptOr increaseExemptAnd
  by_cases h1 : a ≤ 100000000 <;> by_cases h2 : c ≤ 1000000000 <;> simp [h1, h2]

/-- Under the literal reading, an increase of 1 M€ a year is exempt whatever the cumulative total. -/
theorem or_reading_annual_cap_suffices (c : Cents) : increaseExemptOr 100000000 c = true := by
  simp [increaseExemptOr]

/-- Under the literal reading, a single-year increase of up to 10 M€ is exempt. -/
theorem or_reading_one_year_10M : increaseExemptOr 1000000000 1000000000 = true := by decide

/-- A reduction of the private partner's charges always needs the despacho, with no threshold. -/
theorem reduction_always_needs_despacho (c : ChargeEffect) (h : c.reducesPrivateCharges = true) :
    needsPriorDespacho c = true := by
  simp [needsPriorDespacho, h]

/-! ## Art. 23 — negotiation report -/

/-- Source: DL 111/2012 [corpo] art. 23 n.º 3 (vigor 1900-01-01). The ministers decide on the negotiation report within 30 days of receipt. -/
def negotiationDecisionDeadline (reportReceived : Date) : Date := deadlineAfter reportReceived 30

/-- Source: DL 111/2012 [corpo] art. 23 n.º 1 (vigor 1900-01-01). The interested entity's management body is heard "quando for o caso" (when such an entity exists). -/
def negotiationHearManagementBody (s : PublicSide) : Bool := isEntityBtoE s

/-! ## Art. 26 — quarterly report -/

/-- Source: DL 111/2012 [corpo] art. 26 n.º 2 (vigor 1900-01-01). The quarterly report on charges is due by day 20 of the month following each quarter (`q` ∈ 1..4). -/
def quarterlyReportDue (year q : Nat) : Date :=
  if q = 4 then ⟨year + 1, 1, 20⟩ else ⟨year, 3 * q + 1, 20⟩

theorem quarterlyReportDue_valid (year q : Nat) (h1 : 1 ≤ q) (h4 : q ≤ 4) :
    (quarterlyReportDue year q).valid = true := by
  unfold quarterlyReportDue Date.valid Date.daysInMonth
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> simp

/-! ## Art. 27 — arbitration -/

/-- Source: DL 111/2012 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Public partners inform the Unit of any request to submit a dispute to arbitration within three days. -/
def arbitrationNoticeDeadline (requestDate : Date) : Date := deadlineAfter requestDate 3

/-- Source: DL 111/2012 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Notice given in time. -/
def arbitrationNoticeInTime (requestDate noticeDate : Date) : Bool := withinDays requestDate 3 noticeDate

end Law.Acts.DL_111_2012.P007
