import Law.Common

/-!
# DL 106/2002 (bombeiros profissionais da administração local) — batch 007: decreto arts. 7, 9, 10, 12, 15, 17,
18, 28-A, 29-A, 31, 35, 37, 39

Formalized:
* art. 7: recruitment for the command posts (escolha for regiment/battalion/autonomous company and ICNF posts,
  concurso for sapador company commanders, municipal command posts and technical assistants), the licenciatura +
  four-years requirements, the seven-year transitional opening to the top sapador/municipal categories, and the
  five-year comissão de serviço renewable once.
* arts. 9, 10, 12: command pay as 100 / 85 / 80 / 70 % of a municipal reference post (director municipal for the
  sapadores; chefe de divisão for CB1/CB2 and director de departamento for CB3/CB4 municipal corps); the technical
  assistant of a company exists only if the company is autonomous.
* art. 15: promotion requirements in the sapador career (source category, 3 or 4 years, Bom, promotion course;
  stage grade ≥ 14 for bombeiro sapador).
* art. 17: graduation by the arithmetic mean of course and curricular grades; the three-year bar after two
  unjustified withdrawals/exclusions.
* art. 18: stage admission (age under 25 in the year the concurso opens; 12.º / 9.º ano), one-year duration, legal
  form (CAP vs comissão de serviço extraordinária), pay at the 1st position and repositioning at the 2nd with Bom.
* art. 28-A: change of functions at 50 (on request, subject to habilitação and service needs) and as of right at 55
  (with the worker's agreement, possibly outside the corps); no loss of base pay; category unchanged.
* art. 29-A: the phased suplemento de condição de bombeiro sapador (10/15/20 % and 10/12,5/15 %, € 300 floor from
  2028), paid 12 times; prontidão only for the listed functions; call-outs as overtime with extra costs paid.
* art. 31: progression by escalão after 2 years in escalão 1 and 3 years in the others.
* art. 35: the 2002-2005 transitional retirement ages of the bombeiros municipais.
* art. 37: acquired access despite stricter qualifications; old qualifications accepted for concursos open or opened
  within six months of entry into force.
* art. 39: one year less for the first promotion after entry into force.

Outside facts (read from the DB, each with its own `Source:` line): entry into force (art. 41: day 1 of the month after
publication; publication 2002-04-13 from the DB header, so 2002-05-01) and the permanent municipal retirement ages of
art. 28 n.º 2 (the DB marks art. 28 as revoked).

Modelling choices and readings:
* Art. 7 «experiência de, pelo menos, quatro anos na área da proteção e do socorro e no exercício de funções de
  comando ou de chefia»: read as four years of experience that are both in that area and in command/chief functions
  (`yearsCommandInArea ≥ 4`). The looser reading (four years in the area, plus some command experience) is not encoded.
* Art. 7 n.º 1 vs n.º 2: a commander of an autonomous sapador company is literally covered by both n.º 1 (escolha) and
  n.º 2 (concurso) — theorem `autonomous_company_commander_in_both`. Resolved by specialty (n.º 1 names the autonomous
  company specifically), so `recruitmentMethod` gives n.º 1 precedence. Note, not a finding.
* Art. 7 n.º 3 «respectivamente» ties escolha/concurso to the n.º 1/n.º 2 posts, so both the top-two sapador
  categories and the top municipal category may compete for either kind of post during the window (until
  2009-05-01, exclusive). The window is spent; the text is still in the 2019 version.
* Art. 7 n.º 5 «renovável por igual período»: one renewal, 10 years at most.
* Percentages are exact (`scaled`, units of 10⁻⁵ cent); the statute gives no rounding.
* Art. 12 n.º 2 b) «chefe de director de departamento municipal» is a drafting slip; read as director de departamento
  municipal, consistent with a) and c). Note.
* Art. 17: the mean is kept doubled (`course + curricular`) so ranking is exact; the grading scale is not stated.
* Art. 17 n.º 4: the three years count from the second unjustified withdrawal/exclusion (input `yearsSinceLast`).
* Art. 18 n.º 2 «idade inferior a 25 anos, completados no ano da abertura do concurso»: the age reached in the opening
  year, i.e. `openYear - birthYear < 25`. The 9.º ano / bombeiro de 3.ª classe branch refers to art. 16 d), which the
  DB marks as revoked; kept as written.
