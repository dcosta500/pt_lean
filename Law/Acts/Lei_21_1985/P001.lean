import Law.Common
import Law.Justica.Magistrados

/-!
# Lei n.º 21/85 (Estatuto dos Magistrados Judiciais), batch 001

## Validity
Lei 114/2017 art. 34 revoked art. 32-A, from 2018-01-01 (art. 333), with no saving clause. The DB
still prints it as in force, with a note that Lei 67/2019 art. 5 altered it. The text printed is
the earlier one: its n.º 2 places the subsídios de fixação and de compensação in arts. 24 and 29,
which have other subjects since Lei 67/2019. For that article this module formalizes the text
before the revocation.

## Articles formalized
Context `decreto`: arts. 7, 12, 15, 20, 25, 27, 29, 32-A, 38, 39, 43, 44, 45, 47, 47-A,
48, 51, 52, 53, 54, 62, 63, 64-B, 66.

## Modelling choices and readings
* Years of service and periods are in months, short deadlines in days; money in cents; rates in milli-percent.
  Money parameters (remuneração base, remuneração do juiz colocado no juízo) are inputs.
* «superior a um ano» (art. 12 e)), «mais de três anos» (art. 43 n.º 3) and «mais de 10» or «mais
  de cinco anos de serviço» (art. 45 n.ºs 1 and 2) are strict to the day: the input has the whole
  months and the days beyond them, and the caller adds up the periods of service. Art. 12 a) «até um
  ano» is the complement of «superior a um ano».
* Art. 7: the family tie ("casamento ou união de facto, parentesco ou afinidade em qualquer grau da linha reta ou até
  ao 2.º grau da linha colateral") is the type `Tie` and function `tied`. "Nos últimos cinco anos" (n.º 1 e)) is read
  as at most 60 months before. Art. 7 n.º 2 "nos juízos com mais de três ... e nas situações em que ..." is read as two
  alternative cases of non-application (`exceptionA`); the conjunctive reading is `exceptionAConj`, and
  `exception_readings_differ` shows where they differ. The second case only concerns MP magistrates and
  funcionários (the text says "os referidos magistrados do Ministério Público ou funcionários").
* Art. 15: "período de férias proporcional ao tempo de serviço prestado" is full entitlement × served / total days of the
  year, with floor division (the statute does not say how to round). The entitlement for the year is an input.
  n.º 3 and n.º 5 are modelled as the obligations they state (pay the unused vacation within 60 days; for the
  formação licence also take the vacation after the licence), without deciding the overlap between them.
  Art. 15 n.º 4 repeats n.º 2 and is encoded by the same function.
* Art. 20: the maximum of the penalty is in months (3 years = 36, 5 years = 60).
* Art. 27 n.º 2 (juiz secretário) refers the amount to other acts, so it has no rate here (`none`).
* Art. 29: "um quinto e a totalidade" are inclusive bounds. «30 dias seguidos ou 90 dias
  interpolados» is read as more than 30 consecutive or more than 90 interpolated within one
  judicial year.
* Art. 32-A n.º 2: the 20 % reduction is applied with floor division in cents.
* Art. 39: the "prazo" of n.º 3 ends on 31 May (inclusive) for the July movement and 25 days before the meeting
  for extraordinary ones; the withdrawal deadline of n.º 4 is counted in dias úteis, which is an input.
* Art. 45 n.º 1 "preferencialmente com formação específica" is a preference, not a requirement; it is not a condition of
  eligibility. n.º 3 (extension by decreto-lei) is not modelled. n.º 5-6 are given as outcomes.
* Art. 47: "o dobro" of the vacancies is called; the 1:2 ratio of Bom com distinção to Muito bom is applied to the
  number called with floor division on the Bom com distinção share (the statute does not say how to round); the
  selection by seniority inside each class is not modelled.

* Art. 47-A: jury composition is `vogais47A`; the deliberation rule (simple majority, casting vote) is `majorityDecision`, shared
  with art. 52 n.º 4. The factors of n.º 2 ("entre outros") are not decidable and left out; n.º 5 is organisational.
* Art. 48: n.º 1 validity in months (end included); the limit of art. 46 n.º 3 is an input; "preferencialmente" of n.º 4 is a
  preference over months of service in the jurisdiction.
* Art. 51: "terço superior" is read as the first ceiling(size/3) positions (`necessaryCandidate`), the floor reading is
  `necessaryCandidateFloor`; they differ unless the size is a multiple of 3 (`upper_third_roundings_differ`). "20 dias" and
  "8 dias" are counted as calendar days from the publication/occurrence. "Pelo menos 30 anos ... exclusiva ou sucessivamente" is the
  sum of the months of teaching and advocacy.
* Art. 52: n.º 3 "sendo este substituído, no mesmo caso" is read as the vice-president being replaced when he is impeded too.
  n.º 8 is applied in blocks of five (`allocate`); the unfilled PGA places go to desembargadores, the jurist places are lost.
  n.º 9 (one fifth of the quadro legal) is a separate check on the stock of jurists (`juristQuotaOk`).
* Art. 53: 10 days are calendar days; the first is the day after publication. Art. 54: ban of two years = 24 months.
* Art. 62 n.º 3: "em qualquer caso" is read as qualifying both limbs (`csmAuthorises`); the narrow reading is
  `csmAuthorisesNarrow` and `authorisation_readings_differ` gives the exact cases where they differ.
* Art. 63: the third period (n.º 1) is a renewal, so the n.º 2 bar does not prevent it; n.º 5 default if the mandate is not limited.
* Art. 64-B n.º 4: the number of renewals is not stated, hence a parameter.
* Art. 66: the quesitos deadline of n.º 4 ("no mesmo prazo") and n.os 3 and 5 (procedure) are not modelled beyond the 30 days.

## Findings
None claimed. `flagrante_detention_vs_coacao` is a consequence of the thresholds of art. 20, not a defect.

## Left out
Art. 25 n.º 1 (amount fixed by despacho), art. 38 n.º 3 (competence of the CSM), art. 43 n.º 4 criteria, art. 44 n.º 1
(principle of prevalence of service needs), art. 20 n.os 3-4 are only partly decidable and are modelled as predicates
over Bool inputs.
-/

namespace Law.Acts.Lei_21_1985.P001

open Law.Justica.Magistrados (Classif Licenca)

/-! ## Art. 7 — Impedimentos -/

/-- Degree of kinship or affinity and the line. -/
inductive Tie
  | marriage
  | unionDeFacto
  | kinshipDirect (degree : Nat)
  | kinshipCollateral (degree : Nat)
  | affinityDirect (degree : Nat)
  | affinityCollateral (degree : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 7 n.º 1 a) (vigor 1900-01-01). "casamento ou união de facto, parentesco ou afinidade
em qualquer grau da linha reta ou até ao 2.º grau da linha colateral". -/
def tied : Tie → Bool
  | .marriage | .unionDeFacto => true
  | .kinshipDirect _ | .affinityDirect _ => true
  | .kinshipCollateral d | .affinityCollateral d => decide (d ≤ 2)

/-- Kind of person with whom the judge may be tied under art. 7 n.º 1 a) and b). -/
inductive Colleague | juizDeDireito | ministerioPublico | funcionarioDeJustica
  deriving DecidableEq, Repr

/-- A person serving in the same court. `hasRelation`: relação processual ou funcional with the judge. -/
structure Server where
  kind : Colleague
  tie : Option Tie
  hasRelation : Bool

/-- The server is tied to the judge in the sense of art. 7. -/
def Server.isTied (s : Server) : Bool := match s.tie with | some t => tied t | none => false

/-- Source: Lei 21/1985 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Case of non-application of n.º 1 a): the juízo has more
than three effective judges, or the tied MP magistrate or funcionário has no processual or functional relation with the
judge (alternative reading). -/
def exceptionA (effectiveJudges : Nat) (s : Server) : Bool :=
  decide (3 < effectiveJudges) ||
    ((s.kind == .ministerioPublico || s.kind == .funcionarioDeJustica) && !s.hasRelation)

/-- Conjunctive reading of art. 7 n.º 2: both conditions must hold. -/
def exceptionAConj (effectiveJudges : Nat) (s : Server) : Bool :=
  decide (3 < effectiveJudges) &&
    ((s.kind == .ministerioPublico || s.kind == .funcionarioDeJustica) && !s.hasRelation)

/-- Source: Lei 21/1985 [decreto] art. 7 n.º 1 a) and n.º 2 (vigor 1900-01-01). A judge is barred from serving in a juízo
or tribunal de competência territorial alargada where a tied server serves, unless n.º 2 disapplies the rule. -/
def barredA (widenedTerritory : Bool) (effectiveJudges : Nat) (s : Server) : Bool :=
  widenedTerritory && s.isTied && !exceptionA effectiveJudges s

