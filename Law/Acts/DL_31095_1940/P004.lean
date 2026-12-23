import Law.Common

/-!
# DL 31095/1940 (Código Administrativo), batch 004: personnel rules (Part II), junta geral do distrito (annex)

## Articles formalized (text from `data/dre.sqlite3`)
* Annex 2 (Part II): arts. 607 (start of disciplinary effects), 608 (abandono de lugar), 619 (pessoal maior dos
  serviços especiais), 628 (contract term), 633, 636, 638 (municipal doctor: concurso, groups, tie-break, 20 % bonus),
  645 (municipal vet groups), 655 (recruitment of quadro staff), 657 (48-hour week), 665 and 667 (interim provision).
* Annex (district juntas): arts. 8 (composition, president), 10 (election), 26 and 36 (competence thresholds),
  27 (plano quadrienal), 37 (thresholds in the executive committee's competences), 43 (chefe de secretaria: accounts),
  45 (tesoureiro), 57 (inspector de saúde), 77 (júri, certificate), 81 (hiring, transitory contracts), 83 (receitas).

## Modelling choices and readings
* Money is in escudos (`50.000$00` is `50000`); durations are in months or days as `Nat`; dates use `Law.Date`.
  `addMonths` adds calendar months and clamps the day to the last day of the target month (the text does not say).
* Facts left to judgment (e.g. "a impossibilidade de recrutar", "motivo de presunção de irregularidades") are `Bool` inputs.
* art. 607 "ou": read as notification route when the accused was notified, otherwise the publication route.
* art. 628: "não poderão em caso algum exceder três anos, tàcitamente renováveis por períodos de um ano". Reading A
  (`contractTermOkInitial`): the 3-year ceiling binds the initial term and each tacit renewal adds one year.
  Reading B (`contractTermOkTotal`): the ceiling binds the whole duration including renewals. They differ
  (`contract_readings_differ`).
* art. 638: "atende-se: 1.º ..., 2.º ..., 3.º ..." is read as lexicographic order of criteria. The 20 % bonus is kept
  exact by counting service in hundredths of a month. Bonus only for effective residence in a rural centre de partido
  more than 15 km from the sede do concelho.
* art. 655 § 5 b) "com 65 anos" is read as age at least 65. Art. 655 § 2: paquetes cease at 18; `paqueteMayBeRecruited`
  requires only age at least 14, so recruiting at 18 or more is vacuous (`paquete_recruited_at_18_ceases_at_once`).
* art. 655 § 6: "pensão na totalidade, acrescida de 2/3 do ordenado" is computed in thirds of a cent (exact).
* art. 665: durations are encoded as "may the interim continue" predicates. "Dentro do prazo de um ano a contar do
  que ficou deserto" is 12 calendar months.
* art. 26/36: contracts and works are valued in escudos; "empreitadas" (art. 26 n.º 5) and "obras públicas ... por
  empreitada" (art. 36 n.º 5) are both read as one value-based allocation, and direct administration works above the
  limit are not allocated by either text.
* art. 37: the DB text "2"',25" is read as 2,25 m (225 cm).
* art. 10 § 6: the election day lies from 15 November to 5 December, both included.

## Findings
* Annex, arts. 26 n.º 5 and 36 n.ºs 3 and 5: the junta geral approves the works of value «superior
  a 50.000$00» and the supply contracts «por tempo superior a um ano»; the comissão executiva has
  those «de valor inferior a 50.000$00» and «por tempo inferior a um ano». Neither article mentions
  the exact value, 50.000$00 or one year (`empreitada_gap`, `fornecimento_gap`). It does not follow
  that no organ is competent: the organ of the district is the junta geral (art. 4), and the
  comissão executiva «é delegada da junta geral» (art. 31).
* Annex, arts. 26 n.º 3 and 36 n.º 1 (depends on the reading): art. 26 gives «privativamente» to
  the junta to «Adquirir bens imobiliários para o serviço do distrito», with no value, and art. 36
  gives the comissão executiva the immovables «de valor inferior a 50.000$00». If art. 26 n.º 3 has
  no limit, both have those below 50.000$00 (`acquire_immovables_overlap_if_no_value_limit`). If
  art. 36 n.º 1 is a special rule by value, the junta has only those of 50.000$00 or more, and
  there is no overlap.

## Notes (not findings)
* The annex is historical: the juntas gerais no longer exist. For the Azores, DLR 27/2005/A art. 57
  n.º 2 a) speaks of the «extintas Juntas Gerais dos Distritos Autónomos». For Madeira, Lei 130/1999
  (anexo) art. 152 n.º 2 gives the competences of the Junta Geral «aos órgãos de governo próprio da
  Região».
* `list_matches_elected`, `bonus_needs_distance`, `group3_asymm`, `transitory_max_nine_months`,
  `caucao_first_ge_second`, `interim_over_year_needs_case` and `addMonths_clamps` check the
  encoding.