* Art. 18 n.º 7 «classificação mínima de Bom» and art. 15 g) «não inferior a 14 valores» use different scales; the DB
  text does not map one to the other, so both are separate inputs.
* Art. 28-A n.º 3: the right at 55 does not repeat «quando estejam habilitados» or the service-needs condition; read
  as unconditional except for the worker's agreement (n.º 4).
* Art. 29-A covers only the sapador career categories in n.ºs 2-3; n.º 1 grants the supplement to all «bombeiros
  profissionais», but no rate is set for other posts (command posts, adjuntos), so `supplementRate` is `none` for them.
  Not claimed as a finding: whether such posts get it via their category of origin is outside the text.
* Art. 29-A d): «não podendo ser inferior a € 300» is a floor on the monthly supplement (`30000` cents).
* Art. 31: «sem prejuízo das disposições sobre a avaliação do desempenho» is a Bool input.
* Art. 35: spent (2002-2005) and its base, art. 28 n.º 2, is revoked in the DB; formalized anyway as it is a table.
* Art. 39: applies to «actuais funcionários» (in the career on 2002-05-01) for their first promotion afterwards;
  does not touch the stage route (art. 15 g), no years requirement).

Findings: none.

Theorems: `autonomous_company_commander_in_both`, `sapador_pay_order`, `municipal_rates_match_sapador`,
`commission_max_ten_years`, `art39_reduced_years`, `progression_years_to_reach`, `supplement_rate_monotone`,
`supplement_floor_binds_iff`, `supplement_2028_ge_2027`, `transitional_age_ge_permanent`,
`last_phase_meets_permanent`, `change_never_cuts_pay`, `outside_corps_needs_55`, `art7_window_end`,
`art37_window_end`.
-/

namespace Law.Acts.DL_106_2002.P007

open Law

/-! ## Dates -/

/-- Calendar month addition without day clamping (only used on day-1 dates here). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Source: DL 106/2002 [decreto] art. 41 (vigor 1900-01-01). Entry into force on day 1 of the month after
publication (publication 2002-04-13, DB header). -/
def entryIntoForceOf (publication : Date) : Date := ⟨(addMonths ⟨publication.y, publication.m, 1⟩ 1).y,
  (addMonths ⟨publication.y, publication.m, 1⟩ 1).m, 1⟩

/-- Source: DL 106/2002 [decreto] art. 41 (vigor 1900-01-01). Entry into force of DL 106/2002: 2002-05-01. -/
def entryIntoForce : Date := entryIntoForceOf ⟨2002, 4, 13⟩

/-! ## Categories -/

/-- Categories of the sapador career (art. 15), in ascending order. -/
inductive SapCat
  | recruta | sapador | subchefe2 | subchefe1 | subchefePrincipal | chefe2 | chefe1 | chefePrincipal
  deriving DecidableEq, Repr

/-- Categories of the municipal career (art. 16 / art. 35). -/
inductive MunCat
  | recruta | bombeiro3 | bombeiro2 | bombeiro1 | subchefe | chefe
  deriving DecidableEq, Repr

/-! ## Art. 7 — recruitment for command posts -/

inductive Corps | sapadores | municipais | icnf
  deriving DecidableEq, Repr
inductive Level | regiment | battalion | company
  deriving DecidableEq, Repr
inductive Role | comandante | segundo | adjuntoTecnico
  deriving DecidableEq, Repr

structure Post where
  corps : Corps
  level : Level
  autonomous : Bool
  role : Role
  deriving DecidableEq, Repr

inductive Method | escolha | concurso
  deriving DecidableEq, Repr

def isCommandRole (r : Role) : Bool := r == .comandante || r == .segundo

def regBatOrAutCo (p : Post) : Bool :=
  p.level == .regiment || p.level == .battalion || (p.level == .company && p.autonomous)