/-- Source: Lei 21/1985 [decreto] art. 7 n.º 1 b) (vigor 1900-01-01). Barred from serving in a juízo of the same comarca or
tribunal de competência territorial alargada where a tied server serves, which generates systematic impediment of the judge. -/
def barredB (sameComarcaOrWidened : Bool) (systematicImpediment : Bool) (s : Server) : Bool :=
  sameComarcaOrWidened && s.isTied && systematicImpediment

/-- Source: Lei 21/1985 [decreto] art. 7 n.º 1 c) (vigor 1900-01-01). Barred from serving in the same secção of the STJ or of
a Relação where a tied magistrado judicial serves. -/
def barredC (sameSection : Bool) (t : Option Tie) : Bool :=
  sameSection && (match t with | some t => tied t | none => false)

/-- Source: Lei 21/1985 [decreto] art. 7 n.º 1 d) (vigor 1900-01-01). Barred from serving in a tribunal de comarca whose
president is tied to the judge. -/
def barredD (comarcaCourt : Bool) (presidentTie : Option Tie) : Bool :=
  comarcaCourt && (match presidentTie with | some t => tied t | none => false)

/-- Source: Lei 21/1985 [decreto] art. 7 n.º 1 e) (vigor 1900-01-01). Barred from serving in a juízo whose territory covers the
concelho where, within the last five years (at most 60 months ago), the judge was MP, advogado or defensor nomeado, or had
an office as advogado, solicitador, agente de execução or administrador judicial. -/
def barredE (coversConcelho : Bool) (monthsSinceTheActivity : Option Nat) : Bool :=
  coversConcelho && (match monthsSinceTheActivity with | some m => decide (m ≤ 60) | none => false)

/-- Source: Lei 21/1985 [decreto] art. 7 (vigor 1900-01-01). Whole of n.º 1: the judge is barred if any of a) to e) applies. -/
def barred (a b c d e : Bool) : Bool := a || b || c || d || e

/-- Collateral kinship at the 3rd degree is not a tie; direct kinship at any degree is. -/
theorem tied_collateral_cliff (d : Nat) :
    tied (.kinshipCollateral d) = true ↔ d ≤ 2 := by simp [tied]

theorem tied_direct (d : Nat) : tied (.kinshipDirect d) = true ∧ tied (.affinityDirect d) = true := by
  simp [tied]

/-- The two readings of n.º 2 differ: e.g. four judges, a funcionário with no relation is covered by both, but a juízo with
four judges and a related MP magistrate is excepted only on the alternative reading, and a juízo with two judges and an unrelated
MP magistrate only on the alternative reading too. -/
theorem exception_readings_differ :
    exceptionA 4 ⟨.ministerioPublico, some .marriage, true⟩ = true ∧
    exceptionAConj 4 ⟨.ministerioPublico, some .marriage, true⟩ = false ∧
    exceptionA 2 ⟨.funcionarioDeJustica, some .marriage, false⟩ = true ∧
    exceptionAConj 2 ⟨.funcionarioDeJustica, some .marriage, false⟩ = false := by decide

/-- The conjunctive reading is always narrower. -/
theorem exceptionAConj_le (n : Nat) (s : Server) : exceptionAConj n s = true → exceptionA n s = true := by
  unfold exceptionAConj exceptionA
  cases h : (decide (3 < n)) <;> simp_all

/-- Under the alternative reading a judge-colleague tied to the judge in a small juízo is always a bar. -/
theorem judge_colleague_small_juizo_barred (n : Nat) (hn : n ≤ 3) (t : Tie) (ht : tied t = true) (r : Bool) :
    barredA true n ⟨.juizDeDireito, some t, r⟩ = true := by
  simp [barredA, exceptionA, Server.isTied, ht]
  omega

/-! ## Art. 12 — Modalidades de licença sem remuneração -/

/-- More than `limit` months: `days` are the days beyond the whole `months`. -/
def moreThanMonths (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-- Source: Lei 21/1985 [decreto] art. 12 e) (vigor 1900-01-01). A long-duration leave lasts more
than one year and less than 15 years (180 months).

`days`: days beyond the whole months. -/
def longaDuracaoOk (months days : Nat) : Bool :=
  moreThanMonths 12 months days && decide (months < 180)

/-- Source: Lei 21/1985 [decreto] art. 12 a) (vigor 1900-01-01). Leave "até um ano" lasts at most
one year.

`days`: days beyond the whole months. -/
def ateUmAnoOk (months days : Nat) : Bool := !moreThanMonths 12 months days

/-- A leave of one year and ten days is a long-duration leave and no longer one «até um ano». -/
example : longaDuracaoOk 12 10 = true ∧ ateUmAnoOk 12 10 = false ∧
    longaDuracaoOk 12 0 = false ∧ ateUmAnoOk 12 0 = true := by decide

/-- Source: Lei 21/1985 [decreto] art. 12 (vigor 1900-01-01). Whether a duration (whole months and
the days beyond them) is admissible for the modality: only a) and e) have a bound in the article. -/
def duracaoAdmissivel : Licenca → Nat → Nat → Bool
  | .ateUmAno, m, d => ateUmAnoOk m d
  | .longaDuracao, m, d => longaDuracaoOk m d
  | _, _, _ => true

/-- No duration is both «até um ano» (a) and of long duration (e). -/
theorem ateUmAno_longaDuracao_disjoint (m d : Nat) :
    ¬ (ateUmAnoOk m d = true ∧ longaDuracaoOk m d = true) := by
  simp [ateUmAnoOk, longaDuracaoOk]
  intro h h'
  simp [h] at h'

/-! ## Art. 15 — Férias após licença -/

/-- Source: Lei 21/1985 [decreto] art. 15 n.os 1, 2 and 4 (vigor 1900-01-01). Vacation proportional to the service rendered
in a year: entitlement × days served / days of the year, floor division. -/
def proportionalFerias (entitlement servedDays yearDays : Nat) : Nat :=
  if yearDays = 0 then 0 else entitlement * servedDays / yearDays

/-- Source: Lei 21/1985 [decreto] art. 15 n.os 1, 2 and 4 (vigor 1900-01-01). Vacation due in `year` after a licence of
modality a) to d) beginning in `startYear` and ending (return) in `returnYear`. Same civil year: the following year gets
the proportion of the service in the licence year (n.º 1). Two civil years: the return year gets the proportion of the
service in the start year and the following year the proportion of the service in the return year (n.os 2 and 4).
`none`: not governed by this article. -/
def feriasAfterLicenca (startYear returnYear year entitlement : Nat) (servedInStartYear servedInReturnYear yearDays : Nat) :
    Option Nat :=
  if returnYear = startYear then
    if year = startYear + 1 then some (proportionalFerias entitlement servedInStartYear yearDays) else none
  else if returnYear = startYear + 1 then
    if year = returnYear then some (proportionalFerias entitlement servedInStartYear yearDays)
    else if year = returnYear + 1 then some (proportionalFerias entitlement servedInReturnYear yearDays)
    else none
  else none

/-- Source: Lei 21/1985 [decreto] art. 15 n.os 3 and 5 (vigor 1900-01-01). Unused vacation, vencida on 1 January of the year in
which the licence (formação, n.º 3; longa duração, n.º 5) begins, that must be paid after the start of the licence. -/
def unusedToPay (vencidas gozadasAntes : Nat) : Nat := vencidas - gozadasAntes

/-- Source: Lei 21/1985 [decreto] art. 15 n.os 3 and 5 (vigor 1900-01-01). The payment is within the 60 days after the start of
the licence (counted in days from the start). -/
def paymentInTime (daysSinceStart : Nat) : Bool := decide (daysSinceStart ≤ 60)

/-- Source: Lei 21/1985 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Formação: vacation vencida on 1 January that could not be taken before
the licence is also to be taken immediately after the licence ends (literal reading: the same unused days). -/
def formacaoTakeAfter (vencidas gozadasAntes : Nat) : Nat := vencidas - gozadasAntes

/-- Source: Lei 21/1985 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Besides n.º 5, the remuneration (and subsídio) of the vacation
proportional to the service rendered in that year (same proportion as n.º 1). -/
def longaDuracaoExtraPay (entitlement servedDays yearDays : Nat) : Nat :=
  proportionalFerias entitlement servedDays yearDays

/-- Source: Lei 21/1985 [decreto] art. 15 n.º 7 (vigor 1900-01-01). Which regime applies to licences c) and d): under two years
(24 months) n.º 2, otherwise n.os 5 and 6. -/
inductive Regime | n2 | n5n6
  deriving DecidableEq, Repr

def regimeCD (months : Nat) : Regime := if months < 24 then .n2 else .n5n6

