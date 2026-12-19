import Law.Common

/-!
# Decreto-Lei n.º 56/2025 (Entidade do Tesouro e Finanças, ETF) — batch 007

Articles formalized (context `decreto`): 3 n.º 7 and 8 (UTAP support to large non-PPP projects), 4 (leadership),
5 n.º 4 and 5 (advisors and secretary of the director-general), 8 n.º 2 c) and 3 (share of guarantee fees, carry-over),
12 (ETF consultants: eligibility, term, overtime, pay, cap, breach), 13 (deadlines for opinions and reports),
16 (Direção Alargada: composition, monthly meetings, simple majority with casting vote, no pay), 18 n.º 3 and 5
(UTAP director: substitute, three-year cooling-off), 19 (UTAP consultants), 28 (20-day deadline for the nominal lists).
Triaged: art. 10 (reference-only). See `results/triage/DL_56_2025_007.jsonl`.

## Modelling choices and readings
* Money in cents (`Law.Cents`); € 10 000 000,00 = 1 000 000 000 cents. The present-value discounting of art. 3 n.º 8
  ("a valores atualizados ... de acordo com as taxas de atualização fixadas") is done by the caller: inputs are already
  discounted.
* Art. 3 n.º 8 says "para a duração de toda a parceria" although n.º 7 is about projects "não enquadráveis na definição
  de parceria público-privada"; read as "for the whole duration of the project". Drafting slip, note only.
* Art. 8 n.º 2 c): 20 % = 20 000 milli-percent; the share is `Law.scaled fees 20000` (10⁻⁵ cent), unrounded.
* Periods in years ("comissão de serviço, pelo período de N anos", "pelo período de três anos") use `addYears`
  (same day N years later, clamped to the end of the month). The statute does not say how the period is counted.
* Art. 13 and 28: day counts are an input (`elapsed`), counted under whatever convention applies; the statute gives
  only the number. Art. 13 n.º 1 does not say what starts the 30-day period (n.º 2 counts from receipt of the
  documentation); the caller supplies the start. Art. 28: the entry-into-force date is an input.
* Art. 12 n.º 2 b) iii) / 19 n.º 1 b) iii): "em ambos os casos com classificação não inferior a 14 valores" is read as
  applying to the two kinds of licenciatura (pre-Bologna; Bologna followed by a master); university teachers and
  researchers qualify under iii) without a grade (`academicOrResearcher`). Theorem `master_route_makes_grade_moot`:
  a Bologna graduate whose master is in a relevant area qualifies under i) whatever the grade, so the grade
  condition bites only when the master is outside the relevant areas. Redundancy, note only.
* Art. 12 n.º 5 / 6, 19 n.º 4 / 5: the option for the origin base pay needs an origin relationship "por tempo
  indeterminado"; the cap of n.º 6 / n.º 5 (base pay of art. 12 n.º 1 of Lei 4/85) is a parameter and applies only
  to cedência de interesse público with that option. TRU levels are mapped to amounts by a parameter `tru`.
* Art. 16: voting members are the 9 listed in n.º 1 (the director-general, the 3 subdirectors-general of art. 4, and
  5 heads of other services). People invited under n.º 3 are not counted as voters (the text gives them no vote).
  With all 9 voting there is never a tie (`no_tie_when_all_vote`); the casting vote matters only with abstentions or
  absences. No quorum is stated.
* Art. 18 n.º 5 / 19 n.º 10: barred while the act date is before `addYears end 3`. Art. 19 n.º 10 extends the
  director's cooling-off to UTAP consultants except a return to the company or activity held immediately before.

## Findings
None.

## Notes (not findings)
* Art. 12 n.º 10 makes a breach of n.º 9 a ground to end the consultant's commission; art. 19 n.º 9 sanctions the
  bidder or private partner instead and states no consequence for the UTAP consultant himself (n.º 7 refers to the
  general regime). Different design, not a gap shown by the text.
* Art. 4 n.º 2 says a subdirector-general directs the UTAP "nos termos previstos no artigo 18.º"; art. 18 speaks of the
  "diretor". Read as the same person.

## Left out
Art. 3 n.º 1 to 6 (mission and list of attributions); art. 4 n.º 3 and art. 5 n.º 1 to 3 (competences, delegation);
art. 8 n.º 1, 2 a), b), d) to g) and n.º 4 (revenue heads, fees fixed by despacho); art. 12 n.º 3, 7, 8, 11, 12 and
art. 19 n.º 2, 6, 7, 11, 12 (publication, seniority, regimes by reference, portaria, ownership of work);
art. 16 n.º 2, 3, 5; art. 18 n.º 1, 2, 4; art. 28 n.º 2 cross-references — organisational or by reference.
-/