## Left out
* Pure lists of competences or duties with no condition (arts. 26 other numbers, 36 other numbers, 37 other numbers,
  43 other numbers, art. 10 §§ 4-5 ballot mechanics) are not restated beyond the conditions encoded here.
-/

namespace Law.Acts.DL_31095_1940.P004

open Law

/-- Add `k` calendar months to a date; the day is clamped to the last day of the resulting month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Six months after 31 August 2024 is 28 February 2025: the day is clamped. -/
theorem addMonths_clamps : addMonths ⟨2024, 8, 31⟩ 6 = ⟨2025, 2, 28⟩ := by decide

/-! ## Annex 2, Part II: disciplinary penalties and abandonment -/

/-- Source: DL 31095/1940 [anexo2] art. 607 (vigor 1900-01-01). First day on which a disciplinary penalty produces effects: the day after notification of the accused, or (when no notification) three days after publication in the Diário do Govêrno. -/
def penaltyEffectDay (notified : Option Nat) (published : Option Nat) : Option Nat :=
  match notified with
  | some n => some (n + 1)
  | none => published.map (· + 3)

/-- Source: DL 31095/1940 [anexo2] art. 608 (vigor 1900-01-01). The immediate superior must draw up an "auto de abandono de lugar" when an administrative official stays away five days after expressly declaring the intention to abandon the post, or is absent thirty consecutive working days without justification. -/
def abandonoAutoRequired (declaredIntention : Bool) (daysAbsentAfterDeclaration : Nat)
    (consecutiveUnjustifiedWorkingDays : Nat) : Bool :=
  (declaredIntention && 5 ≤ daysAbsentAfterDeclaration) || 30 ≤ consecutiveUnjustifiedWorkingDays

/-! ## Annex 2, Part II, Title II: staff of the special services, contracts, municipal doctors and vets -/

/-- Posts named in art. 619 § 1. -/
inductive ServicoEspecial where
  | bibliotecario | arquivista | analista | desenhador | topografo | fiscalSanitario | fiscalObras | other
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 619 (vigor 1900-01-01). An official is pessoal maior dos serviços especiais (own quadro in each corpo administrativo) iff the post is one of those listed and he holds at least the 2.º ciclo dos liceus or a special course. -/
def isPessoalMaior (post : ServicoEspecial) (ciclo2Liceu : Bool) (cursoEspecial : Bool) : Bool :=
  post != ServicoEspecial.other && (ciclo2Liceu || cursoEspecial)

/-- Quadros of a corpo administrativo. -/
inductive Quadro where
  | secretariaTesouraria | pessoalMaiorServicosEspeciais | other
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 619 § 2 (vigor 1900-01-01). Carteira officials needed for the special services are seconded from the quadro of secretaria e tesouraria. -/
def carteiraSourceQuadro : Quadro := Quadro.secretariaTesouraria

/-- Source: DL 31095/1940 [anexo2] art. 628 (vigor 1900-01-01). Reading A: the initial term is at most 3 years (36 months); each tacit renewal is one year. -/
def contractTermOkInitial (initialMonths : Nat) : Bool := initialMonths ≤ 36

/-- Source: DL 31095/1940 [anexo2] art. 628 (vigor 1900-01-01). Reading B: initial term plus tacit one-year renewals never exceeds 3 years (36 months). -/
def contractTermOkTotal (initialMonths : Nat) (renewals : Nat) : Bool := initialMonths + 12 * renewals ≤ 36

/-- The two readings of art. 628 differ: a 36-month contract renewed once satisfies A but not B. -/
theorem contract_readings_differ :
    contractTermOkInitial 36 = true ∧ contractTermOkTotal 36 1 = false := by decide

/-- Source: DL 31095/1940 [anexo2] art. 633 (vigor 1900-01-01). A vacancy of médico municipal must be put to an open concurso for thirty days, announced in the Diário do Govêrno and in local newspapers, stating the reason for the vacancy. -/
def concursoMedicoValid (openDays : Nat) (announcedInDG : Bool) (announcedInLocalPapers : Bool)
    (statesVacancyReason : Bool) : Bool :=
  openDays == 30 && announcedInDG && announcedInLocalPapers && statesVacancyReason

/-- Source: DL 31095/1940 [anexo2] art. 636 (vigor 1900-01-01). Group (1, 2 or 3) of a candidate for municipal doctor: group 1 with at least two years as interno nos Hospitais Civis, assistente de clínica das Faculdades, médico do Hospital de Santo António or médico militar; group 2 with service as municipal doctor elsewhere or médico das Casas do Povo; group 3 the rest. -/
def medicoGroup (monthsInGroup1Posts : Nat) (servedMunicipalElsewhere : Bool) (servedCasaDoPovo : Bool) : Nat :=
  if 24 ≤ monthsInGroup1Posts then 1
  else if servedMunicipalElsewhere || servedCasaDoPovo then 2
  else 3

