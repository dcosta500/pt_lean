import Law.Common

/-!
# Varios batch 1791: DLR 17/2009/A arts. 12, 16, anexo IV art. 6, Lei 47/2020 (anexo) arts. 8, 9, 11, 17, 19, 21,
# Lei 51/2018 art. 9, DLR 28/2006/M (anexo) arts. 4, 30, 49, 50, 55, DL 18/2010 arts. 4, 6, 10, 11-A, 11-B, 13, 18

## Articles formalized
* DLR 17/2009/A art. 12 (temporary afectação: up to one year, extendable, indeterminate for bodies that cannot hire
  indefinitely; intercarreiras afectação starts temporary; conditions to become definitive), art. 16 (cedência de
  interesse público: agreement, disciplinary power, lapse, 30-day notice, one-year cooling-off, one-year renewable
  term, cap of 4/2 paid workers), anexo IV art. 6 (180-day term for the staff tables).
* Lei 47/2020 anexo art. 8 (corrections within three years of the end of the filing deadline), art. 9 (10-year record
  retention from 31 December), art. 11 (who may opt for the EU regime, lock-in for three calendar years), art. 17
  (15 days to report changes), art. 19 (scope: imported goods ≤ 150 €, no excise goods), art. 21 (who may opt for the
  import regime, one intermediary at a time, lock-in).
* Lei 51/2018 art. 9 (CIMI art. 11 n.º 2 b) and normal rate from 2020, exemption on cession, 20-day inscription term).
* DLR 28/2006/M anexo art. 4 (recruitment of intermediate managers: 7th position and 25 years, 4th position and
  20 years), art. 30 (deslocação: one year at most when by convenience; ajudas de custo only then), art. 49 (cap of
  the FET-M supplement: director-regional percentage minus 0, 7 or 12 points), art. 50 (payment requirements and the
  dispatch override), art. 55 (requirements for counting fixed-term service as estágio).
* DL 18/2010 art. 4 (eligibility: age 30/35, licenciatura, job-seeker situations), art. 6 n.ºs 3, 5 (10 % deferred
  distribution, 5 % disability quota), art. 10 (three months after the portaria), art. 11-A (suspension up to two or
  six months, counted in the 12 months), art. 11-B (caducidade by absences, 30-day notice, indemnity for the days
  missing), art. 13 (12 months, not extendable), art. 18 (14-valores threshold, two-year window, 180-day probation,
  1 % fee exemption).

## Modelling choices and readings
* Days are `Nat`; "N dias a contar de" a date does not count that date (last day = date + N). "N anos/meses a contar
  de" ends on the same calendar day N years/months later (clamped to the month's last day).
* Grades are tenths of a valor (14 valores = 140, 9,5 valores = 95). Rates are `Rate` (milli-percent); percentage
  "pontos" in DLR 28/2006/M art. 49 are percentage points, i.e. 7 points = 7000.
* Triggers the text does not date (DLR 17/2009/A anexo IV art. 6, Lei 51/2018 art. 9 n.º 4, the publication of the
  portaria in DL 18/2010 art. 10) are parameters.
* DLR 28/2006/M art. 49: the base remuneration of each group (remuneração base, 1.º escalão, escala do cargo) is an
  input; a negative cap (director-regional percentage below 12 points) is clamped to 0, which the text does not say.
* DLR 28/2006/M art. 50 n.º 1 b): mentions are ranked 0 = máxima, 1 = imediatamente inferior, 2 = the next one.
  Subalínea ii) «menções imediatamente inferiores às referidas na subalínea anterior» is read as rank 2. Two
  readings of the link between i) and ii) are encoded (see Findings).
* DL 18/2010 art. 4 n.º 2 is read as the test for n.º 1 a) («considera-se que preenche»), with an extra input for
  a job-seeker status otherwise established. «10 dias interpolados» (art. 11-B n.º 2 c)) is read as 10 days of
  unjustified absence in total. Art. 18 n.º 7 «1 %» is read as a cap (exempted × 100 ≤ trainees of the area).
* DLR 28/2006/M art. 55 n.º 1: «até à publicação do Decreto Regulamentar Regional n.º 29-A/2005/M, de 31 de Agosto»
  is read with 2005-08-31 as the cut-off date (inclusive).

## Findings
* DLR 28/2006/M [anexo] art. 50 n.º 1 b): «Tenham obtido: i) A menção máxima ou a imediatamente inferior a ela [...];
  ii) No ano a que respeita o acréscimo de produtividade e nos dois anos sucessivamente anteriores, menções
  imediatamente inferiores às referidas na subalínea anterior». No «ou» joins i) and ii), and n.º 1 requires the
  conditions «cumulativamente». Read cumulatively, i) asks for rank ≤ 1 in the reference year
  and ii), read narrowly as the mention just below the two of i), for rank 2 in that same year,
  so b) can never be met and no worker can receive the supplement under n.º 1
  (`fet_cumulative_reading_unsatisfiable`); read alternatively, top-rated workers qualify
  (`fet_readings_differ`). Even with ii) read as «rank 1 or 2», the cumulative reading excludes the worker with the
  maximum mention (`fet_cumulative_wide_excludes_top`). Depends on reading i) and ii) as cumulative; the evident
  intent is alternative.