/-- The proportional vacation never exceeds the entitlement when the days served do not exceed the year. -/
theorem proportional_le (e s y : Nat) (h : s ≤ y) : proportionalFerias e s y ≤ e := by
  unfold proportionalFerias
  split
  · exact Nat.zero_le _
  · rename_i hy
    apply Nat.div_le_of_le_mul
    calc e * s ≤ e * y := Nat.mul_le_mul_left e h
      _ = y * e := Nat.mul_comm _ _

theorem proportional_mono (e s s' y : Nat) (h : s ≤ s') : proportionalFerias e s y ≤ proportionalFerias e s' y := by
  unfold proportionalFerias
  split
  · exact Nat.le_refl _
  · exact Nat.div_le_div_right (Nat.mul_le_mul_left e h)

/-- A licence ending in its starting year gives no vacation in that year or later than the next one. -/
theorem sameYear_only_next (y r e a b d : Nat) (hy : r = y) (yr : Nat) (h : yr ≠ y + 1) :
    feriasAfterLicenca y r yr e a b d = none := by
  subst hy; simp [feriasAfterLicenca, h]

/-- The licence of c) and d) of exactly two years falls into n.os 5-6, one month short into n.º 2. -/
theorem regimeCD_cliff : regimeCD 23 = .n2 ∧ regimeCD 24 = .n5n6 := by decide

/-- A licence spanning more than two civil years is not covered by the vacation formula of n.os 2 and 4. -/
theorem three_years_not_covered (y e a b d yr : Nat) :
    feriasAfterLicenca y (y + 2) yr e a b d = none := by
  simp [feriasAfterLicenca]

/-! ## Art. 20 — Garantias de processo penal -/

/-- Source: Lei 21/1985 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Detention of a judge: only by judge's warrant for the purposes
of the CPP, except in flagrante delito for a crime whose maximum prison penalty exceeds three years (36 months). -/
def detentionAllowed (warrantByJudge flagrante : Bool) (maxPenaltyMonths : Nat) : Bool :=
  warrantByJudge || (flagrante && decide (36 < maxPenaltyMonths))

/-- Source: Lei 21/1985 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Coacção measures depriving liberty: only after the despacho
designating the trial day on an accusation against the judge, except for a dolosa crime with maximum penalty above five
years (60 months). -/
def custodialMeasureAllowed (trialDayDesignated dolosoCrime : Bool) (maxPenaltyMonths : Nat) : Bool :=
  trialDayDesignated || (dolosoCrime && decide (60 < maxPenaltyMonths))

/-- Source: Lei 21/1985 [decreto] art. 20 n.º 3 (vigor 1900-01-01). After a detention the judge is at once presented to the competent
authority, which must inform the CSM (by the quickest means) of the detention and of the coacção decision. -/
def detentionProcedureOk (presentedImmediately csmInformed : Bool) : Bool := presentedImmediately && csmInformed

/-- Source: Lei 21/1985 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Preventive detention and custodial sentences are served in an
ordinary prison, separated from other detainees or prisoners. -/
def custodyPlaceOk (ordinaryPrison separatedFromOthers : Bool) : Bool := ordinaryPrison && separatedFromOthers

/-- Source: Lei 21/1985 [decreto] art. 20 n.º 5 (vigor 1900-01-01). A search of a judge's home or workplace is valid only if
presided over by the competent judge, who gives prior notice to the CSM so that a delegate member can attend; otherwise it is null. -/
def searchValid (presidedByCompetentJudge csmNotifiedBefore : Bool) : Bool := presidedByCompetentJudge && csmNotifiedBefore

theorem detention_threshold (m : Nat) :
    detentionAllowed false true m = true ↔ 36 < m := by simp [detentionAllowed]

/-- A crime with maximum penalty between 37 and 60 months, in flagrante and dolosa: the judge can be detained, but no custodial
measure is allowed afterwards until the trial day is designated. -/
theorem flagrante_detention_vs_coacao (m : Nat) (h1 : 36 < m) (h2 : m ≤ 60) :
    detentionAllowed false true m = true ∧ custodialMeasureAllowed false true m = false := by
  simp [detentionAllowed, custodialMeasureAllowed]
  omega

/-- Every crime allowing a custodial measure without designated trial also allows flagrante detention. -/
theorem custodial_implies_detention (m : Nat) (h : custodialMeasureAllowed false true m = true) :
    detentionAllowed false true m = true := by
  simp [custodialMeasureAllowed, detentionAllowed] at *
  omega

/-! ## Art. 25 — Fixação nas regiões autónomas -/

/-- Source: Lei 21/1985 [decreto] art. 25 n.º 2 (vigor 1900-01-01). A judge promoted to a higher court keeps the suplemento de fixação if,
at the promotion, serving in the autonomous regions for at least five consecutive years (60 months) and, after the promotion,
keeping the habitual residence there, for as long as the residence is kept. -/
def keepsSuplemento (consecutiveMonthsInRegion : Nat) (keepsResidence : Bool) : Bool :=
  decide (60 ≤ consecutiveMonthsInRegion) && keepsResidence

/-- Source: Lei 21/1985 [decreto] art. 25 n.º 1 (vigor 1900-01-01). The suplemento is granted by despacho of the members of the
Government for justice and finance, after hearing the CSM and the representative organisations: all of these are required. -/
def suplementoGrantProcedureOk (csmHeard orgsHeard despachoJusticaFinancas : Bool) : Bool :=
  csmHeard && orgsHeard && despachoJusticaFinancas

theorem keepsSuplemento_cliff : keepsSuplemento 59 true = false ∧ keepsSuplemento 60 true = true := by decide

/-! ## Art. 27 — Despesas de representação -/

/-- Office holders of art. 27. -/
inductive Cargo
  | presidenteSTJ | vicePresidenteCSM | vicePresidenteSTJ | presidenteRelacao | presidenteComarca | juizSecretarioCSM
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 27 n.os 1 and 2 (vigor 1900-01-01). Rate of the despesas de representação over the remuneração
base, in milli-percent: 20 % for the presidente do STJ, 10 % for the other office holders of n.º 1. The juiz secretário (n.º 2)
is fixed under other acts, hence `none`. -/
def repRate : Cargo → Option Rate
  | .presidenteSTJ => some 20000
  | .juizSecretarioCSM => none
  | _ => some 10000

/-- Source: Lei 21/1985 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Amount in units of 10⁻⁵ cent (`Law.scaled`): base × rate. -/
def repAmount (c : Cargo) (baseCents : Int) : Option Int := (repRate c).map (Law.scaled baseCents)

theorem rep_stj_double (b : Int) : repAmount .presidenteSTJ b = some (b * 20000) ∧
    repAmount .vicePresidenteSTJ b = some (b * 10000) := by simp [repAmount, repRate, Law.scaled]

theorem rep_only_stj_20 (c : Cargo) : repRate c = some 20000 → c = .presidenteSTJ := by
  cases c <;> simp [repRate]

/-! ## Art. 29 — Acumulação e substituição -/

/-- Source: Lei 21/1985 [decreto] art. 29 (vigor 1900-01-01). Remuneration is due if the accumulation or substitution lasts more than 30
consecutive days or more than 90 interpolated days in the same judicial year. -/
def accumulationPaid (consecutiveDays interpolatedDaysInYear : Nat) : Bool :=
  decide (30 < consecutiveDays) || decide (90 < interpolatedDaysInYear)

/-- Source: Lei 21/1985 [decreto] art. 29 (vigor 1900-01-01). The amount fixed by the CSM lies between one fifth and the whole of the
remuneration of a magistrado judicial placed in the juízo or tribunal. -/
def accumulationAmountOk (amount remunerationOfPlaced : Int) : Bool :=
  decide (remunerationOfPlaced ≤ 5 * amount) && decide (amount ≤ remunerationOfPlaced)

theorem accumulation_cliffs :
    accumulationPaid 30 90 = false ∧ accumulationPaid 31 0 = true ∧ accumulationPaid 0 91 = true := by decide

theorem accumulation_bounds_nonempty (r : Int) (h : 0 ≤ r) : ∃ a, accumulationAmountOk a r = true :=
  ⟨r, by simp only [accumulationAmountOk, Bool.and_eq_true, decide_eq_true_eq]; omega⟩

/-! ## Art. 32-A — Redução remuneratória -/

/-- Source: Lei 21/1985 [decreto] art. 32-A n.º 1 (vigor 1900-01-01). Components reduced as the Orçamento do Estado sets: `rate` is that
reduction in milli-percent (input). -/
def reducedByOE (component : Int) (rate : Rate) : Int := component - component * rate / 100000

/-- Source: Lei 21/1985 [decreto] art. 32-A n.º 2 (vigor 1900-01-01). The subsídios de fixação and de compensação are reduced by 20 %. -/
def reducedSubsidy (amount : Int) : Int := amount - amount * 20000 / 100000

theorem reducedSubsidy_le (a : Int) (h : 0 ≤ a) : reducedSubsidy a ≤ a := by
  unfold reducedSubsidy
  have : a * 20000 / 100000 ≥ 0 := Int.ediv_nonneg (by omega) (by omega)
  omega