namespace Law.Acts.DL_56_2025.P007

open Law

/-! ## Calendar helper -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- End of a commission of `period` years renewed `renewals` times by equal periods. -/
def commissionEnd (start : Date) (period renewals : Nat) : Date :=
  addYears start (period * (renewals + 1))

/-! ## Art. 3 n.º 7 and 8 — large non-PPP infrastructure projects -/

/-- Source: DL 56/2025 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Gross-charge threshold € 10 000 000,00, in cents. -/
def grossChargeThreshold : Cents := 1000000000

/-- Source: DL 56/2025 [decreto] art. 3 n.º 8 (vigor 1900-01-01). Investment threshold € 25 000 000,00, in cents. -/
def investmentThreshold : Cents := 2500000000

/-- Forecast figures for the whole project, already discounted to the moment before the launch decision. -/
structure ProjectForecast where
  grossPublicCharge : Cents
  investment : Cents

/-- Source: DL 56/2025 [decreto] art. 3 n.º 8 (vigor 1900-01-01). "Grande projeto": gross public charge ≥ € 10 M or
investment ≥ € 25 M (both thresholds inclusive). -/
def isLargeProject (p : ProjectForecast) : Bool :=
  decide (p.grossPublicCharge ≥ grossChargeThreshold) || decide (p.investment ≥ investmentThreshold)

/-- Source: DL 56/2025 [decreto] art. 3 n.º 7 (vigor 1900-01-01). The UTAP may support a project when a joint despacho
of the finance minister and the project's minister so provides, the project is a large infrastructure project, it is
not a PPP, and it may be publicly financed or create public charges. -/
def utapMaySupport (p : ProjectForecast) (isInfrastructure isPPP publicFundingOrCharges jointDespacho : Bool) :
    Bool :=
  jointDespacho && isInfrastructure && !isPPP && publicFundingOrCharges && isLargeProject p

/-- Either threshold alone suffices: a project with no investment at all is large if the charge reaches € 10 M. -/
theorem charge_alone_suffices (c : Cents) (h : c ≥ grossChargeThreshold) :
    isLargeProject ⟨c, 0⟩ = true := by
  simp [isLargeProject, h]

/-- Largeness is monotone in both figures. -/
theorem isLargeProject_mono (p q : ProjectForecast) (hc : p.grossPublicCharge ≤ q.grossPublicCharge)
    (hi : p.investment ≤ q.investment) (hp : isLargeProject p = true) : isLargeProject q = true := by
  simp only [isLargeProject, Bool.or_eq_true, decide_eq_true_eq, grossChargeThreshold,
    investmentThreshold] at *
  unfold Cents at *
  omega

/-- One cent below both thresholds is not large. -/
theorem just_below_not_large : isLargeProject ⟨grossChargeThreshold - 1, investmentThreshold - 1⟩ = false := by
  decide

/-! ## Art. 4 — leadership -/

/-- Source: DL 56/2025 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Number of subdirectors-general (direção superior
de 2.º grau) assisting the director-general (1.º grau). -/
def subdirectorsGeneral : Nat := 3

/-- A leadership composition of the ETF. -/
structure Leadership where
  directorsGeneral : Nat
  subdirectors : Nat
  /-- Number of subdirectors-general charged with directing the UTAP. -/
  utapDirectorsAmongSubdirectors : Nat

/-- Source: DL 56/2025 [decreto] art. 4 n.º 1 e 2 (vigor 1900-01-01). One director-general, three subdirectors-general,
and exactly one of these directs the UTAP ("a um dos subdiretores-gerais"). -/
def validLeadership (l : Leadership) : Bool :=
  l.directorsGeneral == 1 && l.subdirectors == subdirectorsGeneral && l.utapDirectorsAmongSubdirectors == 1

/-! ## Art. 5 n.º 4 and 5 — personal staff of the director-general -/

/-- Source: DL 56/2025 [decreto] art. 5 n.º 4 (vigor 1900-01-01). At most two advisors and one secretary. -/
def validPersonalStaff (advisors secretaries : Nat) : Bool :=
  decide (advisors ≤ 2) && decide (secretaries ≤ 1)