## Notes (not findings)
* DLR 28/2006/M art. 4: the DB text of n.º 2 ends with a stray closing quote and n.º 3 (effects of DLR 4/2021/M
  art. 41 n.º 4 from 2024) is text of the amending decree, not of art. 4: a DB artefact, left out.
* DLR 28/2006/M art. 49 n.º 1 repeats art. 34 n.º 2 and saves «o disposto no n.º 5 do artigo anterior», but art. 48
  n.º 5 is revoked (read in this session): a dangling but harmless reference. Art. 49 n.º 2 c) (chefes de secção)
  omits «1.º escalão», unlike b) and d); the base is an input.
* DL 18/2010 art. 4 n.º 2 b) (≤ 12 months of any work) is subsumed by d) (≤ 36 months in the own area) whenever
  own-area work is part of all work (`dl18_b_subsumed_by_d`): redundant, harmless.
* DL 18/2010 art. 18 n.º 6 shortens the 240-day probation of Lei 59/2008 anexo art. 76 n.º 1 c) (read in this
  session) to 180 days (`dl18_probation_shortened_by_60`). The DB marks Lei 59/2008 as revoked; the cross-reference is
  to the law in force when DL 18/2010 was enacted.
* DL 18/2010 art. 11-A n.º 2: suspensions eat into the fixed 12 months (art. 13, not extendable): one maximal
  suspension of each kind leaves 4 months of actual training (`dl18_two_max_suspensions_leave_four_months`).
* Lei 51/2018 art. 8 (municipal VAT share 2020-2021) and DLR 28/2006/M art. 57 (2005 transitional financing) are
  spent and triaged `superseded`.

## Left out
DLR 17/2009/A art. 12 n.º 5 (option for the same modality), art. 16 n.ºs 3, 5, 6, 10, 11, 14 (status during the
cedência, social protection financing); Lei 47/2020 art. 8 n.ºs 1, 3, 4 and art. 9 n.ºs 1, 2, 4, 5 (content of the
return and records); Lei 51/2018 art. 9 n.º 1 first part (2019 procedure); DLR 28/2006/M art. 50 n.ºs 2, 3 beyond
an input; DL 18/2010 art. 6 n.ºs 1, 2, 4 (portaria competence), art. 18 n.ºs 1, 2.
-/

namespace Law.Acts.Varios.P1791

open Law

/-! ## Helpers -/

/-- The same calendar day `k` years later (29 February maps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- The same calendar day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DLR 17/2009/A art. 12 -/

/-- Source: DLR 17/2009/A [decreto] art. 12 n.º 2 (vigor 1900-01-01). Maximum term of a temporary afectação, in
months: one year (extendable), or indeterminate (`none`) for a body that cannot hire indefinitely. -/
def temporaryAfectacaoMaxMonths (bodyCannotHireIndefinitely : Bool) : Option Nat :=
  if bodyCannotHireIndefinitely then none else some 12

/-- Source: DLR 17/2009/A [decreto] art. 12 n.º 2 (vigor 1900-01-01). A temporary afectação begun on `start` is still
within its term on `today`: always for bodies that cannot hire indefinitely; otherwise up to one year, unless
extended («com possibilidade de prorrogação»). -/
def temporaryAfectacaoWithinTerm (bodyCannotHireIndefinitely extended : Bool) (start today : Date) : Bool :=
  match temporaryAfectacaoMaxMonths bodyCannotHireIndefinitely with
  | none => true
  | some m => extended || decide (today ≤ addMonths start m)

/-- Source: DLR 17/2009/A [decreto] art. 12 n.º 3 (vigor 1900-01-01). An afectação between careers or categories, or
between modalities of the employment relationship, always starts as temporary. -/
def mustStartTemporary (interCareerOrCategory betweenModalities : Bool) : Bool :=
  interCareerOrCategory || betweenModalities

/-- Source: DLR 17/2009/A [decreto] art. 12 n.º 3 a) to d) (vigor 1900-01-01). A temporary intercarreiras afectação may
become definitive: prior opinion of the regional member for Public Administration, and cumulatively the worker's
agreement, a vacancy in the island staff table, a duration at least the probation period of the target career (in
days), and the special recruitment requirements. -/
def mayBecomeDefinitive (priorOpinion workerAgrees vacancy : Bool) (daysElapsed probationDays : Nat)
    (specialRequirementsMet : Bool) : Bool :=
  priorOpinion && workerAgrees && vacancy && decide (probationDays ≤ daysElapsed) && specialRequirementsMet