theorem reducedSubsidy_exact (k : Nat) : reducedSubsidy (5 * (k : Int)) = 4 * (k : Int) := by
  unfold reducedSubsidy; omega

/-! ## Art. 38 — Movimentos judiciais -/

/-- Kinds of movement. -/
inductive Movimento | ordinario | extraordinario
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 38 n.os 1 and 2 (vigor 2020-01-01). The ordinary movement is made in July; any other movement
only for reasons of discipline or of need to fill vacancies, announced at least 30 days beforehand. -/
def movimentoValid (m : Movimento) (month : Nat) (announcedDaysBefore : Nat) (disciplina necessidadeVagas : Bool) : Bool :=
  match m with
  | .ordinario => decide (month = 7)
  | .extraordinario => (disciplina || necessidadeVagas) && decide (30 ≤ announcedDaysBefore)

theorem extraordinary_needs_reason (month d : Nat) :
    movimentoValid .extraordinario month d false false = false := by simp [movimentoValid]

/-! ## Art. 39 — Preparação dos movimentos -/

/-- Source: Lei 21/1985 [decreto] art. 39 n.º 2 (vigor 2020-01-01). A request lapses on a new request or on the carrying out of the movement
it was meant for. -/
def requestLapses (newRequest movementDone : Bool) : Bool := newRequest || movementDone

/-- Source: Lei 21/1985 [decreto] art. 39 n.º 3 (vigor 2020-01-01). A request counts for a movement if it arrived by 31 May (ordinary movement,
n.º 1 of art. 38) or at least 25 days before the CSM meeting (extraordinary movement, n.º 2 of art. 38). -/
def requestCounts (m : Movimento) (arrival : Law.Date) (meeting : Option Law.Date) (year : Nat) : Bool :=
  match m with
  | .ordinario => decide (arrival ≤ (⟨year, 5, 31⟩ : Law.Date))
  | .extraordinario =>
    match meeting with
    | some d => decide (arrival.toDays + 25 ≤ d.toDays)
    | none => false

/-- Source: Lei 21/1985 [decreto] art. 39 n.º 4 (vigor 2020-01-01). A withdrawal request is heeded if it is filed by the fifth dia útil after the
end of the deadline of n.º 3 (`diasUteisAfterDeadline` is the number of dias úteis elapsed). -/
def withdrawalHeeded (diasUteisAfterDeadline : Nat) : Bool := decide (diasUteisAfterDeadline ≤ 5)

theorem request_31_may : requestCounts .ordinario ⟨2025, 5, 31⟩ none 2025 = true ∧
    requestCounts .ordinario ⟨2025, 6, 1⟩ none 2025 = false := by decide

theorem extraordinary_25_days :
    requestCounts .extraordinario ⟨2025, 3, 6⟩ (some ⟨2025, 3, 31⟩) 2025 = true ∧
    requestCounts .extraordinario ⟨2025, 3, 7⟩ (some ⟨2025, 3, 31⟩) 2025 = false := by decide

/-! ## Art. 43 — Condições de transferência -/

/-- Source: Lei 21/1985 [decreto] art. 43 n.os 1 and 5 (vigor 2020-01-01). Transfer at the judge's request needs two years (24 months) since
the deliberation that nominated the judge to the previous post; the term does not apply to provision in newly created posts. -/
def transferAtRequest (monthsSinceNomination : Nat) (newlyCreatedPost : Bool) : Bool :=
  newlyCreatedPost || decide (24 ≤ monthsSinceNomination)

/-- Source: Lei 21/1985 [decreto] art. 43 n.º 2 (vigor 2020-01-01). After serving in a juízo local de competência genérica, a juiz de direito
cannot refuse the first placement in a different juízo. -/
def mayRefuseFirstPlacement (servedInGenericLocal : Bool) (placementInDifferentJuizo : Bool) : Bool :=
  !(servedInGenericLocal && placementInDifferentJuizo)

/-- Source: Lei 21/1985 [decreto] art. 43 n.º 3 (vigor 2020-01-01). A juiz with more than three
years of effective service, already placed in a specialised local court or a juízo central, cannot
request a post in a juízo local de competência genérica identified as of first appointment.

`effectiveDays`: days beyond the whole months. -/
def mayRequestFirstAppointmentGeneric (effectiveMonths effectiveDays : Nat)
    (placedSpecialisedOrCentral postIsFirstAppointment : Bool) : Bool :=
  !(moreThanMonths 36 effectiveMonths effectiveDays && placedSpecialisedOrCentral &&
    postIsFirstAppointment)

/-- With three years and twenty days the post is closed; with three years to the day it is not. -/
example : mayRequestFirstAppointmentGeneric 36 20 true true = false ∧
    mayRequestFirstAppointmentGeneric 36 0 true true = true := by decide

/-- Source: Lei 21/1985 [decreto] art. 43 n.º 4 (vigor 2020-01-01). Exceptional exchanges (permutas) may be authorised when they do not harm the
service or third-party rights, with equal conditions and burdens. -/
def permutaMayBeAuthorised (exceptional noHarmToService noHarmToThirdParties equalConditions : Bool) : Bool :=
  exceptional && noHarmToService && noHarmToThirdParties && equalConditions

theorem transfer_cliff : transferAtRequest 23 false = false ∧ transferAtRequest 24 false = true ∧
    transferAtRequest 0 true = true := by decide

/-! ## Art. 44 — Colocação e preferências -/

/-- Rank of a classification for ordering, higher is better. -/
def classRank : Classif → Nat
  | .muitoBom => 4 | .bomDistincao => 3 | .bom => 2 | .suficiente => 1 | .mediocre => 0

/-- Source: Lei 21/1985 [decreto] art. 44 n.º 2 (vigor 2020-01-01). Factors in decreasing order of preference: classificação de serviço, then
antiguidade (months of seniority). `true` when candidate 1 is preferred to candidate 2. -/
def preferred (c1 : Classif) (age1 : Nat) (c2 : Classif) (age2 : Nat) : Bool :=
  decide (classRank c2 < classRank c1) || (decide (classRank c1 = classRank c2) && decide (age2 < age1))

/-- Source: Lei 21/1985 [decreto] art. 44 n.º 3 (vigor 2020-01-01). In case of premente conveniência de serviço the CSM may place in a juízo
central or local de competência especializada juízes with less than five years (60 months) in a juízo local de competência genérica. -/
def mayPlaceBeforeFiveYears (premingConvenience : Bool) (monthsInGenericLocal : Nat) : Bool :=
  premingConvenience && decide (monthsInGenericLocal < 60)

/-- Source: Lei 21/1985 [decreto] art. 44 n.º 1 (vigor 2020-01-01). Placement prevails service needs, with least prejudice to personal and family
life: `serviceNeedsMet` is a judgment input and is the only mandatory condition; the prejudice is a ranking input. -/
def placementProper (serviceNeedsMet : Bool) : Bool := serviceNeedsMet

theorem preferred_irrefl (c : Classif) (a : Nat) : preferred c a c a = false := by
  simp [preferred]

theorem preferred_class_dominates (c1 c2 : Classif) (a1 a2 : Nat) (h : classRank c2 < classRank c1) :
    preferred c1 a1 c2 a2 = true := by simp [preferred, h]

theorem preferred_asymm (c1 c2 : Classif) (a1 a2 : Nat) :
    preferred c1 a1 c2 a2 = true → preferred c2 a2 c1 a1 = false := by
  simp only [preferred]
  intro h
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, Bool.and_eq_false_iff]
  omega

/-! ## Art. 45 — Nomeação para juízos de competência especializada -/

/-- Courts of art. 45 n.º 1 (a) to l)). -/
inductive Juizo
  | centralCivel | centralCriminal | instrucaoCriminal | familiaMenores | trabalho | comercio | execucao
  | propriedadeIntelectual | concorrencia | maritimo | execucaoPenas | centralInstrucaoCriminal
  | localSeccaoCivelCriminal
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 45 n.os 1 and 2 (vigor 2020-01-01). For the courts of n.º 1,
more than 10 years of service and at least Bom com distinção; for the juízos locais divided in civil
and criminal sections (n.º 2), more than five years and at least Bom. Specific training is only
preferred.

`serviceDays`: days beyond the whole months. -/
def eligible (j : Juizo) (serviceMonths serviceDays : Nat) (c : Classif) : Bool :=
  match j with
  | .localSeccaoCivelCriminal =>
      moreThanMonths 60 serviceMonths serviceDays && decide (2 ≤ classRank c)
  | _ => moreThanMonths 120 serviceMonths serviceDays && decide (3 ≤ classRank c)