/-- Source: DL 106/2002 [decreto] art. 7 n.º 1 (vigor 2019-07-03). Posts filled by escolha: (2.º) comandante of a
sapador regiment, battalion or autonomous company. -/
def coveredN1 (p : Post) : Bool := p.corps == .sapadores && isCommandRole p.role && regBatOrAutCo p

/-- Source: DL 106/2002 [decreto] art. 7 n.º 2 (vigor 2019-07-03). Posts filled by concurso: comandante of a
sapador company, and the command posts of the bombeiros municipais. -/
def coveredN2 (p : Post) : Bool :=
  (p.corps == .sapadores && p.level == .company && p.role == .comandante)
  || (p.corps == .municipais && isCommandRole p.role)

/-- Source: DL 106/2002 [decreto] art. 7 n.º 4 (vigor 2019-07-03). Technical assistants of professional corps,
by concurso. -/
def coveredN4 (p : Post) : Bool := (p.corps == .sapadores || p.corps == .municipais) && p.role == .adjuntoTecnico

/-- Source: DL 106/2002 [decreto] art. 7 n.º 6 (vigor 2019-07-03). (2.º) comandante of a regiment, battalion or
autonomous company of the ICNF Força de Sapadores Bombeiros Florestais, by escolha. -/
def coveredN6 (p : Post) : Bool := p.corps == .icnf && isCommandRole p.role && regBatOrAutCo p

/-- Source: DL 106/2002 [decreto] art. 7 n.º 1 (vigor 2019-07-03). Recruitment method, n.ºs 1 and 6 (escolha)
taking precedence over n.º 2 by specialty; n.ºs 2 and 4 by concurso; `none` if not a post of art. 7. -/
def recruitmentMethod (p : Post) : Option Method :=
  if coveredN1 p || coveredN6 p then some .escolha
  else if coveredN2 p || coveredN4 p then some .concurso
  else none

/-- A commander of an autonomous sapador company is literally within both n.º 1 (escolha) and n.º 2 (concurso). -/
theorem autonomous_company_commander_in_both :
    coveredN1 ⟨.sapadores, .company, true, .comandante⟩ = true ∧
    coveredN2 ⟨.sapadores, .company, true, .comandante⟩ = true := by decide

structure Candidate where
  licenciado : Bool
  /-- years of experience in proteção e socorro exercising command or chief functions -/
  yearsCommandInArea : Nat
  /-- years of experience in the annex III areas exercising command or chief functions (n.º 6) -/
  yearsCommandAnnexIII : Nat
  careerTecnicaSuperior : Bool
  careerSapador : Bool
  yearsInCareer : Nat
  sapCat : Option SapCat
  munCat : Option MunCat

/-- Source: DL 106/2002 [decreto] art. 7 n.º 3 (vigor 2019-07-03). End (exclusive) of the seven-year transitional
period counted from entry into force. -/
def transitionalEnd : Date := ⟨entryIntoForce.y + 7, entryIntoForce.m, entryIntoForce.d⟩

theorem art7_window_end : transitionalEnd = ⟨2009, 5, 1⟩ := by decide

/-- Source: DL 106/2002 [decreto] art. 7 n.º 3 (vigor 2019-07-03). Transitional eligibility for n.º 1 / n.º 2 posts:
sapadores of the two highest categories and municipal firefighters of the highest category, within seven years. -/
def transitionalEligible (c : Candidate) (asOf : Date) : Bool :=
  decide (asOf < transitionalEnd) &&
  (c.sapCat == some .chefePrincipal || c.sapCat == some .chefe1 || c.munCat == some .chefe)