/-- Without the worker's agreement an afectação never becomes definitive. -/
theorem definitive_needs_worker (p v : Bool) (d q : Nat) (s : Bool) :
    mayBecomeDefinitive p false v d q s = false := by
  simp [mayBecomeDefinitive]

/-! ## DLR 17/2009/A art. 16 -/

/-- Source: DLR 17/2009/A [decreto] art. 16 n.º 2 (vigor 1900-01-01). The cedência agreement needs the written
consent of the service, of the regional members (sector, finance, Public Administration), of the entity and of the
worker. -/
def cedenciaAgreementValid (service sectorMember financeMember publicAdminMember entity worker : Bool) : Bool :=
  service && sectorMember && financeMember && publicAdminMember && entity && worker

/-- Source: DLR 17/2009/A [decreto] art. 16 n.º 4 (vigor 1900-01-01). Disciplinary power lies with the cessionary
entity, except for expulsive penalties. -/
def cessionaryHasDisciplinaryPower (expulsivePenalty : Bool) : Bool := !expulsivePenalty

/-- Source: DLR 17/2009/A [decreto] art. 16 n.ºs 6 c), 7 (vigor 1900-01-01). The agreement lapses when the worker
occupies a new post under n.º 6 c). -/
def cedenciaLapses (occupiesNewPost : Bool) : Bool := occupiesNewPost

/-- Source: DLR 17/2009/A [decreto] art. 16 n.º 8 (vigor 1900-01-01). Any party may end the agreement at any time with
30 days' notice: the end takes effect 30 days after the notice. -/
def cedenciaEndDate (noticeDate : Date) : Date := noticeDate.addDays 30

/-- Source: DLR 17/2009/A [decreto] art. 16 n.º 9 (vigor 1900-01-01). A new cedência to the same service or entity is
barred for one year after the worker returned to the original position. -/
def newCedenciaBarred (sameDestination : Bool) (returnDate newStart : Date) : Bool :=
  sameDestination && decide (newStart < addYears returnDate 1)

/-- Source: DLR 17/2009/A [decreto] art. 16 n.º 12 (vigor 1900-01-01). For a dirigente post, the agreement must be
preceded by the legal recruitment requirements and procedure. -/
def cedenciaForDirigenteAllowed (isDirigentePost recruitmentProcedureObserved : Bool) : Bool :=
  !isDirigentePost || recruitmentProcedureObserved

/-- Source: DLR 17/2009/A [decreto] art. 16 n.º 13 (vigor 1900-01-01). Term of a cedência into a service covered by
the decree: one year, renewable for equal periods (`some 12`), or indeterminate (`none`) when made for a cargo or
for a body that cannot hire indefinitely. -/
def cedenciaTermMonths (forCargo bodyCannotHireIndefinitely : Bool) : Option Nat :=
  if forCargo || bodyCannotHireIndefinitely then none else some 12

/-- Receiving entity for a worker who stays paid by the original service. -/
inductive PaidCedenciaEntity where
  | centralSindical
  | other  -- confederação patronal or equivalent private entity
  deriving DecidableEq, Repr

/-- Source: DLR 17/2009/A [decreto] art. 16 n.ºs 15, 16 (vigor 1900-01-01). Maximum workers kept paid by the service:
four per central sindical, two per other entity. -/
def maxPaidCedidos : PaidCedenciaEntity → Nat
  | .centralSindical => 4
  | .other => 2

/-- Source: DLR 17/2009/A [decreto] art. 16 n.ºs 15, 16 (vigor 1900-01-01). One more worker may stay paid by the
service if the agreement so provides and the entity has fewer than its maximum. -/
def mayKeepPaying (e : PaidCedenciaEntity) (alreadyPaid : Nat) (agreementProvides : Bool) : Bool :=
  agreementProvides && decide (alreadyPaid < maxPaidCedidos e)

/-! ## DLR 17/2009/A anexo IV art. 6 -/

/-- Source: DLR 17/2009/A [anexo4] art. 6 n.º 1 (vigor 1900-01-01). The staff tables of art. 2 n.º 1 are drawn up
within 180 days of `start` (start not dated in the text: parameter). -/
def staffTablesDeadline (start : Date) : Date := start.addDays 180

/-! ## Lei 47/2020 anexo -/

/-- Source: Lei 47/2020 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Changes to a filed VAT return go in a later return
within three years from the end of the filing deadline of the return being changed. -/
def vatCorrectionAllowed (filingDeadline submission : Date) : Bool :=
  decide (submission ≤ addYears filingDeadline 3)

/-- Source: Lei 47/2020 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Records are kept for 10 years from 31 December of
the year of the operation: last day. -/
def recordsRetentionEnd (operationYear : Nat) : Date := ⟨operationYear + 10, 12, 31⟩