/-- Ten years (n.º 1) or five years (n.º 2) and twenty days are more than ten or five years. -/
example : eligible .centralCivel 120 20 .bomDistincao = true ∧
    eligible .localSeccaoCivelCriminal 60 20 .bom = true ∧
    eligible .localSeccaoCivelCriminal 60 0 .bom = false := by decide

/-- Source: Lei 21/1985 [decreto] art. 45 n.º 1 (vigor 2020-01-01). Preference among eligible candidates for specific training in the
area of competence. -/
def hasPreference (specificTraining : Bool) : Bool := specificTraining

/-- Source: Lei 21/1985 [decreto] art. 45 n.º 4 (vigor 2020-01-01). Without eligible juízes the post is filled on an interim basis,
under art. 44 n.os 2 and 3. -/
def interimProvision (anyEligible : Bool) : Bool := !anyEligible

/-- Source: Lei 21/1985 [decreto] art. 45 n.º 5 (vigor 2020-01-01). An interim post is put to competition every two years (24 months) in the
movimentos judiciais; the interim may meanwhile apply if he meets the requirements. -/
def interimConcursoDue (monthsSinceInterim : Nat) : Bool := decide (24 ≤ monthsSinceInterim)

/-- Source: Lei 21/1985 [decreto] art. 45 n.º 5 (vigor 2020-01-01). During the interim period the interim may request his nomination if he
meets the requirements. -/
def interimMayRequestNomination (meetsRequirements : Bool) : Bool := meetsRequirements

/-- Outcome of losing the requirements (n.º 6). -/
inductive LossOutcome | concursoNextMovement | interimUntilExtraordinaryInspection
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 45 n.º 6 (vigor 2020-01-01). On losing the requirements the post goes to competition in the next
movement, unless the judge at once requests nomination as interim, in which case it is held that way until the extraordinary
inspection of the service rendered as interim in two years. -/
def lossOutcome (requestsInterimAtOnce : Bool) : LossOutcome :=
  if requestsInterimAtOnce then .interimUntilExtraordinaryInspection else .concursoNextMovement

/-- A judge with exactly 10 years of service, to the day, is not eligible for the n.º 1 courts, but
one with 121 months and Bom com distinção is; a Bom judge with 500 months is not. -/
theorem eligible_n1_cliffs :
    eligible .centralCivel 120 0 .muitoBom = false ∧
    eligible .centralCivel 121 0 .bomDistincao = true ∧
    eligible .centralCivel 500 0 .bom = false := by decide

/-- Eligibility for the n.º 1 courts implies eligibility for the n.º 2 juízos. -/
theorem eligible_n1_implies_n2 (j : Juizo) (m d : Nat) (c : Classif)
    (h : eligible j m d c = true) : eligible .localSeccaoCivelCriminal m d c = true := by
  cases j
    <;> cases c
    <;> simp [eligible, moreThanMonths, classRank] at h ⊢
    <;> omega

/-! ## Art. 47 — Concurso -/

/-- Source: Lei 21/1985 [decreto] art. 47 n.º 1 a) (vigor 1900-01-01). The CSM opens the curricular competition by aviso in the Diário
da República at least 90 days before the foreseeable date of vacancies. -/
def avisoInTime (aviso expectedVacancies : Law.Date) : Bool := decide (aviso.toDays + 90 ≤ expectedVacancies.toDays)

/-- Source: Lei 21/1985 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Unless the CSM decides otherwise, twice the number of vacancies is called. -/
def calledCount (vacancies : Nat) : Nat := 2 * vacancies

/-- Source: Lei 21/1985 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Only juízes de direito classified Muito bom or Bom com distinção, who declare
the wish to compete, are called (the most senior first). -/
def calledClass (c : Classif) (wants : Bool) : Bool := wants && decide (3 ≤ classRank c)

/-- Source: Lei 21/1985 [decreto] art. 47 n.os 2 and 3 (vigor 1900-01-01). Selection of `total` candidates from `availMB` Muito bom and `availBD`
Bom com distinção: target proportion one Bom com distinção for two Muito bom (BD share = total / 3, floor); if one class is short,
the other fills the gap. Result (muito bom, bom com distinção). -/
def selection (total availMB availBD : Nat) : Nat × Nat :=
  let bdT := total / 3
  let mbT := total - bdT
  let mb0 := min mbT availMB
  let bd0 := min bdT availBD
  let bd := bd0 + min (total - mb0 - bd0) (availBD - bd0)
  let mb := mb0 + min (total - mb0 - bd) (availMB - mb0)
  (mb, bd)

theorem selection_total_le (t a b : Nat) : (selection t a b).1 + (selection t a b).2 ≤ t := by
  simp only [selection]; omega

theorem selection_avail_le (t a b : Nat) : (selection t a b).1 ≤ a ∧ (selection t a b).2 ≤ b := by
  simp only [selection]; omega

/-- If enough candidates exist in total, the full number is selected. -/
theorem selection_total_eq (t a b : Nat) (h : t ≤ a + b) : (selection t a b).1 + (selection t a b).2 = t := by
  simp only [selection]; omega

/-- With plenty of both classes the proportion is 2 to 1 for multiples of 3. -/
theorem selection_proportion (k : Nat) : selection (3 * k) (3 * k) (3 * k) = (2 * k, k) := by
  simp only [selection]
  have : 3 * k / 3 = k := by omega
  simp only [this]
  apply Prod.ext <;> simp <;> omega

/-- Without Muito bom candidates all places go to Bom com distinção, and vice versa (n.º 3). -/
theorem selection_vice_versa (t b : Nat) (h : t ≤ b) : selection t 0 b = (0, t) ∧ selection t b 0 = (t, 0) := by
  constructor <;> (simp only [selection]; apply Prod.ext <;> simp <;> omega)

/-! ## Art. 47-A — Avaliação curricular e graduação (acesso à Relação) -/

/-- Seats of the jury of art. 47-A (besides the president). -/
inductive Seat47A | vicePresidenteCSM | desembargadorCSM | naoMagistradoCSM
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 47-A n.º 1 (vigor 1900-01-01). Vogais of the jury: if the president of the CSM does not delegate,
the vice-president, one desembargador member and three non-magistrate members; if he delegates (to the vice-president, who then
presides), two desembargador members and three non-magistrate members. -/
def vogais47A (presidentDelegates : Bool) : List Seat47A :=
  if presidentDelegates then
    [.desembargadorCSM, .desembargadorCSM, .naoMagistradoCSM, .naoMagistradoCSM, .naoMagistradoCSM]
  else
    [.vicePresidenteCSM, .desembargadorCSM, .naoMagistradoCSM, .naoMagistradoCSM, .naoMagistradoCSM]

/-- Source: Lei 21/1985 [decreto] art. 47-A n.º 4 and art. 52 n.º 4 (vigor 1900-01-01). Simple majority of the votes cast, the president
having the casting vote ("voto de qualidade"): `inFavour` and `against` count all votes, including the president's, who votes in
favour or against (`presidentInFavour`). A tie is decided by the president's side. -/
def majorityDecision (inFavour against : Nat) (presidentInFavour : Bool) : Bool :=
  decide (against < inFavour) || (decide (inFavour = against) && presidentInFavour)

/-- Source: Lei 21/1985 [decreto] art. 47-A n.º 3 (vigor 1900-01-01). The CSM's deliberation on the projected graduation must be reasoned
("fundamentada") when it disagrees with the jury's opinion on a candidate. -/
def graduationDeliberationValid (disagreesWithJury reasoned : Bool) : Bool := !disagreesWithJury || reasoned

/-- With a delegation the vice-president presides and is not a vogal; either way there are five vogais, three of them not magistrates. -/
theorem vogais47A_shape (d : Bool) :
    (vogais47A d).length = 5 ∧ (vogais47A d).count .naoMagistradoCSM = 3 := by
  cases d <;> decide

theorem vogais47A_desembargadores (d : Bool) :
    (vogais47A d).count .desembargadorCSM = (if d then 2 else 1) := by
  cases d <;> decide

/-- The jury of art. 47-A (president + 5 vogais) has an even number of members, so ties occur and the casting vote matters:
with a 3-3 split the result is the president's side. -/
theorem casting_vote_decides_ties (n : Nat) (p : Bool) : majorityDecision n n p = p := by
  cases p <;> simp [majorityDecision]

theorem majority_strict (a b : Nat) (p : Bool) (h : b < a) : majorityDecision a b p = true := by
  simp [majorityDecision, h]

theorem majority_lost (a b : Nat) (p : Bool) (h : a < b) : majorityDecision a b p = false := by
  have h1 : ¬ b < a := by omega
  have h2 : a ≠ b := by omega
  simp [majorityDecision, h1, h2]

/-! ## Art. 48 — Preenchimento de vagas (acesso à Relação) -/

/-- Source: Lei 21/1985 [decreto] art. 48 n.º 1 (vigor 1900-01-01). The CSM fixes the validity of the graduation, between one and three
years. -/
def graduationPeriodOk (years : Nat) : Bool := decide (1 ≤ years) && decide (years ≤ 3)