/-- Source: DL 106/2002 [decreto] art. 7 n.º 1 (vigor 2019-07-03). Eligibility for an art. 7 post: licenciatura and
four years (n.ºs 1, 2), the n.º 3 transitional route, the n.º 4 career route and the n.º 6 annex III route.
Source: DL 106/2002 [decreto] art. 7 n.º 2 (vigor 2019-07-03). Same requirements for the concurso posts.
Source: DL 106/2002 [decreto] art. 7 n.º 4 (vigor 2019-07-03). Adjunto técnico: técnico superior or licensed
sapador with four years in the career. -/
def eligible (p : Post) (c : Candidate) (asOf : Date) : Bool :=
  if coveredN6 p then c.licenciado && decide (c.yearsCommandAnnexIII ≥ 4)
  else if coveredN1 p || coveredN2 p then
    (c.licenciado && decide (c.yearsCommandInArea ≥ 4)) || transitionalEligible c asOf
  else if coveredN4 p then
    (c.careerTecnicaSuperior || (c.careerSapador && c.licenciado)) && decide (c.yearsInCareer ≥ 4)
  else false

/-- Source: DL 106/2002 [decreto] art. 7 n.º 5 (vigor 2019-07-03). Length of a comissão de serviço in a command
post: five years, renewable once for an equal period (`none` for more renewals). -/
def commissionYears (renewals : Nat) : Option Nat :=
  if renewals ≤ 1 then some (5 * (renewals + 1)) else none

theorem commission_max_ten_years (r n : Nat) (h : commissionYears r = some n) : n ≤ 10 := by
  unfold commissionYears at h
  split at h
  · cases h; omega
  · cases h

/-! ## Arts. 9, 10, 12 — command pay -/

inductive SapPost | regBatCmdt | regBat2nd | companyCmdt | regBatAdjunto | companyAdjunto
  deriving DecidableEq, Repr

/-- Source: DL 106/2002 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Pay rates (of the director municipal base pay).
Source: DL 106/2002 [decreto] art. 9 n.º 2 (vigor 1900-01-01). 2.º comandante 85 %.
Source: DL 106/2002 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Company commander 80 %.
Source: DL 106/2002 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Regiment/battalion adjunto técnico 70 %.
Source: DL 106/2002 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Company adjunto técnico 70 %. -/
def sapPayRate : SapPost → Rate
  | .regBatCmdt => 100000
  | .regBat2nd => 85000
  | .companyCmdt => 80000
  | .regBatAdjunto => 70000
  | .companyAdjunto => 70000

/-- Source: DL 106/2002 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A company may have an adjunto técnico only when
it operates autonomously, outside a regiment or battalion. -/
def postExists (p : SapPost) (companyAutonomous : Bool) : Bool :=
  match p with
  | .companyAdjunto => companyAutonomous
  | _ => true

/-- Source: DL 106/2002 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Pay of a sapador command post, exact (10⁻⁵ cent),
given the director municipal base pay. -/
def sapPay (directorMunicipal : Cents) (p : SapPost) : Int := scaled directorMunicipal (sapPayRate p)

theorem sapador_pay_order (b : Cents) (hb : 0 < b) :
    sapPay b .regBatCmdt > sapPay b .regBat2nd ∧ sapPay b .regBat2nd > sapPay b .companyCmdt ∧
    sapPay b .companyCmdt > sapPay b .regBatAdjunto ∧ sapPay b .regBatAdjunto = sapPay b .companyAdjunto := by
  simp only [sapPay, scaled, sapPayRate]; unfold Cents at *
  exact ⟨by omega, by omega, by omega, by trivial⟩

inductive CBType | cb1 | cb2 | cb3 | cb4
  deriving DecidableEq, Repr
inductive RefPost | chefeDivisao | directorDepartamento
  deriving DecidableEq, Repr
inductive MunPost | comandante | segundo | adjunto
  deriving DecidableEq, Repr

/-- Source: DL 106/2002 [decreto] art. 12 n.º 1 (vigor 1900-01-01). CB1/CB2: reference is chefe de divisão.
Source: DL 106/2002 [decreto] art. 12 n.º 2 (vigor 1900-01-01). CB3/CB4: reference is director de departamento. -/
def munReference : CBType → RefPost
  | .cb1 | .cb2 => .chefeDivisao
  | .cb3 | .cb4 => .directorDepartamento

/-- Source: DL 106/2002 [decreto] art. 12 n.º 1 (vigor 1900-01-01). 100 / 85 / 70 % of the reference base pay
(same in n.º 2). -/
def munPayRate : MunPost → Rate
  | .comandante => 100000
  | .segundo => 85000
  | .adjunto => 70000