/-- Source: Lei 47/2020 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Records of an operation must still be kept on `d`. -/
def recordsMustBeKept (operationYear : Nat) (d : Date) : Bool := decide (d ≤ recordsRetentionEnd operationYear)

/-- Source: Lei 47/2020 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Who may opt for registration in Portugal under the
EU special regime: (a) intra-EU distance sellers; (b) facilitating platforms when dispatch starts and ends in
Portugal; (c) suppliers established in Portugal, not established in the consumption state, supplying services to
non-taxable persons in another EU state. -/
def euRegimeOptionAllowed (intraEuDistanceSeller : Bool)
    (facilitator dispatchStartsAndEndsInPT : Bool)
    (establishedInPT establishedInConsumptionState servicesToNonTaxableInOtherMS : Bool) : Bool :=
  intraEuDistanceSeller ||
  (facilitator && dispatchStartsAndEndsInPT) ||
  (establishedInPT && !establishedInConsumptionState && servicesToNonTaxableInOtherMS)

/-- Source: Lei 47/2020 [anexo] art. 11 n.ºs 3, 4 (vigor 1900-01-01). When the lock-in applies, Portugal stays the
Member State of identification in the option year and the two following calendar years (also used for art. 21 n.º 4). -/
def identificationLockedIn (lockInApplies : Bool) (optionYear year : Nat) : Bool :=
  lockInApplies && decide (optionYear ≤ year) && decide (year ≤ optionYear + 2)

/-- Source: Lei 47/2020 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Lock-in condition of n.º 3: no seat in the EU and
permanent establishments in Portugal and in other Member States; n.º 4: goods dispatched from Portugal and from other
Member States. -/
def euRegimeLockInApplies (seatInEU estabInPT estabInOtherMS dispatchFromPT dispatchFromOtherMS : Bool) : Bool :=
  (!seatInEU && estabInPT && estabInOtherMS) || (dispatchFromPT && dispatchFromOtherMS)

/-- The lock-in covers exactly three calendar years. -/
theorem lock_in_three_years (y : Nat) :
    ((List.range 10).filter (fun k => identificationLockedIn true y (y + k))).length = 3 := by
  simp [identificationLockedIn, List.range, List.range.loop, List.filter]

/-- Source: Lei 47/2020 [anexo] art. 17 n.º 2 (vigor 1900-01-01). A non-EU taxable person reports changes within
15 days of the change. -/
def nonEuChangeReportDeadline (changeDate : Date) : Date := changeDate.addDays 15

/-- Source: Lei 47/2020 [anexo] art. 19 (vigor 1900-01-01). The import regime covers distance sales of imported goods
not subject to excise duties, of intrinsic value not above 150 €. -/
def importRegimeInScope (exciseGoods : Bool) (intrinsicValue : Cents) : Bool :=
  !exciseGoods && decide (intrinsicValue ≤ 15000)

/-- Source: Lei 47/2020 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Who may opt for the import regime in Portugal:
(a) established in Portugal; (b) represented by an intermediary established in Portugal; (c) established in a third
country with an EU mutual-assistance agreement, selling goods from that country. -/
def importRegimeOptionAllowed (establishedInPT intermediaryInPT : Bool)
    (thirdCountryWithAgreement goodsFromThatCountry : Bool) : Bool :=
  establishedInPT || intermediaryInPT || (thirdCountryWithAgreement && goodsFromThatCountry)

/-- Source: Lei 47/2020 [anexo] art. 21 n.º 4 (vigor 1900-01-01). Lock-in condition: the taxable person or the
intermediary has no EU seat but permanent establishments in Portugal and in other Member States. -/
def importRegimeLockInApplies (seatInEU estabInPT estabInOtherMS : Bool) : Bool :=
  !seatInEU && estabInPT && estabInOtherMS

/-- Source: Lei 47/2020 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Under n.º 1 b) at most one intermediary at a time. -/
def intermediariesValid (designatedNow : Nat) : Bool := decide (designatedNow ≤ 1)

/-- At exactly 150 € the goods are still in scope; one cent more and they are not. -/
theorem import_scope_cliff : importRegimeInScope false 15000 = true ∧ importRegimeInScope false 15001 = false := by
  decide

/-! ## Lei 51/2018 art. 9 -/

/-- Source: Lei 51/2018 [decreto] art. 9 n.ºs 1, 3 (vigor 1900-01-01). CIMI art. 11 n.º 2 b) (unused public property)
applies only from 2020; from 2020 those buildings bear the municipality's normal IMI rate. -/
def unusedPublicPropertyTaxed (year : Nat) (coveredBy11_2b : Bool) : Bool :=
  coveredBy11_2b && decide (2020 ≤ year)

/-- Source: Lei 51/2018 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A building ceded by its taxable person to the
municipality where it lies is IMI-exempt. -/
def imiExemptOnCession (cededToLocalMunicipality : Bool) : Bool := cededToLocalMunicipality