/-- Source: DL 31095/1940 [anexo2] art. 638 § único (vigor 1900-01-01). Counted service of a municipal doctor in hundredths of a month: effective residence time in a rural centre de partido more than 15 km from the sede do concelho counts with a 20 % increase. -/
def countedServiceCentiMonths (totalMonths : Nat) (ruralResidenceMonths : Nat) (isRuralPartido : Bool)
    (distanceKm : Nat) : Nat :=
  totalMonths * 100 + (if isRuralPartido && 15 < distanceKm then min ruralResidenceMonths totalMonths else 0) * 20

/-- The 20 % increase never applies at 15 km or less, or outside a rural centre de partido. -/
theorem bonus_needs_distance (total rural : Nat) (isRural : Bool) (km : Nat)
    (h : km ≤ 15 ∨ isRural = false) :
    countedServiceCentiMonths total rural isRural km = total * 100 := by
  unfold countedServiceCentiMonths
  rcases h with h | h
  · have : ¬ 15 < km := by omega
    simp [this]
  · simp [h]

/-- Source: DL 31095/1940 [anexo2] art. 638 (vigor 1900-01-01). Tie-break in groups 1 and 2: the candidate with more good and effective service (counted as in the § único) goes first. -/
def groups12Better (aCounted bCounted : Nat) : Bool := bCounted < aCounted

/-- Criteria of the 3.º grupo tie-break. -/
structure Group3Record where
  armyContractMonths : Nat
  documentedPracticeMonths : Nat
  diplomaGrade : Nat
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 638 b) (vigor 1900-01-01). In the 3.º grupo, `a` goes before `b` when (lexicographically) he has more service as civil contracted doctor in the army, then more documented clinical practice, then a better university diploma grade. -/
def group3Better (a b : Group3Record) : Bool :=
  b.armyContractMonths < a.armyContractMonths ||
  (a.armyContractMonths == b.armyContractMonths &&
    (b.documentedPracticeMonths < a.documentedPracticeMonths ||
     (a.documentedPracticeMonths == b.documentedPracticeMonths && b.diplomaGrade < a.diplomaGrade)))

/-- The 3.º grupo order is asymmetric: at most one of two candidates can go before the other. -/
theorem group3_asymm (a b : Group3Record) (h : group3Better a b = true) : group3Better b a = false := by
  unfold group3Better at *
  simp at *
  omega

/-- Source: DL 31095/1940 [anexo2] art. 645 (vigor 1900-01-01). Group of a candidate for municipal veterinary: group 1 with at least one year (12 months) as official of the Direcção Geral dos Serviços Pecuários, military vet, slaughterhouse inspector or municipal vet elsewhere; group 2 the rest. -/
def vetGroup (monthsInListedPosts : Nat) : Nat := if 12 ≤ monthsInListedPosts then 1 else 2

/-! ## Annex 2, Part II, Title III: recruitment and working time of the quadros -/

/-- Source: DL 31095/1940 [anexo2] art. 655 § 1 (vigor 1970-01-01). A candidate must prove the requirements (n.os 1 to 6 and 8 of the recruitment article), except as to age for those already assalariados of the quadros who entered with less than 35 years. -/
def candidateEligible (otherRequirementsProved : Bool) (ageRequirementMet : Bool)
    (alreadyAssalariado : Bool) (ageAtEntry : Nat) : Bool :=
  otherRequirementsProved && (ageRequirementMet || (alreadyAssalariado && ageAtEntry < 35))

/-- Source: DL 31095/1940 [anexo2] art. 655 § 2 (vigor 1970-01-01). Paquetes are recruited among males aged at least 14. -/
def paqueteMayBeRecruited (male : Bool) (age : Nat) : Bool := male && 14 ≤ age

/-- Source: DL 31095/1940 [anexo2] art. 655 § 2 (vigor 1970-01-01). Paquetes must cease functions on completing 18 years. -/
def paqueteMustCease (age : Nat) : Bool := 18 ≤ age

/-- Recruiting a paquete aged 18 or more is allowed by the recruitment rule but he would have to cease at once. -/
theorem paquete_recruited_at_18_ceases_at_once (age : Nat) (h : 18 ≤ age) :
    paqueteMayBeRecruited true age = true ∧ paqueteMustCease age = true := by
  simp [paqueteMayBeRecruited, paqueteMustCease]
  omega

/-- Minimum qualification demanded to contract. -/
inductive Habilitacao where
  | escolaridadeObrigatoria   -- compulsory schooling for the person's age
  | ciclo2OuEquiparadoOuCursoEspecial
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 655 § 3 (vigor 1970-01-01). Minimum qualification to contract: compulsory schooling by age, unless the monthly pay of the post makes the 2.º ciclo do ensino liceal (or equivalent, or a special course) exigible. -/
def minimumHabilitacao (payRequiresCiclo2 : Bool) : Habilitacao :=
  if payRequiresCiclo2 then Habilitacao.ciclo2OuEquiparadoOuCursoEspecial else Habilitacao.escolaridadeObrigatoria