/-- Source: DL 106/2002 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Pay of a municipal command post, given the base
pay of both reference posts. -/
def munPay (chefeDivisao directorDepartamento : Cents) (t : CBType) (p : MunPost) : Int :=
  let ref := match munReference t with
    | .chefeDivisao => chefeDivisao
    | .directorDepartamento => directorDepartamento
  scaled ref (munPayRate p)

theorem municipal_rates_match_sapador :
    munPayRate .comandante = sapPayRate .regBatCmdt ∧ munPayRate .segundo = sapPayRate .regBat2nd ∧
    munPayRate .adjunto = sapPayRate .regBatAdjunto := by decide

/-! ## Arts. 15, 39 — promotion -/

/-- Source: DL 106/2002 [decreto] art. 15 (vigor 1900-01-01). For each target category, the source category and
the years required in it (alíneas a) to f)); `none` for the stage route g) and the base. -/
def promotionReq : SapCat → Option (SapCat × Nat)
  | .chefePrincipal => some (.chefe1, 3)
  | .chefe1 => some (.chefe2, 3)
  | .chefe2 => some (.subchefePrincipal, 3)
  | .subchefePrincipal => some (.subchefe1, 3)
  | .subchefe1 => some (.subchefe2, 3)
  | .subchefe2 => some (.sapador, 4)
  | _ => none

/-- Source: DL 106/2002 [decreto] art. 39 (vigor 1900-01-01). Years required, reduced by one for current
officials' first promotion after entry into force. -/
def requiredYears (target : SapCat) (firstPromotionOfCurrentOfficial : Bool) : Option Nat :=
  (promotionReq target).map fun (_, y) => if firstPromotionOfCurrentOfficial then y - 1 else y

/-- Source: DL 106/2002 [decreto] art. 15 (vigor 1900-01-01). Eligibility for promotion: source category, years,
Bom, promotion course; for bombeiro sapador, recruta approved in stage with at least 14. -/
def promotionEligible (target current : SapCat) (yearsInCat : Nat) (bom courseOK : Bool) (stageGrade : Nat)
    (firstPromotionOfCurrentOfficial : Bool) : Bool :=
  match target with
  | .sapador => current == .recruta && decide (stageGrade ≥ 14)
  | _ => match promotionReq target, requiredYears target firstPromotionOfCurrentOfficial with
    | some (src, _), some y => current == src && decide (yearsInCat ≥ y) && bom && courseOK
    | _, _ => false

theorem art39_reduced_years :
    requiredYears .subchefe2 true = some 3 ∧
    ∀ t, t ≠ .subchefe2 → promotionReq t ≠ none → requiredYears t true = some 2 := by
  refine ⟨rfl, ?_⟩
  intro t h1 h2
  cases t <;> simp_all [requiredYears, promotionReq]

/-! ## Art. 17 — promotion courses -/

/-- Source: DL 106/2002 [decreto] art. 17 n.º 1 (vigor 2019-07-03). Final grade as twice the arithmetic mean of the
course grade and the curricular assessment (exact; candidates ranked by it). -/
def finalGradeX2 (course curricular : Nat) : Nat := course + curricular

/-- Source: DL 106/2002 [decreto] art. 17 n.º 4 (vigor 2019-07-03). Barred from a new promotion course for three
years after two withdrawals/exclusions that were unjustified or attributable to the official. -/
def barredFromCourse (unjustifiedWithdrawals yearsSinceLast : Nat) : Bool :=
  decide (unjustifiedWithdrawals ≥ 2) && decide (yearsSinceLast < 3)

/-! ## Art. 18 — stage -/

inductive StageTarget | bombeiroSapador | bombeiro3
  deriving DecidableEq, Repr

/-- Source: DL 106/2002 [decreto] art. 18 n.º 2 (vigor 2026-03-14). Stage candidacy: age under 25 reached in the
year the concurso opens; 12.º ano for bombeiro sapador, 9.º ano for bombeiro de 3.ª classe. -/
def stageCandidateOK (t : StageTarget) (birthYear openYear schoolYears : Nat) : Bool :=
  decide (openYear - birthYear < 25) &&
  match t with
  | .bombeiroSapador => decide (schoolYears ≥ 12)
  | .bombeiro3 => decide (schoolYears ≥ 9)