/-- Source: Lei 51/2018 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Buildings found not entered in the matrix: the
chefe de finanças starts inscription and valuation within 20 days of the identification. -/
def inscriptionDeadline (identified : Date) : Date := identified.addDays 20

/-! ## DLR 28/2006/M anexo art. 4 -/

/-- Intermediate management posts of art. 4. -/
inductive IntermediatePost where
  | directorServicos  -- 1.º grau
  | chefeDivisao      -- 2.º grau
  deriving DecidableEq, Repr

/-- Source: DLR 28/2006/M [anexo] art. 4 n.ºs 1, 2 (vigor 2024-07-30). Minimum remuneratory position for the tax-career
route: 7th (director de serviços), 4th (chefe de divisão). -/
def minPosition : IntermediatePost → Nat
  | .directorServicos => 7
  | .chefeDivisao => 4

/-- Source: DLR 28/2006/M [anexo] art. 4 n.ºs 1, 2 (vigor 2024-07-30). Minimum years of experience in the specific
area for the tax-career route: 25 and 20. -/
def minExperienceYears : IntermediatePost → Nat
  | .directorServicos => 25
  | .chefeDivisao => 20

/-- Source: DLR 28/2006/M [anexo] art. 4 n.ºs 1, 2 (vigor 2024-07-30). Eligibility: the requirements of the dirigente
statute, or the special tax management/inspection careers at the minimum position with the minimum experience. -/
def intermediateEligible (p : IntermediatePost) (meetsDirigenteStatute inTaxCareer : Bool)
    (position yearsExperience : Nat) : Bool :=
  meetsDirigenteStatute ||
  (inTaxCareer && decide (minPosition p ≤ position) && decide (minExperienceYears p ≤ yearsExperience))

/-- Whoever qualifies for director de serviços qualifies for chefe de divisão. -/
theorem director_eligible_implies_chefe (s t : Bool) (pos yrs : Nat)
    (h : intermediateEligible .directorServicos s t pos yrs = true) :
    intermediateEligible .chefeDivisao s t pos yrs = true := by
  cases s <;> cases t <;> simp_all [intermediateEligible, minPosition, minExperienceYears] <;> omega

/-! ## DLR 28/2006/M anexo art. 30 -/

/-- Basis of a deslocação. -/
inductive DeslocacaoBasis where | atRequest | serviceConvenience
  deriving DecidableEq, Repr

/-- Source: DLR 28/2006/M [anexo] art. 30 n.º 2 (vigor 1900-01-01). By service convenience: at most one year (12
months); at request, no maximum stated. -/
def deslocacaoMaxMonths : DeslocacaoBasis → Option Nat
  | .serviceConvenience => some 12
  | .atRequest => none

/-- Source: DLR 28/2006/M [anexo] art. 30 n.ºs 2, 3 (vigor 1900-01-01). Ajudas de custo only for deslocação by
service convenience. -/
def deslocacaoAjudasDeCusto : DeslocacaoBasis → Bool
  | .serviceConvenience => true
  | .atRequest => false

/-! ## DLR 28/2006/M anexo art. 49 -/

/-- Staff groups of art. 49 n.º 2. -/
inductive FetGroup where
  | dirigente          -- a): dirigentes, equiparados, chefias of DRR 29-A/2005/M art. 50
  | chefiaTributaria   -- b)
  | chefeSeccao        -- c)
  | demais             -- d)
  deriving DecidableEq, Repr

/-- Source: DLR 28/2006/M [anexo] art. 49 n.º 2 a) to d) (vigor 2022-12-31). Points subtracted from the director-
regional percentage: 0, 7, 12, 12 (milli-percent). -/
def fetReductionPoints : FetGroup → Rate
  | .dirigente => 0
  | .chefiaTributaria => 7000
  | .chefeSeccao => 12000
  | .demais => 12000

/-- Source: DLR 28/2006/M [anexo] art. 49 n.º 2 (vigor 2022-12-31). Cap percentage of the group, from the percentage
`dirRegional` of the director regional's supplement (DL 274/90 art. 4 n.º 1, input); clamped at 0. -/
def fetCapRate (dirRegional : Rate) (g : FetGroup) : Rate := max 0 (dirRegional - fetReductionPoints g)

/-- Source: DLR 28/2006/M [anexo] art. 49 n.ºs 2, 3 (vigor 2022-12-31). Cap of the annual supplement (units of 10⁻⁵
cent) on the group's base remuneration (input); a substitute uses the group of the post exercised. -/
def fetCapAmount (dirRegional : Rate) (g : FetGroup) (baseRemuneration : Cents) : Int :=
  scaled baseRemuneration (fetCapRate dirRegional g)