/-- Source: DL 31095/1940 [anexo2] art. 655 § 4 (vigor 1970-01-01). When it is impossible to recruit staff with the second-part qualification (2.º ciclo), the post may go to persons who show aptitude by practical tests. -/
def mayAppointByPracticalTests (payRequiresCiclo2 : Bool) (impossibleToRecruit : Bool) (passedPracticalTests : Bool) : Bool :=
  payRequiresCiclo2 && impossibleToRecruit && passedPracticalTests

/-- Facts about a candidate for porteiro or contínuo. -/
structure PorteiroCandidate where
  physicalDiminution : Bool
  diminutionBlocksFunction : Bool
  ownServicesDriver : Bool
  age : Nat
  lacksFacultiesForOffice : Bool
  retiredOrReserveOfListedForces : Bool
  activeOfListedForces : Bool

/-- Source: DL 31095/1940 [anexo2] art. 655 § 5 (vigor 1970-01-01). Recruitment for porteiro and contínuo should, as far as possible, favour: a) physically diminished (not blocking the function); b) the services' own drivers aged 65 or, if younger, deprived of the faculties for the post; c) retired or reserve praças/agents of the listed forces under 62; d) active praças/agents of those forces over 50. -/
def porteiroPreferred (c : PorteiroCandidate) : Bool :=
  (c.physicalDiminution && !c.diminutionBlocksFunction) ||
  (c.ownServicesDriver && (65 ≤ c.age || c.lacksFacultiesForOffice)) ||
  (c.retiredOrReserveOfListedForces && c.age < 62) ||
  (c.activeOfListedForces && 50 < c.age)

/-- Source: DL 31095/1940 [anexo2] art. 655 § 6 (vigor 1970-01-01). In the case of § 5 c) Government authorisation is dispensed and the retired keep the whole pension plus 2/3 of the salary of the post; result in thirds of a cent (3 × pension + 2 × salary). -/
def retiredTotalThirdsOfCent (pension salary : Cents) : Int := 3 * pension + 2 * salary

/-- Source: DL 31095/1940 [anexo2] art. 655 § 6 (vigor 1970-01-01). Government authorisation is dispensed exactly in the case of § 5 c). -/
def governmentAuthorisationNeeded (caseIsPara5c : Bool) : Bool := !caseIsPara5c

/-- Source: DL 31095/1940 [anexo2] art. 657 (vigor 1970-01-01). Menor, specialised and worker staff owes forty-eight hours of normal service per week, rest and meal intervals not counting; militarised staff has a special schedule (none stated, hence `none`). -/
def weeklyServiceHours (militarised : Bool) : Option Nat := if militarised then none else some 48

/-- Source: DL 31095/1940 [anexo2] art. 657 §§ 1 and 2 (vigor 1970-01-01). Counted hours are presence minus rest intervals; hours beyond the 48 that were duly authorised are overtime, paid separately. -/
def overtimeHours (presenceHours restHours : Nat) (authorised : Bool) : Nat :=
  if authorised then (presenceHours - restHours) - 48 else 0

/-! ## Annex 2, Part II, Title IV: interim provision -/

/-- Cases of art. 665 in which interim provision is allowed. -/
inductive InterimCase where
  | titularRequisitado | titularTuberculose | demitidoRecursoPendente | concursoDeserto
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 665 § 1 (vigor 1900-01-01). Whether the interim may still run: a) and b) while the titular is impeded; c) until the contentious appeal decision becomes final; d) until the post is filled in a new concurso. -/
def interimMayContinue (c : InterimCase) (impedimentOngoing recursoFinal postFilled : Bool) : Bool :=
  match c with
  | .titularRequisitado | .titularTuberculose => impedimentOngoing
  | .demitidoRecursoPendente => !recursoFinal
  | .concursoDeserto => !postFilled

/-- Source: DL 31095/1940 [anexo2] art. 665 § 1 (vigor 1900-01-01). The new concurso after a deserted one must be opened within one year (12 calendar months) of the deserted one. -/
def newConcursoOnTime (deserted opened : Date) : Bool := opened ≤ addMonths deserted 12

/-- Source: DL 31095/1940 [anexo2] art. 665 § 2 (vigor 1900-01-01). The Minister do Interior may convert into definitive the interim provision of a licenciado em Direito after five years (60 months) of good and effective service, if appointed under the conditions of the corpo of the recruitment article. -/
def mayConvertToDefinitive (licenciadoDireito : Bool) (monthsGoodService : Nat) (appointedPerCorpo : Bool) : Bool :=
  licenciadoDireito && 60 ≤ monthsGoodService && appointedPerCorpo

/-- Source: DL 31095/1940 [anexo2] art. 665 § 2 (vigor 1900-01-01). Interim provision to posts of the quadro geral is made by the Minister do Interior (on proposal of the interested corpos when the post concerns them). -/
def interimAppointerIsMinistroInterior : Bool := true