inductive StageBond | contratoAdministrativoProvimento | comissaoServicoExtraordinaria
  deriving DecidableEq, Repr

/-- Source: DL 106/2002 [decreto] art. 18 n.º 5 (vigor 2026-03-14). Legal form of the stage. -/
def stageBond (bondedToPublicService : Bool) : StageBond :=
  if bondedToPublicService then .comissaoServicoExtraordinaria else .contratoAdministrativoProvimento

/-- Source: DL 106/2002 [decreto] art. 18 n.º 6 (vigor 2026-03-14). The stage lasts one year. -/
def stageEnd (start : Date) : Date := ⟨start.y + 1, start.m, start.d⟩

/-- Source: DL 106/2002 [decreto] art. 18 n.º 4 (vigor 2026-03-14). Recruits are paid at the 1st position of
bombeiro sapador; Source: DL 106/2002 [decreto] art. 18 n.º 7 (vigor 2026-03-14). those approved with at least Bom
are repositioned at the 2nd. -/
def payPosition (stageFinished approvedWithBom : Bool) : Nat :=
  if stageFinished && approvedWithBom then 2 else 1

/-! ## Art. 28-A — change of functions -/

/-- Source: DL 106/2002 [decreto] art. 28-A n.º 1 (vigor 2019-07-03). Categories covered: bombeiro sapador,
subchefe de 2.ª, de 1.ª and principal. -/
def changeCategory (c : SapCat) : Bool :=
  c == .sapador || c == .subchefe2 || c == .subchefe1 || c == .subchefePrincipal

/-- Source: DL 106/2002 [decreto] art. 28-A n.º 1 (vigor 2019-07-03). At 50: on request, if qualified and per service
needs. Source: DL 106/2002 [decreto] art. 28-A n.º 3 (vigor 2019-07-03). At 55: as of right.
Source: DL 106/2002 [decreto] art. 28-A n.º 4 (vigor 2019-07-03). Requires the worker's agreement. -/
def changeGranted (age : Nat) (c : SapCat) (qualified serviceNeedsAllow workerAgrees : Bool) : Bool :=
  changeCategory c && workerAgrees &&
  (decide (age ≥ 55) || (decide (age ≥ 50) && qualified && serviceNeedsAllow))

/-- Source: DL 106/2002 [decreto] art. 28-A n.º 3 (vigor 2019-07-03). Placement outside the corps only for the
as-of-right change at 55, with agreement (n.º 4). -/
def outsideCorpsAllowed (age : Nat) (c : SapCat) (workerAgrees : Bool) : Bool :=
  changeCategory c && workerAgrees && decide (age ≥ 55)

/-- Source: DL 106/2002 [decreto] art. 28-A n.º 5 (vigor 2019-07-03). No cut in base pay: the worker keeps the
higher of the original base pay and that of the new functions; category unchanged (n.º 6). -/
def basePayAfterChange (original newFunctions : Cents) : Cents := max original newFunctions

theorem change_never_cuts_pay (o n : Cents) : basePayAfterChange o n ≥ o := by
  unfold basePayAfterChange; unfold Cents at *; omega

theorem outside_corps_needs_55 (a : Nat) (c : SapCat) (w : Bool) (h : outsideCorpsAllowed a c w = true) :
    a ≥ 55 := by
  simp [outsideCorpsAllowed] at h; omega

/-! ## Art. 29-A — suplemento de condição de bombeiro sapador -/

inductive SupGroup | baseAndSubchefes | chefes
  deriving DecidableEq, Repr

/-- Source: DL 106/2002 [decreto] art. 29-A n.º 2 (vigor 2026-03-14). Bombeiro sapador (including recruta,
experimental and practical periods) and subchefes. Source: DL 106/2002 [decreto] art. 29-A n.º 3 (vigor 2026-03-14).
Chefes. -/
def supGroup : SapCat → SupGroup
  | .chefe2 | .chefe1 | .chefePrincipal => .chefes
  | _ => .baseAndSubchefes