/-- Source: Lei 21/1985 [decreto] art. 48 n.º 1 (vigor 1900-01-01). A vacancy is covered by the graduation if it occurs within the validity
period (counted in months from the graduation, the end of the period included). -/
def graduationCovers (monthsSinceGraduation periodYears : Nat) : Bool :=
  graduationPeriodOk periodYears && decide (monthsSinceGraduation ≤ 12 * periodYears)

/-- Source: Lei 21/1985 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Placement is by competition in the movements after the graduation, only
while the time limit resulting from art. 46 n.º 3 (an input, not in this batch) has not run out and when, on the occasion of the
movement, vacancies of juízes desembargadores exist and need to be filled. -/
def placementByConcurso (withinArt46Limit vacancyExists needsProvision : Bool) : Bool :=
  withinArt46Limit && vacancyExists && needsProvision

/-- Source: Lei 21/1985 [decreto] art. 48 n.º 3 (vigor 1900-01-01). The application may cover all the jurisdictional sections or any of
the existing sections of specialisation (a non-empty list of sections that exist). -/
def sectionRequestValid (requested existing : List Nat) : Bool :=
  !requested.isEmpty && requested.all (fun x => existing.contains x)

/-- Source: Lei 21/1985 [decreto] art. 48 n.º 4 (vigor 1900-01-01). Placement in a specialisation section prefers the candidate with
effective service as juiz de direito in the corresponding jurisdiction (more months preferred; "preferencialmente" is a
preference, not a requirement). `true` when candidate 1 is preferred. -/
def sectionPreferred (monthsInJurisdiction1 monthsInJurisdiction2 : Nat) : Bool :=
  decide (monthsInJurisdiction2 < monthsInJurisdiction1)

theorem graduationCovers_cliff :
    graduationCovers 36 3 = true ∧ graduationCovers 37 3 = false ∧ graduationCovers 0 4 = false := by decide

theorem graduation_never_longer_than_36_months (m y : Nat) (h : graduationCovers m y = true) : m ≤ 36 := by
  simp only [graduationCovers, graduationPeriodOk, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Art. 51 — Concurso de acesso ao Supremo Tribunal de Justiça -/

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 1 (vigor 2025-07-25). The aviso opening the competition is published at least 90 days
before the foreseeable date of the vacancies, or within the 8 days after they occur (`occurred`). -/
def avisoInTime51 (aviso expectedVacancies : Law.Date) (occurred : Option Law.Date) : Bool :=
  decide (aviso.toDays + 90 ≤ expectedVacancies.toDays) ||
  (match occurred with
   | some o => decide (o.toDays ≤ aviso.toDays) && decide (aviso.toDays ≤ o.toDays + 8)
   | none => false)

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 2 (vigor 2025-07-25). Necessary candidates: juízes desembargadores in the upper third of the
seniority list at the opening date who do not renounce. Position `pos` is 1-based in a list of `size`; the upper third is read as
the first ceiling(size/3) places (the statute does not say how to round). -/
def necessaryCandidate (pos size : Nat) (renounces : Bool) : Bool :=
  decide (1 ≤ pos) && decide (pos ≤ (size + 2) / 3) && !renounces

/-- The same, with the third rounded down. -/
def necessaryCandidateFloor (pos size : Nat) (renounces : Bool) : Bool :=
  decide (1 ≤ pos) && decide (pos ≤ size / 3) && !renounces

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 3 a) (vigor 2025-07-25). A procurador-geral-adjunto may compete voluntarily if he asks, has
seniority at least that of the most junior judge of n.º 2 and the classification Muito bom or Bom com distinção. -/
def voluntaryPGA (requests : Bool) (seniorityMonths juniorNecessarySeniorityMonths : Nat) (c : Classif) : Bool :=
  requests && decide (juniorNecessarySeniorityMonths ≤ seniorityMonths) && decide (3 ≤ classRank c)

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 3 b) (vigor 2025-07-25). A jurist of merit may compete if he asks and has at least 30 years
(360 months) of professional activity exclusively or successively in university teaching or advocacy. -/
def voluntaryJurista (requests : Bool) (monthsTeaching monthsAdvocacy : Nat) : Bool :=
  requests && decide (360 ≤ monthsTeaching + monthsAdvocacy)

/-- Source: Lei 21/1985 [decreto] art. 51 n.os 4 and 5 (vigor 2025-07-25). The applications (and the PGR's transmission of curricular data
for PGAs) are due within twenty days counted from the publication of the aviso. -/
def requestInTime51 (published submitted : Law.Date) : Bool := decide (submitted.toDays ≤ published.toDays + 20)

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 4 (vigor 2025-07-25). A necessary candidate who files no application in time is deemed to
renounce the promotion. -/
def deemedRenounced (necessary : Bool) (filedInTime : Bool) : Bool := necessary && !filedInTime

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 6 (vigor 2025-07-25). Jurists (n.º 3 b)) must cease public party-political activity on
being notified of admission to the second phase; so such activity is allowed unless a jurist has been notified. -/
def partyActivityAllowed (isJurista notifiedOfAdmission : Bool) : Bool := !(isJurista && notifiedOfAdmission)

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 7 (vigor 2025-07-25). If, after the first phase, the renunciations exceed one fifth of the
candidates, the CSM calls once, for 10 days, the next juízes desembargadores on the list, as many as the renunciations. Returns
the number called (0 when renunciations are at most a fifth). -/
def extraCalled (renunciations candidates : Nat) : Nat :=
  if candidates < 5 * renunciations then renunciations else 0

/-- Duration in days of the extra call of n.º 7. -/
def extraCallDays : Nat := 10

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 8 (vigor 2025-07-25). In the first phase the CSM excludes liminarly the candidates of
n.º 3 who do not meet the legal requirements. -/
def excludedLiminarly (isVoluntary meetsRequirements : Bool) : Bool := isVoluntary && !meetsRequirements

/-- Source: Lei 21/1985 [decreto] art. 51 n.º 9 (vigor 2025-07-25). Even after admission, a jurist (n.º 3 b)) may be excluded by the CSM on
the jury's reasoned proposal for objective lack of legal requirements or of merit. -/
def excludedAfterAdmission (isJurista juryProposes objectiveLackOfRequirements objectiveLackOfMerit : Bool) : Bool :=
  isJurista && juryProposes && (objectiveLackOfRequirements || objectiveLackOfMerit)

theorem extraCalled_cliff : extraCalled 2 10 = 0 ∧ extraCalled 3 10 = 3 ∧ extraCalled 0 0 = 0 := by decide

theorem extraCalled_zero_or_all (r c : Nat) : extraCalled r c = 0 ∨ extraCalled r c = r := by
  unfold extraCalled; split <;> simp

/-- The two roundings of "terço superior" differ whenever the list size is not a multiple of 3 (e.g. 4 desembargadores: position 2 is
necessary only under the ceiling reading). -/
theorem upper_third_roundings_differ :
    necessaryCandidate 2 4 false = true ∧ necessaryCandidateFloor 2 4 false = false := by decide

theorem upper_third_agree_on_multiples (k pos : Nat) (r : Bool) :
    necessaryCandidate pos (3 * k) r = necessaryCandidateFloor pos (3 * k) r := by
  unfold necessaryCandidate necessaryCandidateFloor
  have : (3 * k + 2) / 3 = 3 * k / 3 := by omega
  rw [this]

theorem avisoInTime51_cliff :
    avisoInTime51 ⟨2025, 1, 1⟩ ⟨2025, 4, 1⟩ none = true ∧
    avisoInTime51 ⟨2025, 1, 2⟩ ⟨2025, 4, 1⟩ none = false ∧
    avisoInTime51 ⟨2025, 1, 9⟩ ⟨2025, 4, 1⟩ (some ⟨2025, 1, 1⟩) = true ∧
    avisoInTime51 ⟨2025, 1, 10⟩ ⟨2025, 4, 1⟩ (some ⟨2025, 1, 1⟩) = false := by decide

/-! ## Art. 52 — Avaliação curricular, graduação e preenchimento de vagas (acesso ao STJ) -/

/-- Seats of the jury of art. 52 n.º 2. -/
inductive Seat52
  | presidenteCSM | vicePresidenteCSM | naoMagistradoCSM | membroCSMP | professorCatedratico | advogadoCSOA
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 52 n.º 2 (vigor 2025-07-25). Composition of the jury: the president of the CSM presides; the vogais are
the vice-president of the CSM, a non-magistrate member of the CSM, a member of the CSMP, a professor catedrático of Law and an
advogado with functions in the Conselho Superior da Ordem dos Advogados. -/
def jury52 : List Seat52 :=
  [.presidenteCSM, .vicePresidenteCSM, .naoMagistradoCSM, .membroCSMP, .professorCatedratico, .advogadoCSOA]