/-- Source: DL 31095/1940 [anexo2] art. 667 (vigor 1900-01-01). Interim provision may last more than a year (12 months) only in the cases of art. 665. -/
def interimDurationAllowed (months : Nat) (case : Option InterimCase) : Bool := months ≤ 12 || case.isSome

theorem interim_over_year_needs_case (m : Nat) (h : 12 < m) :
    interimDurationAllowed m none = false := by
  simp [interimDurationAllowed]
  omega

/-! ## Annex: junta geral do distrito -/

/-- Source: DL 31095/1940 [anexo] art. 8 (vigor 1900-01-01). Number of procuradores of the junta geral: seven (three natos, four elected); an outside president (art. 8 § 2) is added to that number. -/
def juntaSize (presidentIsOutsider : Bool) : Nat := 7 + (if presidentIsOutsider then 1 else 0)

/-- Elected procuradores of the junta geral (art. 8). -/
def electedProcuradores : Nat := 4

/-- Source: DL 31095/1940 [anexo] art. 8 § 1 (vigor 1900-01-01). The president (appointed for four years by the governador) is an elected procurador; exceptionally a person outside the body with extraordinary merits in State service. -/
def presidentAppointable (isElectedProcurador : Bool) (extraordinaryMerit : Bool) : Bool :=
  isElectedProcurador || extraordinaryMerit

/-- Who acts as president. -/
inductive Acting where
  | president | substitute | oldestProcurador
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo] art. 8 § 4 (vigor 1900-01-01). In absence or impediment the president is replaced by the substitute president, and if both are absent the oldest procurador acts. -/
def actingPresident (presidentAvailable substituteAvailable : Bool) : Acting :=
  if presidentAvailable then .president else if substituteAvailable then .substitute else .oldestProcurador

/-- Source: DL 31095/1940 [anexo] art. 10 § 1 (vigor 1900-01-01). Each list has four names for effective procuradores and four for substitutes. -/
def electionListValid (effective substitutes : Nat) : Bool := effective == 4 && substitutes == 4

/-- The number of effective names per list is the number of elected seats (art. 8). -/
theorem list_matches_elected (e s : Nat) (h : electionListValid e s = true) : e = electedProcuradores := by
  simp [electionListValid, electedProcuradores] at *
  omega

/-- Source: DL 31095/1940 [anexo] art. 10 § 3 (vigor 1900-01-01). The list of organisms with the right to vote is published in local newspapers and posted for at least fifteen days. -/
def organismListPublicationOk (daysPosted : Nat) : Bool := 15 ≤ daysPosted

/-- Source: DL 31095/1940 [anexo] art. 10 § 4 (vigor 1900-01-01). Câmaras and organisms with seat outside the island of the district seat may vote by correspondence. -/
def mayVoteByPost (seatOutsideDistrictIsland : Bool) : Bool := seatOutsideDistrictIsland

/-- Source: DL 31095/1940 [anexo] art. 10 § 6 (vigor 1900-01-01). The election day is designated by the governador between 15 November and 5 December. -/
def electionDayOk (month day : Nat) : Bool :=
  (month == 11 && 15 ≤ day && day ≤ 30) || (month == 12 && 1 ≤ day && day ≤ 5)

/-- Source: DL 31095/1940 [anexo] art. 26 n.º 5 (vigor 1900-01-01). The junta geral approves works contracts of value above 50.000$00 and supply contracts for more than a year. -/
def juntaApprovesEmpreitada (valueEscudos : Nat) : Bool := 50000 < valueEscudos

/-- Source: DL 31095/1940 [anexo] art. 26 n.º 5 (vigor 1900-01-01). Supply contracts for a period longer than one year (12 months) are approved by the junta geral. -/
def juntaApprovesFornecimento (months : Nat) : Bool := 12 < months

/-- Source: DL 31095/1940 [anexo] art. 36 n.º 5 (vigor 1900-01-01). The comissão executiva carries out public works (direct administration, empreitada or concession) of value below 50.000$00. -/
def ceMayDoWorks (valueEscudos : Nat) : Bool := valueEscudos < 50000

/-- Source: DL 31095/1940 [anexo] art. 36 n.º 3 (vigor 1900-01-01). The comissão executiva contracts the supplies for services and works when for a period shorter than one year (12 months). -/
def ceMayContractSupply (months : Nat) : Bool := months < 12

/-- Source: DL 31095/1940 [anexo] art. 26 n.º 3 (vigor 1900-01-01). The junta geral (privately) acquires immovables for the district service; no value limit is stated. -/
def juntaMayAcquireImmovable (_valueEscudos : Nat) : Bool := true

/-- Source: DL 31095/1940 [anexo] art. 36 n.º 1 (vigor 1900-01-01). The comissão executiva acquires movables and immovables of value below 50.000$00. -/
def ceMayAcquireImmovable (valueEscudos : Nat) : Bool := valueEscudos < 50000