/-- Source: DL 106/2002 [decreto] art. 29-A n.º 2 (vigor 2026-03-14). Phased rate 10/15/20/20 %.
Source: DL 106/2002 [decreto] art. 29-A n.º 3 (vigor 2026-03-14). Phased rate 10/12,5/15/15 %. -/
def supplementRate (g : SupGroup) (d : Date) : Option Rate :=
  if d < ⟨2025, 1, 1⟩ then none
  else if d < ⟨2026, 1, 1⟩ then some 10000
  else if d < ⟨2027, 1, 1⟩ then some (match g with | .baseAndSubchefes => 15000 | .chefes => 12500)
  else some (match g with | .baseAndSubchefes => 20000 | .chefes => 15000)

/-- Source: DL 106/2002 [decreto] art. 29-A n.º 2 d) (vigor 2026-03-14). From 2028 the supplement is at least € 300. -/
def floorCents : Cents := 30000

/-- Source: DL 106/2002 [decreto] art. 29-A n.º 1 (vigor 2026-03-14). Monthly supplement (exact, 10⁻⁵ cent) for a
sapador category, with the 2028 floor (n.ºs 2 d) and 3 d)). -/
def monthlySupplement (c : SapCat) (d : Date) (base : Cents) : Option Int :=
  (supplementRate (supGroup c) d).map fun r =>
    if d < ⟨2028, 1, 1⟩ then scaled base r else max (scaled base r) (floorCents * 100000)

/-- Source: DL 106/2002 [decreto] art. 29-A n.º 1 (vigor 2026-03-14). Paid in 12 months. -/
def annualSupplement (c : SapCat) (d : Date) (base : Cents) : Option Int :=
  (monthlySupplement c d base).map (12 * ·)

inductive Purpose | fireFighting | civilRescue | waterRescue | medicalRescue | staffShortage
  deriving DecidableEq, Repr

/-- Source: DL 106/2002 [decreto] art. 29-A n.º 5 (vigor 2026-03-14). Prontidão de comparência only for the listed
functions, never to fill staff shortages. -/
def prontidaoAllowed : Purpose → Bool
  | .staffShortage => false
  | _ => true

/-- Source: DL 106/2002 [decreto] art. 29-A n.º 6 (vigor 2026-03-14). A call-out is overtime; extra transport and
meal costs over those of normal hours are paid. -/
def calloutExtraCosts (calloutCosts normalCosts : Cents) : Cents := max 0 (calloutCosts - normalCosts)