/-- Academic degrees, in increasing order. -/
inductive Degree
  | none | bolognaLicenciatura | preBolognaLicenciatura | master | doctorate
  deriving DecidableEq, Repr

/-- Whether a degree is a licenciatura or higher. -/
def Degree.atLeastLicenciatura : Degree → Bool
  | .none => false
  | _ => true

/-- Source: DL 56/2025 [decreto] art. 5 n.º 4 (vigor 1900-01-01). An advisor needs specialised knowledge in areas of
the ETF's attributions (judgment, an input) and a licenciatura or higher degree. -/
def advisorEligible (d : Degree) (specialisedKnowledge : Bool) : Bool :=
  specialisedKnowledge && d.atLeastLicenciatura

/-- Source: DL 56/2025 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Commission of service of two years, renewable for
equal periods. -/
def advisorCommissionEnd (start : Date) (renewals : Nat) : Date := commissionEnd start 2 renewals

/-- Role of the director-general's personal staff. -/
inductive StaffRole | advisor | secretary
  deriving DecidableEq, Repr

/-- Source: DL 56/2025 [decreto] art. 5 n.º 5 (vigor 1900-01-01). TRU pay level: 77 for advisors, 50 for the
secretary. -/
def staffPayLevel : StaffRole → Nat
  | .advisor => 77
  | .secretary => 50

/-! ## Art. 8 n.º 2 c) and 3 — revenue -/

/-- Source: DL 56/2025 [decreto] art. 8 n.º 2 c) (vigor 1900-01-01). Share of State personal-guarantee fees that is
ETF own revenue: 20 % (milli-percent). -/
def guaranteeFeeShare : Rate := 20000

/-- Source: DL 56/2025 [decreto] art. 8 n.º 2 c) (vigor 1900-01-01). ETF revenue from guarantee fees, in 10⁻⁵ cent. -/
def guaranteeFeeRevenue (fees : Cents) : Int := scaled fees guaranteeFeeShare

/-- The ETF receives exactly one fifth of the fees. -/
theorem guaranteeFeeRevenue_one_fifth (fees : Cents) :
    5 * guaranteeFeeRevenue fees = fees * 100000 := by
  simp only [guaranteeFeeRevenue, scaled, guaranteeFeeShare]
  unfold Cents at *
  omega

/-- Source: DL 56/2025 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Unused own-revenue balance carried to the next
year: the whole balance when the budget-execution decree-law allows it (input), otherwise nothing. -/
def ownRevenueCarryOver (unused : Cents) (executionDecreeAllows : Bool) : Cents :=
  if executionDecreeAllows then max unused 0 else 0

/-! ## Art. 12 and 19 — consultants (ETF and UTAP) -/

/-- Qualifications relevant to art. 12 n.º 2 b) and 19 n.º 1 b). -/
structure Candidate where
  degree : Degree
  /-- For a master's or doctorate: whether it is in an area relevant to the post. -/
  higherDegreeInRelevantArea : Bool
  /-- Whether the candidate's licenciatura is in a relevant area. -/
  licenciaturaInRelevantArea : Bool
  /-- Bologna licenciatura followed by a master. -/
  bolognaThenMaster : Bool
  /-- Final grade of the licenciatura, 0–20. -/
  licenciaturaGrade : Nat
  /-- Professional of recognised merit and experience in the relevant areas (judgment). -/
  recognisedMerit : Bool
  /-- University teacher or researcher in the relevant areas. -/
  academicOrResearcher : Bool

/-- Source: DL 56/2025 [decreto] art. 12 n.º 2 b) (vigor 1900-01-01). Eligibility of a consultant: i) doctor or master
in a relevant area; ii) recognised merit; iii) teacher/researcher, or pre-Bologna licenciatura or Bologna licenciatura
followed by a master, with grade ≥ 14, in a relevant area. Also used for art. 19 (same wording, PPP areas). -/
def consultantEligible (c : Candidate) : Bool :=
  let i := (c.degree == .master || c.degree == .doctorate) && c.higherDegreeInRelevantArea
  let ii := c.recognisedMerit
  let licOk := c.degree == .preBolognaLicenciatura || c.bolognaThenMaster
  let iii := c.academicOrResearcher || (licOk && c.licenciaturaInRelevantArea && decide (c.licenciaturaGrade ≥ 14))
  i || ii || iii