/-- Source: DL 31095/1940 [anexo] art. 36 n.º 6 (vigor 1900-01-01). The comissão executiva may confess, desist or settle in lawsuits only when no right of a third party is offended. -/
def ceMayConfessDesistSettle (offendsThirdParty : Bool) : Bool := !offendsThirdParty

/-- Source: DL 31095/1940 [anexo] art. 26 § único (vigor 1900-01-01). A loan deliberation of the junta becomes executory only with the approval of the Minister of Finance. -/
def loanExecutory (juntaResolved ministerOfFinanceApproved : Bool) : Bool := juntaResolved && ministerOfFinanceApproved

/-- **Finding.** A works contract of exactly 50.000$00 is mentioned neither in art. 26 n.º 5
(«superior a») nor in art. 36 n.º 5 («inferior a»). -/
theorem empreitada_gap (v : Nat) :
    (juntaApprovesEmpreitada v = false ∧ ceMayDoWorks v = false) ↔ v = 50000 := by
  simp [juntaApprovesEmpreitada, ceMayDoWorks]
  omega

/-- **Finding.** A supply contract of exactly one year is mentioned neither in art. 26 n.º 5
(«superior a um ano») nor in art. 36 n.º 3 («inferior a um ano»). -/
theorem fornecimento_gap (m : Nat) :
    (juntaApprovesFornecimento m = false ∧ ceMayContractSupply m = false) ↔ m = 12 := by
  simp [juntaApprovesFornecimento, ceMayContractSupply]
  omega

/-- **Finding, depends on the reading.** If art. 26 n.º 3 has no value limit, both the junta
(«privativamente») and the comissão executiva acquire immovables below 50.000$00. If art. 36 n.º 1
is a special rule by value, they do not overlap. -/
theorem acquire_immovables_overlap_if_no_value_limit (v : Nat) (h : v < 50000) :
    juntaMayAcquireImmovable v = true ∧ ceMayAcquireImmovable v = true := by
  simp [juntaMayAcquireImmovable, ceMayAcquireImmovable]
  omega

/-- State of a plano quadrienal. -/
inductive PlanStatus where
  | none | provisional | definitive
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo] art. 27 (vigor 1900-01-01). The plano quadrienal is drawn up in an extraordinary session convened within six months after the election; the session date is on time iff it is not after the election date plus six calendar months. -/
def planSessionOnTime (election session : Date) : Bool := session ≤ addMonths election 6

/-- Source: DL 31095/1940 [anexo] art. 27 § 2 (vigor 1900-01-01). The third part of the plan has one chapter per special service of the district. -/
def planThirdPartChapters (specialServices : Nat) : Nat := specialServices

/-- Source: DL 31095/1940 [anexo] art. 27 §§ 3 and 4 (vigor 1900-01-01). The plan approved by the junta is provisionally in force until the Council of Ministers decides; once approved there it is definitive and may be changed only by the same process. -/
def planStatus (approvedByJunta : Bool) (councilApproved : Bool) : PlanStatus :=
  if councilApproved then .definitive else if approvedByJunta then .provisional else .none

/-- Source: DL 31095/1940 [anexo] art. 27 § 5 (vigor 1900-01-01). Initiatives or works that contradict the plan or are not foreseen in it are barred unless extraordinary circumstances demand urgent measures; otherwise the procuradores are personally and jointly liable. -/
def initiativeAllowed (foreseenInPlan : Bool) (extraordinaryUrgency : Bool) : Bool := foreseenInPlan || extraordinaryUrgency

/-- Source: DL 31095/1940 [anexo] art. 27 § 5 (vigor 1900-01-01). Personal and joint liability of the procuradores arises exactly when an initiative is not allowed. -/
def procuradoresLiable (foreseenInPlan : Bool) (extraordinaryUrgency : Bool) : Bool :=
  !initiativeAllowed foreseenInPlan extraordinaryUrgency

/-- Source: DL 31095/1940 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Demolition, improvement or eviction of buildings by the roadside may be ordered after a vistoria when they threaten ruin or endanger public health. -/
def mayOrderDemolition (afterVistoria : Bool) (threatensRuin : Bool) (endangersHealth : Bool) : Bool :=
  afterVistoria && (threatensRuin || endangersHealth)

/-- Source: DL 31095/1940 [anexo] art. 37 n.º 6 (vigor 1900-01-01). Alvará for unhealthy, noisy, dangerous or toxic industries not within the câmaras: only when the vistoria results are unanimously favourable and there was no complaint, or complaints were withdrawn. -/
def mayGrantIndustryAlvara (notForCamaras unanimousFavourable noComplaints complaintsWithdrawn : Bool) : Bool :=
  notForCamaras && unanimousFavourable && (noComplaints || complaintsWithdrawn)