theorem supplement_rate_monotone (g : SupGroup) (y₁ y₂ : Nat) (h : y₁ ≤ y₂) :
    ((supplementRate g ⟨y₁, 1, 1⟩).getD 0) ≤ ((supplementRate g ⟨y₂, 1, 1⟩).getD 0) := by
  cases g <;>
  simp only [supplementRate, LT.lt, Date.key] <;>
  (repeat' split) <;> simp_all <;> omega

/-- From 2028 the € 300 floor binds exactly when base pay is under € 1 500 (20 % group) or € 2 000 (15 % group). -/
theorem supplement_floor_binds_iff (base : Cents) :
    (scaled base 20000 < floorCents * 100000 ↔ base < 150000) ∧
    (scaled base 15000 < floorCents * 100000 ↔ base < 200000) := by
  unfold scaled floorCents; unfold Cents at *; constructor <;> omega

/-- 2028 only adds the floor: same rate as 2027, never less. -/
theorem supplement_2028_ge_2027 (c : SapCat) (base : Cents) :
    ∃ a b, monthlySupplement c ⟨2027, 6, 1⟩ base = some a ∧ monthlySupplement c ⟨2028, 6, 1⟩ base = some b ∧
      a ≤ b := by
  cases c <;> refine ⟨_, _, rfl, rfl, ?_⟩ <;> exact Int.le_max_left _ _

/-! ## Art. 31 — progression -/

/-- Source: DL 106/2002 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Years in escalão `e` before moving up: 2 in
escalão 1, 3 in the others. -/
def yearsInEscalao (e : Nat) : Nat := if e = 1 then 2 else 3

/-- Source: DL 106/2002 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Progression to the next escalão, subject to the
performance-assessment rules (input). -/
def mayProgress (e yearsServed : Nat) (assessmentOK : Bool) : Bool :=
  decide (yearsServed ≥ yearsInEscalao e) && assessmentOK

/-- Minimum years from entry in escalão 1 to reach escalão `n + 1`. -/
def yearsToReach : Nat → Nat
  | 0 => 0
  | n + 1 => yearsToReach n + yearsInEscalao (n + 1)

theorem progression_years_to_reach (n : Nat) (h : 1 ≤ n) : yearsToReach n = 3 * n - 1 := by
  induction n with
  | zero => omega
  | succ k ih =>
    rcases Nat.eq_zero_or_pos k with hk | hk
    · subst hk; rfl
    · simp only [yearsToReach, yearsInEscalao]; rw [ih hk]; split <;> omega

/-! ## Art. 35 — transitional retirement ages (municipal) -/

inductive MunRetCat | chefe | subchefe | bombeiro1 | bombeiro23
  deriving DecidableEq, Repr

/-- Source: DL 106/2002 [decreto] art. 28 n.º 2 (vigor 2019-07-03). Permanent retirement age limits of the
bombeiros municipais (DB marks art. 28 as revoked). -/
def permanentLimit : MunRetCat → Nat
  | .chefe => 60
  | .subchefe => 58
  | .bombeiro1 => 54
  | .bombeiro23 => 50

/-- Source: DL 106/2002 [decreto] art. 35 (vigor 1900-01-01). Transitional retirement ages by year (2002-2005);
`none` once the permanent limit applies. -/
def transitionalLimit : MunRetCat → Nat → Option Nat
  | _, 2002 => some 63
  | .chefe, 2003 => some 60
  | .subchefe, 2003 => some 58
  | .bombeiro1, 2003 => some 58
  | .bombeiro23, 2003 => some 58
  | .bombeiro1, 2004 => some 54
  | .bombeiro23, 2004 => some 54
  | .bombeiro23, 2005 => some 50
  | _, _ => none

/-- Source: DL 106/2002 [decreto] art. 35 (vigor 1900-01-01). Applicable retirement age in a year from 2002 on. -/
def retirementAge (c : MunRetCat) (year : Nat) : Nat := (transitionalLimit c year).getD (permanentLimit c)

theorem transitional_age_ge_permanent (c : MunRetCat) (y : Nat) : retirementAge c y ≥ permanentLimit c := by
  unfold retirementAge transitionalLimit
  split <;> simp [permanentLimit]
  cases c <;> simp

theorem last_phase_meets_permanent :
    transitionalLimit .chefe 2003 = some (permanentLimit .chefe) ∧
    transitionalLimit .subchefe 2003 = some (permanentLimit .subchefe) ∧
    transitionalLimit .bombeiro1 2004 = some (permanentLimit .bombeiro1) ∧
    transitionalLimit .bombeiro23 2005 = some (permanentLimit .bombeiro23) := by decide

/-! ## Art. 37 — qualifications -/

/-- Source: DL 106/2002 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Stricter entry qualifications do not affect
access of officials already in the career. -/
def accessQualificationOK (alreadyInCareer meetsNewQualification : Bool) : Bool :=
  alreadyInCareer || meetsNewQualification

/-- Source: DL 106/2002 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Old qualifications (DL 293/92) accepted for
entry concursos already open or opened within six months of entry into force. -/
def oldQualificationWindowEnd : Date := addMonths entryIntoForce 6

/-- Source: DL 106/2002 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Entry admissibility with the qualifications
of DL 293/92. -/
def oldQualificationAccepted (concursoOpening : Date) : Bool := decide (concursoOpening < oldQualificationWindowEnd)

theorem art37_window_end : oldQualificationWindowEnd = ⟨2002, 11, 1⟩ := by decide

end Law.Acts.DL_106_2002.P007