/-- Who presides the jury. -/
inductive Presiding | presidente | vicePresidente | juizConselheiroIndicado
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 52 n.º 3 (vigor 2025-07-25). The president of the CSM, when impeded, is replaced by the
vice-president, who, in the same case (read: when the vice-president is also impeded), is replaced by a judge of the STJ indicated
by the CSM. -/
def presiding52 (presidentImpeded vicePresidentImpeded : Bool) : Presiding :=
  if !presidentImpeded then .presidente
  else if !vicePresidentImpeded then .vicePresidente
  else .juizConselheiroIndicado

/-- Source: Lei 21/1985 [decreto] art. 52 n.º 6 (vigor 2025-07-25). Each law school indicates a professor within 20 dias úteis of the
CSM's request. -/
def indicationInTime (diasUteisSinceRequest : Nat) : Bool := decide (diasUteisSinceRequest ≤ 20)

/-- Result of distributing vacancies: (desembargadores, procuradores-gerais-adjuntos, juristas). -/
abbrev Allocation := Nat × Nat × Nat

/-- Source: Lei 21/1985 [decreto] art. 52 n.º 8 (vigor 2025-07-25). Distribution of `n` vacancies "sucessivamente" in blocks of five: three
for desembargadores, one for a PGA, one for a jurist. In a final incomplete block the places are taken in that order. Vacancies of
the PGA slot not filled (`availPGA` candidates) go to desembargadores (d); vacancies of the jurist slot not filled (`availJur`
candidates) cannot be filled by others (e), so they are lost. Returns the number of vacancies given to each class. -/
def allocate (n availPGA availJur : Nat) : Allocation :=
  let blocks := n / 5
  let r := n % 5
  let des0 := 3 * blocks + min r 3
  let pga0 := blocks + (if r = 4 then 1 else 0)
  let jur0 := blocks
  let pga := min pga0 availPGA
  let jur := min jur0 availJur
  (des0 + (pga0 - pga), pga, jur)

/-- Source: Lei 21/1985 [decreto] art. 52 n.º 9 (vigor 2025-07-25). The number of juízes conselheiros appointed as jurists may not exceed
one fifth of the legal staff (quadro legal). -/
def juristQuotaOk (juristsInPost quadroLegal : Nat) : Bool := decide (5 * juristsInPost ≤ quadroLegal)

theorem jury52_size : jury52.length = 6 := by decide

/-- The jury of art. 52 has six members, so ties are possible and `majorityDecision` (n.º 4) gives the casting vote to the president. -/
theorem jury52_tie_possible : majorityDecision 3 3 false = false ∧ majorityDecision 3 3 true = true := by decide

theorem presiding52_chain :
    presiding52 false true = .presidente ∧ presiding52 true false = .vicePresidente ∧
    presiding52 true true = .juizConselheiroIndicado := by decide

theorem allocate_le (n a j : Nat) : (allocate n a j).1 + (allocate n a j).2.1 + (allocate n a j).2.2 ≤ n := by
  simp only [allocate]
  by_cases h : n % 5 = 4 <;> simp only [h, if_true, if_false] <;> omega

/-- Jurists never get more than one vacancy in five (rounded down), and jurist vacancies not filled are lost. -/
theorem allocate_jurist_bound (n a j : Nat) : (allocate n a j).2.2 ≤ n / 5 := by
  simp only [allocate]; omega

theorem allocate_lost_jurist (n a : Nat) : (allocate n a 0).1 + (allocate n a 0).2.1 + (allocate n a 0).2.2 + n / 5 ≤ n := by
  simp only [allocate]
  by_cases h : n % 5 = 4 <;> simp only [h, if_true, if_false] <;> omega

/-- With plenty of candidates, a block of five is split 3-1-1. -/
theorem allocate_block (k : Nat) : allocate (5 * k) k k = (3 * k, k, k) := by
  simp only [allocate]
  have h1 : 5 * k / 5 = k := by omega
  have h2 : 5 * k % 5 = 0 := by omega
  simp [h1, h2]

/-- If no PGA applies, all the PGA vacancies go to desembargadores: nothing is lost except the jurist slots. -/
theorem allocate_no_pga (k : Nat) : allocate (5 * k) 0 k = (4 * k, 0, k) := by
  simp only [allocate]
  have h1 : 5 * k / 5 = k := by omega
  have h2 : 5 * k % 5 = 0 := by omega
  simp [h1, h2]
  omega

/-- Without jurists a block of five yields only four appointments: the fifth vacancy stays unfilled (e)). -/
theorem allocate_no_jurist (k : Nat) : allocate (5 * k) k 0 = (3 * k, k, 0) := by
  simp only [allocate]
  have h1 : 5 * k / 5 = k := by omega
  have h2 : 5 * k % 5 = 0 := by omega
  simp [h1, h2]

/-! ## Art. 53 — Requisitos da posse -/

/-- Source: Lei 21/1985 [decreto] art. 53 n.os 3 and 4 (vigor 1900-01-01). Last day to take posse: without a special period, 10 days
starting the day after publication of the nomination in the Diário da República (so the last day is publication + 10; calendar days,
the statute does not say dias úteis). The CSM may extend the period in justified cases (`extensionDays`, only if it grants it). -/
def posseDeadline (published : Law.Date) (specialDays : Option Nat) (extensionDays : Nat) (csmGrantsExtension : Bool) : Law.Date :=
  published.addDays (specialDays.getD 10 + (if csmGrantsExtension then extensionDays else 0))

/-- Source: Lei 21/1985 [decreto] art. 53 n.º 3 (vigor 1900-01-01). Posse is taken within the deadline. -/
def posseInTime (published taken : Law.Date) (specialDays : Option Nat) (extensionDays : Nat) (csmGrants : Bool) : Bool :=
  decide (taken.toDays ≤ (posseDeadline published specialDays extensionDays csmGrants).toDays)

/-- Source: Lei 21/1985 [decreto] art. 53 n.os 1 and 4 (vigor 1900-01-01). Posse is taken personally and at the court where the magistrate
will serve, unless the CSM authorises or determines another place. -/
def posseFormValid (personally atCourtOfService csmAllowsElsewhere : Bool) : Bool :=
  personally && (atCourtOfService || csmAllowsElsewhere)

theorem posse_default_ten_days :
    posseInTime ⟨2025, 3, 1⟩ ⟨2025, 3, 11⟩ none 0 false = true ∧
    posseInTime ⟨2025, 3, 1⟩ ⟨2025, 3, 12⟩ none 0 false = false := by decide

theorem posse_extension_only_if_granted (p : Law.Date) (s : Option Nat) (e : Nat) :
    posseDeadline p s e false = p.addDays (s.getD 10) := by
  simp [posseDeadline]

/-! ## Art. 54 — Falta de posse -/

/-- Consequence of failing to take posse. -/
inductive Consequence54
  | none
  | nominationAnnulledAndBarred (barMonths : Nat)
  | abandonoDeLugar
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 54 n.º 3 (vigor 1900-01-01). The justification is requested within ten days of the end of the
fact that made posse impossible. -/
def justificationRequestInTime (impedimentEnded requested : Law.Date) : Bool :=
  decide (requested.toDays ≤ impedimentEnded.toDays + 10)

/-- Source: Lei 21/1985 [decreto] art. 54 n.os 1 and 2 (vigor 1900-01-01). Failure to take posse in time: if justified (accepted and
requested in time) nothing follows; if unjustified at the first nomination, the nomination is annulled without formalities and the
person cannot be named to the same post for two years (24 months); in the other cases it counts as abandono de lugar. -/
def faltaDePosse (tookPosseInTime firstNomination justificationAccepted requestedInTime : Bool) : Consequence54 :=
  if tookPosseInTime || (justificationAccepted && requestedInTime) then .none
  else if firstNomination then .nominationAnnulledAndBarred 24
  else .abandonoDeLugar

/-- Source: Lei 21/1985 [decreto] art. 54 n.º 1 (vigor 1900-01-01). While the two-year bar runs the person cannot be named to the same
post. -/
def barredFromSamePost (monthsSinceAnnulment : Nat) : Bool := decide (monthsSinceAnnulment < 24)

theorem falta_cases :
    faltaDePosse false true false false = .nominationAnnulledAndBarred 24 ∧
    faltaDePosse false false false false = .abandonoDeLugar ∧
    faltaDePosse false true true true = .none := by decide

/-- A justification that is accepted but requested late does not save the magistrate: the lateness alone has the effect of the
unjustified failure. -/
theorem late_justification_useless (f : Bool) :
    faltaDePosse false f true false ≠ .none := by
  cases f <;> simp [faltaDePosse]

/-! ## Art. 62 — Autorização das comissões de serviço -/