/-- Source: DL 31095/1940 [anexo] art. 37 n.º 8 (vigor 1900-01-01). Precarious and revocable licences of industrial use of hydraulic energy are within the committee only up to 10 C. V. -/
def hydraulicLicenceWithinCE (cv : Nat) : Bool := cv ≤ 10

/-- Source: DL 31095/1940 [anexo] art. 37 n.º 9 (vigor 1900-01-01). Precarious and revocable licences for irrigation from public waters, on land not bordering the watercourse, are within the committee only up to 50 hectares irrigated. -/
def irrigationLicenceWithinCE (hectares : Nat) (bordersWatercourse : Bool) : Bool := hectares ≤ 50 && !bordersWatercourse

/-- Source: DL 31095/1940 [anexo] art. 37 n.º 15 (vigor 1900-01-01). Circulation of heavy vehicles wider than 2,25 m (225 cm, DB text garbled) on district roads is authorised only with the favourable opinion of the director das obras públicas; narrower vehicles need no such authorisation. -/
def wideVehicleCirculationAuthorised (widthCm : Nat) (directorFavourable : Bool) : Bool :=
  widthCm ≤ 225 || directorFavourable

/-- Source: DL 31095/1940 [anexo] art. 37 § único (vigor 1900-01-01). The listed concessions and declarations still depend on Government approval, not on the committee. -/
def governmentApprovalReserved (isListedException : Bool) : Bool := isListedException

/-- Source: DL 31095/1940 [anexo] art. 43 n.º 14 (vigor 1900-01-01). Annual accounts of gerência are organised by 1 April of each year. -/
def annualAccountsOnTime (year : Nat) (done : Date) : Bool := done ≤ ⟨year, 4, 1⟩

/-- Source: DL 31095/1940 [anexo] art. 43 n.º 14 (vigor 1900-01-01). When the executive committee is totally renewed or a member is replaced for presumed or established irregularities, the accounts are organised within thirty days of that date. -/
def changeAccountsOnTime (changeDate done : Date) : Bool := done ≤ changeDate.addDays 30

/-- Source: DL 31095/1940 [anexo] art. 43 § único (vigor 1900-01-01). Accounts made because of a change of responsible officials in the course of a gerência are sent for judgment only together with the final accounts of that gerência. -/
def mayBeSentForJudgment (isChangeAccount : Bool) (finalAccountsSent : Bool) : Bool :=
  !isChangeAccount || finalAccountsSent

/-- Recipients of the summary of the executive committee's resolutions. -/
inductive SummaryRecipient where
  | localNewspapers | districtBulletin | allProcuradores | ministerioPublicoAuditoria
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo] art. 43 n.º 17 (vigor 1900-01-01). The summary goes to the local newspapers and to the district bulletin when one exists; when there is no bulletin it must also be sent to all procuradores and to the Ministério Público agent of the competent auditoria. -/
def summaryRecipients (hasBulletin : Bool) : List SummaryRecipient :=
  if hasBulletin then [.localNewspapers, .districtBulletin]
  else [.localNewspapers, .allProcuradores, .ministerioPublicoAuditoria]

/-- Source: DL 31095/1940 [anexo] art. 43 n.º 15 (vigor 1900-01-01). The chefe de secretaria may delegate the visa of expenditure documents only to the head of the accounting section, when there is one. -/
def mayDelegateVisa (hasAccountingSectionHead : Bool) : Bool := hasAccountingSectionHead

/-- Source: DL 31095/1940 [anexo] art. 45 § 1 (vigor 1900-01-01). In districts of small revenue the Fazenda Pública treasurer of the sede concelho may act as treasurer for a monthly gratification of 300$00; result in escudos, `none` when the arrangement is unavailable. -/
def treasurerGratification (smallRevenueDistrict : Bool) : Option Nat := if smallRevenueDistrict then some 300 else none

/-- Source: DL 31095/1940 [anexo] art. 45 § 2 (vigor 1900-01-01). The caução of the private treasurers: 25.000$00 in districts of 1.ª ordem and 15.000$00 in those of 2.ª ordem (no figure for other orders). -/
def treasurerCaucao (order : Nat) : Option Nat :=
  if order == 1 then some 25000 else if order == 2 then some 15000 else none

theorem caucao_first_ge_second : ∀ a b, treasurerCaucao 1 = some a → treasurerCaucao 2 = some b → b ≤ a := by
  intro a b ha hb
  simp [treasurerCaucao] at ha hb
  omega

/-- Source: DL 31095/1940 [anexo] art. 45 § 3 (vigor 1900-01-01). The balance carried over normally from one day to the next in the treasury account may not exceed the treasurer's caução. -/
def balanceCarriedOk (balance caucao : Nat) : Bool := balance ≤ caucao

/-- Source: DL 31095/1940 [anexo] art. 45 § 5 (vigor 1900-01-01). In concelhos outside the island of the district seat, payments and receipts for the junta are made by the Fazenda Pública treasurers. -/
def paymentsByFazendaTreasurer (concelhoOutsideSeatIsland : Bool) : Bool := concelhoOutsideSeatIsland