/-- Source: DL 56/2025 [decreto] art. 19 n.º 1 b) (vigor 1900-01-01). UTAP consultants: same three routes, relevant
areas being PPPs. -/
def utapConsultantEligible (c : Candidate) : Bool := consultantEligible c

/-- A Bologna graduate with a master in a relevant area qualifies whatever the grade: the grade threshold of iii) is
moot for that route when the master is itself in a relevant area. -/
theorem master_route_makes_grade_moot (c : Candidate) (hd : c.degree = .master)
    (ha : c.higherDegreeInRelevantArea = true) : consultantEligible c = true := by
  simp [consultantEligible, hd, ha]

/-- A plain Bologna licenciatura (no master), with no other route, never qualifies, whatever the grade. -/
theorem bologna_only_never (c : Candidate) (hd : c.degree = .bolognaLicenciatura) (hm : c.bolognaThenMaster = false)
    (hr : c.recognisedMerit = false) (hac : c.academicOrResearcher = false) : consultantEligible c = false := by
  simp [consultantEligible, hd, hm, hr, hac]

/-- A pre-Bologna graduate in a relevant area with grade 13 and no other route is not eligible; with 14 he is. -/
theorem grade_cliff_at_14 (c : Candidate) (hd : c.degree = .preBolognaLicenciatura)
    (hl : c.licenciaturaInRelevantArea = true) (hr : c.recognisedMerit = false)
    (hac : c.academicOrResearcher = false) :
    consultantEligible { c with licenciaturaGrade := 13 } = false ∧
    consultantEligible { c with licenciaturaGrade := 14 } = true := by
  simp [consultantEligible, hd, hl, hr, hac]

/-- Source: DL 56/2025 [decreto] art. 12 n.º 2 c) (vigor 1900-01-01). Commission of three years, renewable for equal
periods. Same for UTAP consultants (art. 19 n.º 1 c)). -/
def consultantCommissionEnd (start : Date) (renewals : Nat) : Date := commissionEnd start 3 renewals

/-- Source: DL 56/2025 [decreto] art. 19 n.º 1 c) (vigor 1900-01-01). UTAP consultants: three years, renewable. -/
def utapConsultantCommissionEnd (start : Date) (renewals : Nat) : Date := commissionEnd start 3 renewals

/-- Source: DL 56/2025 [decreto] art. 12 n.º 2 d) e n.º 4 (vigor 1900-01-01). Exempt from working-time schedule: no
overtime pay whatever the hours, while the legal weekly duration must still be met. Returns (overtime pay, weekly
duty met). -/
def consultantOvertime (_extraHours : Nat) (hoursWorked legalWeeklyHours : Nat) : Cents × Bool :=
  (0, decide (hoursWorked ≥ legalWeeklyHours))

/-- Consultant level (1.º, 2.º, 3.º nível). -/
inductive ConsultantLevel | first | second | third
  deriving DecidableEq, Repr

/-- Source: DL 56/2025 [decreto] art. 12 n.º 5 (vigor 1900-01-01). TRU pay level: 80, 70, 50 for levels 1, 2, 3
(same in art. 19 n.º 4). -/
def consultantPayLevel : ConsultantLevel → Nat
  | .first => 80
  | .second => 70
  | .third => 50

/-- The origin relationship of a consultant, if any. -/
structure Origin where
  basePay : Cents
  indefiniteTerm : Bool
  /-- Exercised through cedência de interesse público. -/
  cedencia : Bool

/-- Source: DL 56/2025 [decreto] art. 12 n.º 5 e 6 (vigor 1900-01-01). Base pay of a consultant: the TRU level amount
(`tru`, a parameter), or, by option, the origin base pay when the origin relationship is of indefinite term; in
cedência de interesse público with that option, capped at `cap` (base pay of art. 12 n.º 1 of Lei 4/85, a
parameter). Same rule in art. 19 n.º 4 e 5. -/
def consultantBasePay (tru : Nat → Cents) (cap : Cents) (lvl : ConsultantLevel) (origin : Option Origin)
    (optsForOrigin : Bool) : Cents :=
  match origin with
  | some o =>
    if optsForOrigin && o.indefiniteTerm then
      (if o.cedencia then min o.basePay cap else o.basePay)
    else tru (consultantPayLevel lvl)
  | none => tru (consultantPayLevel lvl)