/-- The cap percentages never increase down the groups. -/
theorem fet_cap_rates_ordered (p : Rate) :
    fetCapRate p .chefiaTributaria ≤ fetCapRate p .dirigente ∧
    fetCapRate p .chefeSeccao ≤ fetCapRate p .chefiaTributaria ∧
    fetCapRate p .demais = fetCapRate p .chefeSeccao := by
  simp only [fetCapRate, fetReductionPoints]
  refine ⟨?_, ?_, trivial⟩ <;> unfold Rate at * <;> omega

/-! ## DLR 28/2006/M anexo art. 50 -/

/-- Source: DLR 28/2006/M [anexo] art. 50 n.º 1 b) i) (vigor 2020-02-01). Maximum mention or the one immediately below
it (rank ≤ 1) in the reference year. -/
def fetMentionI (rankYear : Nat) : Bool := decide (rankYear ≤ 1)

/-- Source: DLR 28/2006/M [anexo] art. 50 n.º 1 b) ii) (vigor 2020-02-01). The mention immediately below those of i)
(rank 2) in the reference year and in the two preceding years. -/
def fetMentionII (rankYear rankYear1 rankYear2 : Nat) : Bool :=
  rankYear == 2 && rankYear1 == 2 && rankYear2 == 2

/-- Source: DLR 28/2006/M [anexo] art. 50 n.º 1 b) (vigor 2020-02-01). Literal cumulative reading of i) and ii). -/
def fetMentionCumulative (r0 r1 r2 : Nat) : Bool := fetMentionI r0 && fetMentionII r0 r1 r2

/-- Source: DLR 28/2006/M [anexo] art. 50 n.º 1 b) (vigor 2020-02-01). Alternative reading: i) or ii). -/
def fetMentionAlternative (r0 r1 r2 : Nat) : Bool := fetMentionI r0 || fetMentionII r0 r1 r2

/-- Source: DLR 28/2006/M [anexo] art. 50 n.ºs 1 to 4 (vigor 2020-02-01). The supplement is paid: (n.º 1) actually
serving at the DRAF at payment time (n.ºs 2, 3: representation, committees and AT-RAM commission count, as input),
the mention condition b), and no penalty above written reprimand in the reference year; or (n.º 4) by dispatch of the
regional secretary, regardless of any other requirement. -/
def fetPaid (alternativeReading servingAtPayment : Bool) (r0 r1 r2 : Nat)
    (penaltyAboveReprimand dispatchN4 : Bool) : Bool :=
  dispatchN4 ||
  (servingAtPayment &&
    (if alternativeReading then fetMentionAlternative r0 r1 r2 else fetMentionCumulative r0 r1 r2) &&
    !penaltyAboveReprimand)

/-- Finding: read cumulatively, and with ii) read narrowly (the mention just below the two of i)),
b) is unsatisfiable, so n.º 1 never pays anyone. -/
theorem fet_cumulative_reading_unsatisfiable (r0 r1 r2 : Nat) : fetMentionCumulative r0 r1 r2 = false := by
  simp only [fetMentionCumulative, fetMentionI, fetMentionII]
  by_cases h : r0 ≤ 1
  · have : r0 ≠ 2 := by omega
    simp [this]
  · simp [h]

/-- Finding: the two readings differ for a worker with the maximum mention, who is paid only under the alternative
reading (absent the n.º 4 dispatch). -/
theorem fet_readings_differ :
    fetPaid true true 0 0 0 false false = true ∧ fetPaid false true 0 0 0 false false = false := by decide

/-- Even reading ii) widely (ranks 1 or 2 in each of the three years), the cumulative reading excludes the worker with
the maximum mention in the reference year. -/
theorem fet_cumulative_wide_excludes_top (r1 r2 : Nat) :
    (fetMentionI 0 && (decide (1 ≤ 0 ∧ 0 ≤ 2) && decide (1 ≤ r1 ∧ r1 ≤ 2) && decide (1 ≤ r2 ∧ r2 ≤ 2))) = false := by
  simp

/-! ## DLR 28/2006/M anexo art. 55 -/

/-- Source: DLR 28/2006/M [anexo] art. 55 n.º 1 (vigor 1900-01-01). Fixed-term service counts for estágio when
rendered up to the publication of DRR 29-A/2005/M (31 August 2005). -/
def fixedTermServiceCutoff : Date := ⟨2005, 8, 31⟩

/-- Source: DLR 28/2006/M [anexo] art. 55 n.º 2 (vigor 1900-01-01). Requirements: one year of experience in DRAF
services, a general taxation course passed, and a test grade above 9,5 valores (tenths). -/
def estagioEquiparacaoEligible (monthsExperience : Nat) (coursePassed : Bool) (testGradeTenths : Nat) : Bool :=
  decide (12 ≤ monthsExperience) && coursePassed && decide (95 < testGradeTenths)

/-! ## DL 18/2010 art. 4 -/