/-- Source: DL 31095/1940 [anexo] art. 57 (vigor 1900-01-01). The post of inspector de saúde goes to a doctor qualified by the concurso for inspectors of agglomerations above 10.000 inhabitants, or with the course of sanitary medicine and at least five years (60 months) as delegado or guarda-mor de saúde. -/
def inspectorSaudeEligible (isDoctor hasConcurso10k hasCursoMedicinaSanitaria : Bool) (monthsAsDelegado : Nat) : Bool :=
  isDoctor && (hasConcurso10k || (hasCursoMedicinaSanitaria && 60 ≤ monthsAsDelegado))

/-- Source: DL 31095/1940 [anexo] art. 57 § 1 (vigor 1900-01-01). Candidates holding the public-proof concurso for inspectors of agglomerations above 10.000 inhabitants are preferred over those without it. -/
def inspectorPreferred (aHasConcurso bHasConcurso : Bool) : Bool := aHasConcurso && !bHasConcurso

/-- Source: DL 31095/1940 [anexo] art. 57 § 2 (vigor 1900-01-01). The inspector is replaced by the adjunto, when there is one, otherwise by the delegado de saúde of the concelho of the district seat. -/
def inspectorSubstituteIsAdjunto (hasAdjunto : Bool) : Bool := hasAdjunto

/-- Source: DL 31095/1940 [anexo] art. 57 § 3 (vigor 1900-01-01). The inspector who intervenes as a doctor in acts subject to his sanitary authority (e.g. certificates to be presented in the inspection) is liable to dismissal. -/
def inspectorDismissable (actsAsDoctorInOwnAuthorityActs : Bool) : Bool := actsAsDoctorInOwnAuthorityActs

/-- Source: DL 31095/1940 [anexo] art. 77 § 1 (vigor 1900-01-01). The jury of concursos for carteira staff is the president of the comissão executiva, the secretary of the governo civil and the chefe da secretaria. -/
def juryMembersCount : Nat := 3

/-- Source: DL 31095/1940 [anexo] art. 77 § 2 (vigor 1900-01-01). In the autonomous districts the criminal and police record certificate may be presented up to two months after the end of the concurso or of the appointment. -/
def criminalRecordOnTime (autonomousDistrict : Bool) (closing delivered : Date) : Bool :=
  autonomousDistrict && delivered ≤ addMonths closing 2

/-- Source: DL 31095/1940 [anexo] art. 81 (vigor 1900-01-01). Permanent staff may be hired only to fill vacancies of posts in the quadros approved by law. -/
def mayHirePermanent (fillsVacancyOfApprovedPost : Bool) : Bool := fillsVacancyOfApprovedPost

/-- Source: DL 31095/1940 [anexo] art. 81 § 1 (vigor 1900-01-01). Contracts for transitory services last at most six months, renewable only for three more, and fix a global remuneration, of which at least half is paid only after completion (`2 * prepaid <= total`). -/
def transitoryContractOk (initialMonths renewalMonths : Nat) (total prepaid : Cents) : Bool :=
  initialMonths ≤ 6 && renewalMonths ≤ 3 && 2 * prepaid ≤ total

theorem transitory_max_nine_months (i r : Nat) (t p : Cents) (h : transitoryContractOk i r t p = true) :
    i + r ≤ 9 := by
  simp [transitoryContractOk] at h
  omega

/-- Categories that may be assalariados. -/
inductive Assalariado where
  | apontador | serventuarioPessoalMenor | cantoneiro | operario | trabalhador | other
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo] art. 81 § 2 (vigor 1900-01-01). Only the listed categories may be assalariados; those not filling a vacancy in the quadros serve only while the works for which they were called last. -/
def assalariadoAllowed (c : Assalariado) : Bool := c != Assalariado.other

/-- Source: DL 31095/1940 [anexo] art. 81 § 2 (vigor 1900-01-01). A non-quadro assalariado may serve only while the works lasts. -/
def assalariadoMayServe (fillsQuadroVacancy : Bool) (worksOngoing : Bool) : Bool := fillsQuadroVacancy || worksOngoing

/-- Ordinary revenue heads of the autonomous districts (art. 83, items 1.º to 14.º). -/
inductive Receita where
  | predial | industrial | profissional | aplicacaoCapitais | adicionalAte20 | transito | camionagem
  | jurosMora | adicionaisDiretas | bensProprios | taxas | multasPosturas | creditosVincendos | outros
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo] art. 83 (vigor 1900-01-01). Ordinary revenue of the autonomous districts; the additional on the first four taxes may not exceed 20 % of their collecta. -/
def additionalWithinCap (additional collecta : Cents) : Bool := additional * 100000 ≤ scaled collecta 20000

end Law.Acts.DL_31095_1940.P004