/-- Source: DL 56/2025 [decreto] art. 19 n.º 4 e 5 (vigor 1900-01-01). UTAP consultants: same pay rule. -/
def utapConsultantBasePay (tru : Nat → Cents) (cap : Cents) (lvl : ConsultantLevel) (origin : Option Origin)
    (optsForOrigin : Bool) : Cents :=
  consultantBasePay tru cap lvl origin optsForOrigin

/-- In cedência with the origin-pay option the cap always holds. -/
theorem cedencia_option_capped (tru : Nat → Cents) (cap : Cents) (lvl : ConsultantLevel) (o : Origin)
    (hi : o.indefiniteTerm = true) (hc : o.cedencia = true) :
    consultantBasePay tru cap lvl (some o) true ≤ cap := by
  simp [consultantBasePay, hi, hc]
  unfold Cents at *
  omega

/-- The cap does not reach the origin-pay option outside cedência: an origin pay above `cap` is paid in full. -/
theorem no_cap_outside_cedencia (tru : Nat → Cents) (cap : Cents) (lvl : ConsultantLevel) (o : Origin)
    (hi : o.indefiniteTerm = true) (hc : o.cedencia = false) :
    consultantBasePay tru cap lvl (some o) true = o.basePay := by
  simp [consultantBasePay, hi, hc]

/-- Source: DL 56/2025 [decreto] art. 12 n.º 9 e 10 (vigor 1900-01-01). Advising an entity contracting with SPE
companies in a way that creates a conflict of interest (judgment, input) is forbidden, and is a ground to end the
commission. -/
def etfConsultantCessationGround (advisedContractingEntity conflictOrLossOfImpartiality : Bool) : Bool :=
  advisedContractingEntity && conflictOrLossOfImpartiality

/-- Who the UTAP consultant advised, for art. 19 n.º 8. -/
structure UtapAdvice where
  bidderOrItsFinancier : Bool
  pastOrPresentPrivatePartnerOrGroupOrFinancier : Bool

/-- Source: DL 56/2025 [decreto] art. 19 n.º 8 (vigor 1900-01-01). A UTAP consultant in office may not advise bidders
or their financiers, or private partners in UTAP-supported PPPs, their groups or financiers. -/
def utapConsultantBreach (a : UtapAdvice) : Bool :=
  a.bidderOrItsFinancier || a.pastOrPresentPrivatePartnerOrGroupOrFinancier

/-- Source: DL 56/2025 [decreto] art. 19 n.º 9 (vigor 1900-01-01). A breach excludes the bid when it gives the bidder an
advantage that may distort competition (judgment, input), and is a ground to rescind a concluded PPP contract. Returns
(exclude bid, rescission ground). -/
def utapBreachConsequences (a : UtapAdvice) (distortingAdvantage : Bool) : Bool × Bool :=
  (utapConsultantBreach a && distortingAdvantage, utapConsultantBreach a)

/-! ## Art. 13 — deadlines for opinions and reports -/

/-- Source: DL 56/2025 [decreto] art. 13 n.º 1 e 2 (vigor 1900-01-01). Maximum period for RJSPE opinions and reports:
30 days; 60 days, counted from receipt of the documentation, for new companies or restructurings. -/
def opinionDeadlineDays (newOrRestructuring : Bool) : Nat :=
  if newOrRestructuring then 60 else 30

/-- Source: DL 56/2025 [decreto] art. 13 n.º 1 e 2 (vigor 1900-01-01). Opinion issued on time after `elapsed` days. -/
def opinionOnTime (newOrRestructuring : Bool) (elapsed : Nat) : Bool :=
  decide (elapsed ≤ opinionDeadlineDays newOrRestructuring)

/-- An opinion on time under the general rule is on time under the special one, and days 31–60 are on time only for
new companies or restructurings. -/
theorem opinion_window (e : Nat) :
    (opinionOnTime false e = true → opinionOnTime true e = true) ∧
    (30 < e ∧ e ≤ 60 → opinionOnTime true e = true ∧ opinionOnTime false e = false) := by
  simp only [opinionOnTime, opinionDeadlineDays, decide_eq_true_eq, decide_eq_false_iff_not,
    if_true, Bool.false_eq_true, if_false]
  constructor <;> intros <;> omega

/-! ## Art. 16 — Direção Alargada -/

/-- Source: DL 56/2025 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Members: the director-general (a), the
subdirectors-general (b; three by art. 4 n.º 1), and the heads (or designated deputies) of CEPAP, EO, PLANAPP, SG-GOV
and GPEARI (c–g). -/
def extendedBoardMembers : Nat := 1 + subdirectorsGeneral + 5