/-- Source: DL 18/2010 [corpo] art. 4 n.ºs 1 b), 3 (vigor 2012-09-29). Age limit at the start of the estágio: 30, or
35 for persons with disability or incapacity. -/
def pepacAgeLimit (disability : Bool) : Nat := if disability then 35 else 30

/-- Source: DL 18/2010 [corpo] art. 4 n.º 2 (vigor 2012-09-29). The job-seeker condition of n.º 1 a) is met: never
registered with mandatory social protection, at most 12 months of work, unqualified work in major group 9, or at most
36 months of work in the own area; or otherwise established (input). -/
def pepacJobSeeker (neverRegistered : Bool) (monthsWorked : Nat) (group9 : Bool) (monthsInOwnArea : Nat)
    (otherwiseEstablished : Bool) : Bool :=
  neverRegistered || decide (monthsWorked ≤ 12) || group9 || decide (monthsInOwnArea ≤ 36) || otherwiseEstablished

/-- Source: DL 18/2010 [corpo] art. 4 n.º 1 (vigor 2012-09-29). Eligibility: cumulatively the job-seeker condition,
the age limit at the start of the estágio, and at least a licenciatura. -/
def pepacEligible (jobSeeker : Bool) (ageAtStart : Nat) (disability licenciado : Bool) : Bool :=
  jobSeeker && decide (ageAtStart ≤ pepacAgeLimit disability) && licenciado

/-- Note: n.º 2 b) implies n.º 2 d) when own-area work is part of all work. -/
theorem dl18_b_subsumed_by_d (worked own : Nat) (hsub : own ≤ worked) (hb : worked ≤ 12) : own ≤ 36 := by omega

/-- Aged 31 at the start: eligible only with a disability. -/
theorem dl18_age_31 : pepacEligible true 31 false true = false ∧ pepacEligible true 31 true true = true := by decide

/-! ## DL 18/2010 art. 6 -/

/-- Source: DL 18/2010 [corpo] art. 6 n.º 3 (vigor 2014-10-01). The deferred distribution covers at most 10 % of the
maximum number of trainees. -/
def deferredDistributionAllowed (maxTrainees deferred : Nat) : Bool := decide (deferred * 100 ≤ maxTrainees * 10)

/-- Source: DL 18/2010 [corpo] art. 6 n.º 5 (vigor 2014-10-01). At least 5 % of all estágios in each edition go to
persons with disability. -/
def disabilityQuotaMet (totalEstagios reservedForDisability : Nat) : Bool :=
  decide (totalEstagios * 5 ≤ reservedForDisability * 100)

/-! ## DL 18/2010 arts. 10, 11-A, 11-B, 13 -/

/-- Source: DL 18/2010 [corpo] art. 10 (vigor 1900-01-01). Recruitment and selection end within three months of the
entry into force of the portaria of art. 6 n.º 1. -/
def selectionDeadline (portariaInForce : Date) : Date := addMonths portariaInForce 3

/-- Source: DL 18/2010 [corpo] art. 13 (vigor 1900-01-01). The estágio lasts 12 months, not extendable. -/
def estagioMonths : Nat := 12

/-- Source: DL 18/2010 [corpo] art. 13 (vigor 1900-01-01); art. 11-A n.º 2 (vigor 2012-09-29). The estágio ends 12
months after it starts, whatever the suspensions. -/
def estagioEnd (start : Date) : Date := addMonths start estagioMonths

/-- Reason for suspending the estágio contract. -/
inductive SuspensionCause where | promoter | trainee
  deriving DecidableEq, Repr

/-- Source: DL 18/2010 [corpo] art. 11-A n.º 1 (vigor 2012-09-29). Maximum suspension: two months for a fact of the
promoting entity, six months for a fact of the trainee. -/
def maxSuspensionMonths : SuspensionCause → Nat
  | .promoter => 2
  | .trainee => 6

/-- Source: DL 18/2010 [corpo] art. 11-A n.º 1 (vigor 2012-09-29). A suspension is lawful if within its maximum. -/
def suspensionLawful (c : SuspensionCause) (months : Nat) : Bool := decide (months ≤ maxSuspensionMonths c)

/-- Source: DL 18/2010 [corpo] art. 11-A n.º 2 (vigor 2012-09-29). Suspensions count in the 12 months: months of
actual training left. -/
def effectiveTrainingMonths (suspendedMonths : Nat) : Nat := estagioMonths - suspendedMonths

/-- Note: one maximal suspension of each kind leaves 4 months of actual training. -/
theorem dl18_two_max_suspensions_leave_four_months :
    effectiveTrainingMonths (maxSuspensionMonths .promoter + maxSuspensionMonths .trainee) = 4 := by decide