/-- Source: Lei 21/1985 [decreto] art. 62 n.os 1 and 2 (vigor 1900-01-01). Nomination to a comissão de serviço requires prior CSM
authorisation, which can be given only to magistrates with at least five years (60 months) of effective service. -/
def mayBeAuthorised (effectiveServiceMonths : Nat) : Bool := decide (60 ≤ effectiveServiceMonths)

/-- Source: Lei 21/1985 [decreto] art. 62 n.º 3 (vigor 1900-01-01). The CSM authorises when the functions either do not imply serious
prejudice to the service or represent a relevant public interest, and in any case do not harm the image of independence or the
prestige of the judiciary. -/
def csmAuthorises (seriousPrejudice relevantPublicInterest harmsImage : Bool) : Bool :=
  (!seriousPrejudice || relevantPublicInterest) && !harmsImage

/-- Alternative reading of n.º 3: "em qualquer caso" qualifies only the second limb (public interest), so no-serious-prejudice alone
suffices. -/
def csmAuthorisesNarrow (seriousPrejudice relevantPublicInterest harmsImage : Bool) : Bool :=
  !seriousPrejudice || (relevantPublicInterest && !harmsImage)

/-- Authorisation of a comissão de serviço: both the time requirement and the n.º 3 condition. -/
def authorised (effectiveServiceMonths : Nat) (seriousPrejudice relevantPublicInterest harmsImage : Bool) : Bool :=
  mayBeAuthorised effectiveServiceMonths && csmAuthorises seriousPrejudice relevantPublicInterest harmsImage

theorem authorised_needs_five_years (m : Nat) (a b c : Bool) (h : authorised m a b c = true) : 60 ≤ m := by
  simp only [authorised, mayBeAuthorised, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1

/-- The two readings of n.º 3 differ exactly when there is no serious prejudice but the functions harm the image of the judiciary. -/
theorem authorisation_readings_differ (a b c : Bool) :
    csmAuthorises a b c ≠ csmAuthorisesNarrow a b c ↔ (a = false ∧ c = true) := by
  cases a <;> cases b <;> cases c <;> decide

theorem authorisation_wide_implies_narrow (a b c : Bool) :
    csmAuthorises a b c = true → csmAuthorisesNarrow a b c = true := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## Art. 63 — Prazo das comissões de serviço -/

/-- Kinds of commission by how the term is fixed. -/
inductive CommissionKind
  | ordinary
  | international
  | alongsideJudge (mandateMonths : Option Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 63 n.os 1, 4 and 5 (vigor 1900-01-01). Term in months of one period. Without a special provision it
is three years (36 months); international commissions last as long as the activity (`none`: not fixed in advance); commissions
alongside a judge (art. 61 n.º 2 h)) last for the judge's mandate when that is limited by law, otherwise the n.º 1 default
applies. -/
def commissionTerm (k : CommissionKind) (specialProvision : Option Nat) : Option Nat :=
  match k with
  | .ordinary => some (specialProvision.getD 36)
  | .international => none
  | .alongsideJudge m => some (m.getD (specialProvision.getD 36))

/-- Source: Lei 21/1985 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Renewal after `periodsServed` periods: the first renewal is allowed
(one period served); a further renewal only exceptionally, for relevant public interest. -/
def mayRenew (periodsServed : Nat) (relevantPublicInterest : Bool) : Bool :=
  decide (periodsServed = 1) || (decide (periodsServed = 2) && relevantPublicInterest)

/-- Source: Lei 21/1985 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Maximum duration, in months, of an ordinary commission with the
default term of 36 months. -/
def maxOrdinaryMonths (exceptionalRenewal : Bool) : Nat := if exceptionalRenewal then 108 else 72

/-- Source: Lei 21/1985 [decreto] art. 63 n.os 2 and 3 (vigor 1900-01-01). A new commission may not start before three years (36 months)
after the end of the last period if the magistrate served six consecutive years (72 months), unless the CSM authorises it
exceptionally for public interest with reasons (n.º 3). -/
def newCommissionAllowed (consecutiveMonthsServed monthsSinceEnd : Nat) (csmAuthorisesExceptionally : Bool) : Bool :=
  decide (consecutiveMonthsServed < 72) || decide (36 ≤ monthsSinceEnd) || csmAuthorisesExceptionally

/-- Source: Lei 21/1985 [decreto] art. 63 n.º 6 (vigor 1900-01-01). Time in a commission under art. 61 n.os 2 and 3 counts as effective
service in the function; for other commissions the article says nothing. -/
def countsAsEffectiveService (underArt61n2or3 : Bool) : Bool := underArt61n2or3

theorem commission_default : commissionTerm .ordinary none = some 36 ∧ commissionTerm .international none = none := by decide

theorem renewal_chain : mayRenew 1 false = true ∧ mayRenew 2 false = false ∧ mayRenew 2 true = true ∧ mayRenew 3 true = false := by decide

/-- Even with the exceptional third period an ordinary commission ends after 9 years, and after any two ordinary periods
(six consecutive years) the n.º 2 bar already applies: only an exceptional authorisation allows a new commission earlier. -/
theorem cooling_off_after_two_periods :
    newCommissionAllowed 72 35 false = false ∧ newCommissionAllowed 72 36 false = true ∧
    newCommissionAllowed 72 0 true = true ∧ newCommissionAllowed 71 0 false = true := by decide

/-! ## Art. 64-B — Magistrados jubilados -/

/-- Source: Lei 21/1985 [decreto] art. 64-B n.os 1 to 3 (vigor 1900-01-01). The CSM may order a retired magistrate to serve if there is a
relevant interest for the service, the intention was made public and the magistrate was heard; the magistrate may, for justified
reasons, ask to be excused, and is then excused. Returns whether the nomination can proceed against the magistrate. -/
def jubiladoNominationValid (relevantInterest published heard excuseRequested excuseJustified : Bool) : Bool :=
  relevantInterest && published && heard && !(excuseRequested && excuseJustified)

/-- Source: Lei 21/1985 [decreto] art. 64-B n.º 4 (vigor 1900-01-01). The nomination is a comissão de serviço for one year (12 months),
renewable for an equal period. The text does not say how many times: `renewals` is the number of renewals chosen. -/
def jubiladoMonths (renewals : Nat) : Nat := 12 * (1 + renewals)

theorem jubilado_first_term : jubiladoMonths 0 = 12 ∧ jubiladoMonths 1 = 24 := by decide

/-- A request to be excused blocks the nomination only if the reasons are justified. -/
theorem jubilado_excuse_needs_justification :
    jubiladoNominationValid true true true true true = false ∧
    jubiladoNominationValid true true true true false = true := by decide

/-! ## Art. 66 — Incapacidade -/

/-- Source: Lei 21/1985 [decreto] art. 66 n.º 1 (vigor 1900-01-01). Incapacity: debility of the physical or intellectual faculties,
manifested in the normal exercise of the function, that prevents continuing it without grave disturbance of justice or of the
services (the three facts are inputs, the assessment is a judgment). -/
def incapacitated (weaknessManifestedInFunction cannotContinueWithoutGraveDisturbance : Bool) : Bool :=
  weaknessManifestedInFunction && cannotContinueWithoutGraveDisturbance

/-- Source: Lei 21/1985 [decreto] art. 66 n.os 2 and 3 (vigor 1900-01-01). After notification the magistrate has 30 days either to ask
for retirement or to present observations; once the period has run without a retirement request, the CSM may, by reasoned
deliberation, promote the medical examination. Presenting observations does not prevent it (`observations` is ignored). -/
def csmMayPromoteExam (daysSinceNotification : Nat) (requestedRetirement _observations reasoned : Bool) : Bool :=
  decide (30 < daysSinceNotification) && !requestedRetirement && reasoned

/-- Source: Lei 21/1985 [decreto] art. 66 n.º 6 (vigor 1900-01-01). The CSM may order the immediate suspension of a magistrate in the
situation of n.º 1 whose incapacity especially justifies it. -/
def mayOrderSuspension (incapacityFound especiallyJustifies : Bool) : Bool := incapacityFound && especiallyJustifies

/-- Source: Lei 21/1985 [decreto] art. 66 n.º 7 (vigor 1900-01-01). The suspension has no effect on the remuneration received. -/
def payDuringSuspension (pay : Int) : Int := pay

theorem exam_cliff :
    csmMayPromoteExam 30 false false true = false ∧ csmMayPromoteExam 31 false false true = true ∧
    csmMayPromoteExam 31 true false true = false ∧ csmMayPromoteExam 31 false true true = true := by decide

/-- Retirement request is the only thing that stops the CSM; observations are irrelevant. -/
theorem observations_irrelevant (d : Nat) (r o1 o2 re : Bool) :
    csmMayPromoteExam d r o1 re = csmMayPromoteExam d r o2 re := by
  simp [csmMayPromoteExam]

end Law.Acts.Lei_21_1985.P001