/-- Source: DL 56/2025 [decreto] art. 16 n.º 6 (vigor 1900-01-01). Simple majority of votes cast; on a tie the
director-general's casting vote decides. -/
def extendedBoardApproves (yes no : Nat) (directorGeneralVotesYes : Bool) : Bool :=
  if no < yes then true else if yes < no then false else directorGeneralVotesYes

/-- Source: DL 56/2025 [decreto] art. 16 n.º 4 (vigor 1900-01-01). At least one ordinary meeting in every month
(`meetingsPerMonth` lists the count of ordinary meetings for each month of the period). -/
def ordinaryMeetingsCompliant (meetingsPerMonth : List Nat) : Bool :=
  meetingsPerMonth.all (fun k => decide (1 ≤ k))

/-- Source: DL 56/2025 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Membership is unpaid. -/
def extendedBoardMemberPay : Cents := 0

/-- With all nine members voting yes or no there is never a tie, so the casting vote is used only with abstentions or
absences. -/
theorem no_tie_when_all_vote (yes no : Nat) (h : yes + no = extendedBoardMembers) (b : Bool) :
    extendedBoardApproves yes no b = decide (no < yes) := by
  simp only [extendedBoardMembers, subdirectorsGeneral] at h
  unfold extendedBoardApproves
  by_cases h1 : no < yes
  · simp [h1]
  · have : yes < no := by omega
    simp [h1, this]

/-- The casting vote decides every tie. -/
theorem tie_follows_director_general (n : Nat) (b : Bool) : extendedBoardApproves n n b = b := by
  simp [extendedBoardApproves]

/-! ## Art. 18 n.º 3 and 5, art. 19 n.º 10 — substitute and cooling-off -/

/-- Source: DL 56/2025 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The UTAP director is substituted by a 1st-level
consultant he designates. -/
def validDirectorSubstitute (designatedByDirector : Bool) (lvl : ConsultantLevel) : Bool :=
  designatedByDirector && lvl == .first

/-- Source: DL 56/2025 [decreto] art. 18 n.º 5 (vigor 1900-01-01). For three years after the end of functions, the
director may not work for or serve (directly or indirectly) entities that are or were private partners in PPPs with
UTAP involvement, or entities of their groups. -/
def directorBarred (endOfFunctions act : Date) (privatePartnerOrGroup : Bool) : Bool :=
  privatePartnerOrGroup && decide (act < addYears endOfFunctions 3)

/-- Source: DL 56/2025 [decreto] art. 19 n.º 10 (vigor 1900-01-01). The director's cooling-off applies to UTAP
consultants, except a return to the company or activity held immediately before taking office. -/
def utapConsultantBarred (endOfFunctions act : Date) (privatePartnerOrGroup returnToPrevious : Bool) : Bool :=
  !returnToPrevious && directorBarred endOfFunctions act privatePartnerOrGroup

/-- The consultants' bar is never wider than the director's. -/
theorem consultant_bar_within_director (e a : Date) (p r : Bool) :
    utapConsultantBarred e a p r = true → directorBarred e a p = true := by
  simp [utapConsultantBarred]

/-- The return exception is the only difference: the same move bars the director but not a returning consultant. -/
theorem return_exception_example :
    directorBarred ⟨2025, 6, 30⟩ ⟨2026, 1, 1⟩ true = true ∧
    utapConsultantBarred ⟨2025, 6, 30⟩ ⟨2026, 1, 1⟩ true true = false := by
  decide

/-- The bar ends on the third anniversary. -/
theorem bar_lifts_on_anniversary : directorBarred ⟨2025, 6, 30⟩ ⟨2028, 6, 30⟩ true = false := by
  decide

/-! ## Art. 28 — nominal lists -/

/-- Source: DL 56/2025 [decreto] art. 28 n.º 1 e 2 (vigor 1900-01-01). The nominal lists, drawn up by the heads of the
UTAM and UTAP and approved by the head of the ETF, must be notified and published within 20 days of the decree-law's
entry into force (`elapsed` days, counted by the applicable convention). -/
def nominalListsOnTime (approvedByEtfHead : Bool) (elapsed : Nat) : Bool :=
  approvedByEtfHead && decide (elapsed ≤ 20)

end Law.Acts.DL_56_2025.P007