/-- Source: DL 18/2010 [corpo] art. 11-B n.ºs 2 c), 3 (vigor 2012-09-29). Caducidade on reaching 5 consecutive or 10
interpolated days of unjustified absence (suspension periods excluded), on written communication by the entity. -/
def lapsesForAbsences (maxConsecutiveUnjustified totalUnjustified : Nat) (writtenCommunication : Bool) : Bool :=
  writtenCommunication && (decide (5 ≤ maxConsecutiveUnjustified) || decide (10 ≤ totalUnjustified))

/-- Source: DL 18/2010 [corpo] art. 11-B n.º 5 (vigor 2012-09-29). Resolution needs registered letter with reasons at
least 30 days in advance. -/
def resolutionNoticeDays : Nat := 30

/-- Source: DL 18/2010 [corpo] art. 11-B n.ºs 6, 7 (vigor 2012-09-29). Indemnity on resolution: the days of notice
missing times the daily amount (paid by the entity, or by the trainee as repayment or payment); none with full
notice. -/
def resolutionIndemnity (noticeGivenDays : Nat) (dailyAmount : Cents) : Cents :=
  ((resolutionNoticeDays - noticeGivenDays : Nat) : Int) * dailyAmount

/-- Full notice means no indemnity. -/
theorem no_indemnity_with_full_notice (n : Nat) (a : Cents) (h : 30 ≤ n) : resolutionIndemnity n a = 0 := by
  simp [resolutionIndemnity, resolutionNoticeDays, Nat.sub_eq_zero_of_le h]

/-! ## DL 18/2010 art. 18 -/

/-- Source: DL 18/2010 [corpo] art. 18 n.ºs 3, 6, 7 (vigor 2012-09-29). Final grade (tenths) needed for the selection
option, the shorter probation and the fee exemption: not below 14 valores. -/
def pepacHonoursThreshold : Nat := 140

/-- Source: DL 18/2010 [corpo] art. 18 n.ºs 3, 4 (vigor 2012-09-29). Option for the selection methods of Lei 12-A/2008
art. 53 n.º 2: grade ≥ 14, competition opened by the promoting entity or the same ministry, for a técnico superior post
matching the estágio, written option, application within two years after the end of the estágio. -/
def selectionOptionAvailable (gradeTenths : Nat) (sameEntityOrMinistry tecnicoSuperiorMatching writtenOption : Bool)
    (estagioEnded application : Date) : Bool :=
  decide (pepacHonoursThreshold ≤ gradeTenths) && sameEntityOrMinistry && tecnicoSuperiorMatching && writtenOption &&
  decide (application ≤ addYears estagioEnded 2)

/-- Source: DL 18/2010 [corpo] art. 18 n.º 5 (vigor 2012-09-29). Tie-break preference for trainees with aproveitamento
in a competition published within two years after the end of the estágio. -/
def tieBreakPreference (aproveitamento : Bool) (estagioEnded published : Date) : Bool :=
  aproveitamento && decide (published ≤ addYears estagioEnded 2)

/-- Source: Lei 59/2008 [anexo] art. 76 n.º 1 c) (vigor 2014-08-01). Probation of indefinite contracts in the técnico
superior career: 240 days. -/
def probationTecnicoSuperior : Nat := 240

/-- Source: DL 18/2010 [corpo] art. 18 n.º 6 (vigor 2012-09-29). Probation days for a former trainee: 180 if grade ≥ 14
and an indefinite contract in a general career within two years after the estágio, otherwise the general 240. -/
def formerTraineeProbationDays (gradeTenths : Nat) (indefiniteGeneralCareer : Bool)
    (estagioEnded contractStart : Date) : Nat :=
  if decide (pepacHonoursThreshold ≤ gradeTenths) && indefiniteGeneralCareer &&
      decide (contractStart ≤ addYears estagioEnded 2) then 180
  else probationTecnicoSuperior

/-- Note: the reduction shortens the técnico superior probation by 60 days. -/
theorem dl18_probation_shortened_by_60 :
    probationTecnicoSuperior - formerTraineeProbationDays 140 true ⟨2013, 1, 1⟩ ⟨2014, 1, 1⟩ = 60 := by decide

/-- Source: DL 18/2010 [corpo] art. 18 n.º 7 (vigor 2012-09-29). CEAGP fee exemption: among the best-graded trainees
of each ministerial area with grade ≥ 14, selected within the n.º 4 window, at most 1 % of the area's trainees. -/
def ceagpExemptionsWithinCap (traineesInArea exempted : Nat) : Bool := decide (exempted * 100 ≤ traineesInArea)

/-- Source: DL 18/2010 [corpo] art. 18 n.º 7 (vigor 2012-09-29). Individual condition for the fee exemption. -/
def ceagpExemptionEligible (gradeTenths : Nat) (amongBestOnePercent selectedForCeagp : Bool)
    (estagioEnded application : Date) : Bool :=
  decide (pepacHonoursThreshold ≤ gradeTenths) && amongBestOnePercent && selectedForCeagp &&
  decide (application ≤ addYears estagioEnded 2)

end Law.Acts.Varios.P1791
