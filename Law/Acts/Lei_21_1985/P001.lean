import Law.Common
import Law.Justica.Magistrados

/-!
# Lei n.º 21/85 (Estatuto dos Magistrados Judiciais), batch 001

## Formalized (ctx `decreto`)
arts. 7, 12, 15, 20, 25, 27, 29, 32-A, 38, 39, 43, 44, 45, 47.

## Modelling choices and readings
* Years of service and periods are in months, short deadlines in days; money in cents; rates in milli-percent.
  Money parameters (remuneração base, remuneração do juiz colocado no juízo) are inputs.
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
* Art. 29: "um quinto e a totalidade" are inclusive bounds. "30 dias seguidos ou 90 interpolados" is read as
  more than 30 consecutive or more than 90 interpolated within one judicial year.
* Art. 32-A n.º 2: the 20 % reduction is applied with floor division in cents.
* Art. 39: the "prazo" of n.º 3 ends on 31 May (inclusive) for the July movement and 25 days before the meeting
  for extraordinary ones; the withdrawal deadline of n.º 4 is counted in dias úteis, which is an input.
* Art. 45 n.º 1 "preferencialmente com formação específica" is a preference, not a requirement; it is not a condition of
  eligibility. n.º 3 (extension by decreto-lei) is not modelled. n.º 5-6 are given as outcomes.
* Art. 47: "o dobro" of the vacancies is called; the 1:2 ratio of Bom com distinção to Muito bom is applied to the
  number called with floor division on the Bom com distinção share (the statute does not say how to round); the
  selection by seniority inside each class is not modelled.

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

/-- Source: Lei 21/1985 [decreto] art. 12 e) (vigor 1900-01-01). A long-duration leave lasts more than one year (12 months)
and less than 15 years (180 months). -/
def longaDuracaoOk (months : Nat) : Bool := decide (12 < months) && decide (months < 180)

/-- Source: Lei 21/1985 [decreto] art. 12 a) (vigor 1900-01-01). Leave "até um ano" lasts at most 12 months. -/
def ateUmAnoOk (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: Lei 21/1985 [decreto] art. 12 (vigor 1900-01-01). Whether a duration in months is admissible for the modality:
only a) and e) have a bound in the article. -/
def duracaoAdmissivel : Licenca → Nat → Bool
  | .ateUmAno, m => ateUmAnoOk m
  | .longaDuracao, m => longaDuracaoOk m
  | _, _ => true

/-- The durations of a) and e) are disjoint and a 12-month leave is a) and never e); there is no gap only at 12 months
for a) and none for e). -/
theorem ateUmAno_longaDuracao_disjoint (m : Nat) : ¬ (ateUmAnoOk m = true ∧ longaDuracaoOk m = true) := by
  simp [ateUmAnoOk, longaDuracaoOk]; omega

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
def repAmount (c : Cargo) (baseCents : Cents) : Option Int := (repRate c).map (Law.scaled baseCents)

theorem rep_stj_double (b : Cents) : repAmount .presidenteSTJ b = some (b * 20000) ∧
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
def accumulationAmountOk (amount remunerationOfPlaced : Cents) : Bool :=
  decide (remunerationOfPlaced ≤ 5 * amount) && decide (amount ≤ remunerationOfPlaced)

theorem accumulation_cliffs :
    accumulationPaid 30 90 = false ∧ accumulationPaid 31 0 = true ∧ accumulationPaid 0 91 = true := by decide

theorem accumulation_bounds_nonempty (r : Cents) (h : 0 ≤ r) : ∃ a, accumulationAmountOk a r = true :=
  ⟨r, by simp [accumulationAmountOk]; omega⟩

/-! ## Art. 32-A — Redução remuneratória -/

/-- Source: Lei 21/1985 [decreto] art. 32-A n.º 1 (vigor 1900-01-01). Components reduced as the Orçamento do Estado sets: `rate` is that
reduction in milli-percent (input). -/
def reducedByOE (component : Cents) (rate : Rate) : Cents := component - component * rate / 100000

/-- Source: Lei 21/1985 [decreto] art. 32-A n.º 2 (vigor 1900-01-01). The subsídios de fixação and de compensação are reduced by 20 %. -/
def reducedSubsidy (amount : Cents) : Cents := amount - amount * 20000 / 100000

theorem reducedSubsidy_le (a : Cents) (h : 0 ≤ a) : reducedSubsidy a ≤ a := by
  unfold reducedSubsidy; omega

theorem reducedSubsidy_exact (k : Nat) : reducedSubsidy (5 * k) = 4 * k := by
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

/-- Source: Lei 21/1985 [decreto] art. 43 n.º 3 (vigor 2020-01-01). A juiz with more than three years (36 months) of effective service, already
placed in a specialised local court or a juízo central, cannot request a post in a juízo local de competência genérica that the CSM
identified as of first appointment. -/
def mayRequestFirstAppointmentGeneric (effectiveMonths : Nat) (placedSpecialisedOrCentral : Bool) (postIsFirstAppointment : Bool) : Bool :=
  !(decide (36 < effectiveMonths) && placedSpecialisedOrCentral && postIsFirstAppointment)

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

/-- Source: Lei 21/1985 [decreto] art. 45 n.os 1 and 2 (vigor 2020-01-01). Eligibility for appointment: for the courts of n.º 1 more than
10 years (120 months) of service and classification at least Bom com distinção; for the juízos locais divided in civil and criminal
sections (n.º 2) more than five years (60 months) and at least Bom. Specific training is only preferred (n.º 1), not required. -/
def eligible (j : Juizo) (serviceMonths : Nat) (c : Classif) : Bool :=
  match j with
  | .localSeccaoCivelCriminal => decide (60 < serviceMonths) && decide (2 ≤ classRank c)
  | _ => decide (120 < serviceMonths) && decide (3 ≤ classRank c)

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

/-- A judge with exactly 10 years of service is not eligible for the n.º 1 courts (more than 10 years), but one with 121 months and
Bom com distinção is; a Bom judge is never eligible for them. -/
theorem eligible_n1_cliffs :
    eligible .centralCivel 120 .muitoBom = false ∧ eligible .centralCivel 121 .bomDistincao = true ∧
    eligible .centralCivel 500 .bom = false := by decide

/-- Eligibility for the n.º 1 courts implies eligibility for the n.º 2 juízos. -/
theorem eligible_n1_implies_n2 (j : Juizo) (m : Nat) (c : Classif) (h : eligible j m c = true) :
    eligible .localSeccaoCivelCriminal m c = true := by
  cases j <;> cases c <;> simp [eligible, classRank] at h ⊢ <;> omega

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
  let mb := mb0 + min (total - bd) (availMB - mb0)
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

end Law.Acts.Lei_21_1985.P001
