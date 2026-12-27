import Law.Common

/-!
# Lei 115/2009 (Código da Execução das Penas e Medidas Privativas da Liberdade), batch 001

## Articles formalized
* decree art. 10 (entry into force 180 days after publication).
* anexo art. 4 (special guiding principles by age / sex / origin of the recluso).
* anexo art. 7 n.º 1 b), g) (voting right; child living with the mother/father in prison).
* anexo art. 9 n.º 2 c) (units for young people: up to 21, or up to 25 when beneficial).
* anexo art. 38 n.ºs 2, 5 (priority of compulsory schooling; Portuguese classes for foreigners).
* anexo art. 53 n.º 2 (registration in the employment centre three months before release).
* anexo art. 65 (refusal and ban of visits: six-month periods, renewal, reasons, exclusions).
* anexo art. 97 n.ºs 1, 2 (communication of evasion; contumácia against a convict who evades).
* anexo art. 116 n.º 2 (director's options on a complaint, 30 days).
* anexo art. 118 (who may benefit from modification of the execution of the sentence).
* anexo art. 122 n.º 1 (modification decided at the moment of conviction).
* anexo art. 151 (urgent processes that run during judicial holidays).
* anexo art. 152 (default 10-day deadline).
* anexo art. 153 (costs: indulto exempt, liquidation in five days, interest).
* anexo art. 155 (forms of process and the supplementary one).
* anexo art. 158 n.ºs 2, 3, 4, 5 (compulsory review of internment: two months' lead).
* anexo art. 160 and art. 167 n.º 1 (defender 5 days, then Ministério Público 5 days).
* anexo art. 169 (request to replace prison by community work: timing and content; content of the decision).
* anexo art. 171 (appealable decisions and suspensive appeals).
* anexo art. 172 (homologation of the individual plan; 15 days to reformulate).
* anexo art. 173 (liberdade condicional: reports requested 90 days before, instruction closed 60 days before).

## Triaged (no decidable rule)
Art. 20 (afectação), art. 138 (competência material), see the triage file.

## Modelling choices and readings
* Dates use `Law.Date`; day counting is calendar days (`Date.addDays`). Art. 152 n.º 2 sends the counting of
  procedural deadlines to the civil procedure law, which is not formalized here; every deadline below is therefore
  "N calendar days", and a caller who needs the civil-procedure counting must adapt the day arithmetic.
* "Dois meses antes" / "três meses anteriores" are computed by `shiftMonths`: same day-of-month, clamped to the last
  day of the target month (the statute does not say how a missing day is handled).
* Art. 10: "180 dias após a data da sua publicação" is read in two ways that differ by one day
  (`entryDateSameDay`, day 180 after publication; `entryDateNextDay`, the day after the 180th day).
  `entry_readings_differ_by_one_day`.
* Art. 7 n.º 1 g): "até aos 3 anos de idade" is read as age in months at most 36 (until the child's third
  birthday); "até aos 5 anos" likewise at most 60. "Excepcionalmente" is an input (`exceptional`), as are the
  child's interest and the existence of conditions.
* Art. 38 n.º 5 «exceda um ano»: one year and one day is already more. The input has the whole
  months left to serve and the days beyond them.
* Art. 9 n.º 2 c): "sempre que se revele benéfico para o seu tratamento prisional" is an input.
* Art. 118 c): "o seu estado de saúde, física ou psíquica, ou de autonomia se mostre incompatível com a normal
  manutenção em meio prisional ou afecte a sua capacidade para entender o sentido da execução" is read as
  (health-or-autonomy incompatibility) OR (capacity affected), both together with age at least 70.
* Art. 151 n.º 1: "de verificação da legalidade e de impugnação de decisões dos serviços prisionais com efeito
  suspensivo" may be read with the suspensive effect qualifying only the impugnação (`Reading.onlyImpugnacao`) or both
  processes (`Reading.both`). `reading_gap` gives the exact case where they differ.
* Art. 160 / 167: the Ministério Público's five days run "no mesmo prazo" after the autos are sent to it, so the latest
  completion is ten days after the defender's notification when the autos go to the Ministério Público only after
  the defender's period ends.
* Art. 173: the day on which liberdade condicional is first admissible is an input (a day number).

## Findings
None. Observations recorded as theorems, not as defects of the law: `art65_total_ban_unbounded` (art. 65 n.º 2 caps
one ban at six months, but n.º 3 allows renewals "por iguais períodos" without an overall limit);
`art151_modification_other_reason_not_urgent` (only modification for doença grave, evolutiva e irreversível is
urgent by law; art. 118 b) and c) need a judge's decision under n.º 2); `art172_recluso_not_notified_of_refusal`
(n.º 3 notifies the recluso of a homologation, n.º 4 does not mention him for a refusal);
`youth_unit_wider_than_art4_youth` (art. 9 allows youth units up to age 25, art. 4 n.º 1 speaks of "até aos 21 anos").

## Left out
Art. 4 programmes content, art. 7 n.º 1 other alíneas and n.ºs 2, 3 (rights without decidable condition), art. 9
n.ºs 1, 3, 4, 5, art. 38 n.ºs 1, 3, 4, 6, 7, art. 53 n.ºs 1, 3, art. 65 n.ºs 4, 5 (grounds of decision and
challenge are formal), art. 97 n.ºs 3, 4, art. 116 n.ºs 1, 3, 4, 5, art. 122 n.º 2, art. 153 n.ºs 1, 6 (the
Regulamento das Custas Processuais is not formalized), art. 158 n.º 1.
-/

namespace Law.Acts.Lei_115_2009.P001

open Law

/-! ## Calendar helper -/

/-- Shift a date by whole months (negative to go back), clamping the day to the last day of the target month. -/
def shiftMonths (t : Date) (k : Int) : Date :=
  let idx : Int := (t.y : Int) * 12 + ((t.m : Int) - 1) + k
  let y := (idx / 12).toNat
  let m := (idx % 12).toNat + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 10 of the decree: entry into force -/

/-- Publication date of Lei 115/2009 in the Diário da República (série I n.º 197/2009, as shown in the header of
every article). -/
def publication : Date := ⟨2009, 10, 12⟩

/-- Source: Lei 115/2009 [decreto] art. 10 (vigor 1900-01-01). Entry into force 180 days after publication, read as the
180th calendar day after the publication date. -/
def entryDateSameDay : Date := publication.addDays 180

/-- Source: Lei 115/2009 [decreto] art. 10 (vigor 1900-01-01). Second reading: the law enters into force on the day
after the 180-day period has run out. -/
def entryDateNextDay : Date := publication.addDays 181

theorem entry_readings_differ_by_one_day :
    entryDateSameDay = ⟨2010, 4, 10⟩ ∧ entryDateNextDay = ⟨2010, 4, 11⟩ := by
  unfold entryDateSameDay entryDateNextDay publication
  constructor <;> decide +kernel

/-! ## Art. 4: special guiding principles -/

/-- The persons about whom art. 4 speaks. -/
structure Recluso where
  ageYears : Nat
  woman : Bool
  foreigner : Bool
  minority : Bool
  deriving DecidableEq, Repr

/-- The four special principle groups of art. 4. -/
inductive PrincipioEspecial
  | jovens | maioresDe65 | mulheres | estrangeirosOuMinorias
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 4 (vigor 1900-01-01). Special principles applying to a recluso: young up to 21
years (inclusive), "maiores de 65" (strictly above 65), women, foreigners or members of ethnic/linguistic
minorities. -/
def principiosAplicaveis (r : Recluso) : List PrincipioEspecial :=
  (if r.ageYears ≤ 21 then [.jovens] else []) ++
  (if 65 < r.ageYears then [.maioresDe65] else []) ++
  (if r.woman then [.mulheres] else []) ++
  (if r.foreigner || r.minority then [.estrangeirosOuMinorias] else [])

/-- A man who is a national, not of a minority, aged 22 to 65 has no special principle. -/
theorem art4_middle_age_man_none (r : Recluso) (h1 : 22 ≤ r.ageYears) (h2 : r.ageYears ≤ 65)
    (hw : r.woman = false) (hf : r.foreigner = false) (hm : r.minority = false) :
    principiosAplicaveis r = [] := by
  unfold principiosAplicaveis
  have a : ¬ r.ageYears ≤ 21 := by omega
  have b : ¬ 65 < r.ageYears := by omega
  simp [a, b, hw, hf, hm]

/-! ## Art. 7: rights -/

/-- Source: Lei 115/2009 [anexo] art. 7 n.º 1 b) (vigor 1900-01-01). The recluso keeps the right to vote unless it is
incompatible with the sense of the sentence or of the decision applying the measure. -/
def keepsVote (incompatibleWithDecision : Bool) : Bool := !incompatibleWithDecision

/-- Source: Lei 115/2009 [anexo] art. 7 n.º 1 g) (vigor 1900-01-01). Right to keep a child in prison: up to 3 years,
or exceptionally up to 5 with the other holder's authorization, provided it is in the child's interest and the
necessary conditions exist. Age in months. -/
def childRight (ageMonths : Nat) (exceptional otherHolderAuthorizes childInterest conditions : Bool) : Bool :=
  childInterest && conditions && (ageMonths ≤ 36 || (ageMonths ≤ 60 && exceptional && otherHolderAuthorizes))

/-- Without the other holder's authorization the right ends at 36 months, whatever else holds. -/
theorem childRight_needs_authorization_after_3 (a : Nat) (h : 36 < a) (e c d : Bool) :
    childRight a e false c d = false := by
  simp [childRight]; omega

/-- Beyond 60 months the right never exists. -/
theorem childRight_ends_at_5 (a : Nat) (h : 60 < a) (e o c d : Bool) :
    childRight a e o c d = false := by
  simp [childRight]; omega

/-! ## Art. 9: units for young people -/

/-- Source: Lei 115/2009 [anexo] art. 9 n.º 2 c) (vigor 1900-01-01). A recluso is to be placed in an establishment or
unit specially for young people if aged up to 21, or up to 25 when that benefits his treatment. -/
def youthUnitEligible (ageYears : Nat) (beneficial : Bool) : Bool :=
  decide (ageYears ≤ 21) || (decide (ageYears ≤ 25) && beneficial)

/-- Ages 22 to 25 can be in a youth unit (if beneficial) although art. 4 n.º 1 special principles for young people
stop at 21. -/
theorem youth_unit_wider_than_art4_youth :
    ∃ r : Recluso, youthUnitEligible r.ageYears true = true ∧ PrincipioEspecial.jovens ∉ principiosAplicaveis r :=
  ⟨⟨23, false, false, false⟩, by decide, by decide⟩

/-! ## Art. 38: teaching -/

/-- Source: Lei 115/2009 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Compulsory schooling is ensured as a priority to
young or illiterate reclusos. "Jovem" is an input because art. 38 does not fix an age. -/
def schoolingPriority (jovem iletrado : Bool) : Bool := jovem || iletrado

/-- Source: Lei 115/2009 [anexo] art. 38 n.º 5 (vigor 1900-01-01). A foreign recluso whose mother tongue is not
Portuguese is guaranteed Portuguese teaching "pelo menos" when the time left to serve exceeds one
year; this is the sufficient condition, further guarantees are not excluded.

`remainingDays`: days beyond the whole months. -/
def portugueseCourseGuaranteed (foreigner nonPortugueseMotherTongue : Bool)
    (remainingMonths remainingDays : Nat) : Bool :=
  foreigner && nonPortugueseMotherTongue &&
  (decide (12 < remainingMonths) || (remainingMonths == 12 && decide (0 < remainingDays)))

/-- One year and ten days left exceed one year; one year to the day does not. -/
example : portugueseCourseGuaranteed true true 12 10 = true ∧
    portugueseCourseGuaranteed true true 12 0 = false := by decide

/-! ## Art. 53: employment -/

/-- Source: Lei 115/2009 [anexo] art. 53 n.º 2 (vigor 1900-01-01). The services must promote the recluso's
registration in the employment centre at the latest three months before the foreseeable release. -/
def latestRegistrationDate (foreseeableRelease : Date) : Date := shiftMonths foreseeableRelease (-3)

/-- Source: Lei 115/2009 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Registration was promoted on time. -/
def registrationOnTime (promoted foreseeableRelease : Date) : Bool :=
  decide (promoted ≤ latestRegistrationDate foreseeableRelease)

theorem registration_clamp_example :
    latestRegistrationDate ⟨2025, 5, 31⟩ = ⟨2025, 2, 28⟩ ∧ latestRegistrationDate ⟨2025, 1, 15⟩ = ⟨2024, 10, 15⟩ := by
  decide

/-! ## Art. 65: refusal and ban of visits -/

/-- Visits excluded from art. 65 by n.º 6 (arts. 61, 62 and 66). -/
inductive VisitaKind
  | ordinaria | art61 | art62 | art66
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 65 n.º 6 (vigor 1900-01-01). Art. 65 does not apply to the visits of arts. 61, 62
and 66. -/
def art65Applies : VisitaKind → Bool
  | .ordinaria => true
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 65 n.º 1 (vigor 1900-01-01). The director may refuse a visit when the chapter's
requirements are not met, and may ban a visit by persons who endanger the security and order of the establishment or may
harm the recluso's social reintegration. -/
def directorMayRefuse (k : VisitaKind) (requirementsMet : Bool) : Bool := art65Applies k && !requirementsMet

/-- See `directorMayRefuse`: the ban ground. -/
def directorMayBan (k : VisitaKind) (endangersOrder harmsReinsertion : Bool) : Bool :=
  art65Applies k && (endangersOrder || harmsReinsertion)

/-- Source: Lei 115/2009 [anexo] art. 65 n.ºs 2 e 3 (vigor 1900-01-01). A ban lasts at most six months; the director
may propose to the director-geral a new period of up to six months, renewable for equal periods while the grounds persist.
`periods` lists the length in months of the initial ban and of each renewal; each renewal needs the grounds to persist. -/
def banPeriodsValid (periods : List Nat) (groundsPersistAtEach : Bool) : Bool :=
  (periods.all fun p => decide (0 < p ∧ p ≤ 6)) &&
  (decide (periods.length ≤ 1) || groundsPersistAtEach)

/-- Source: Lei 115/2009 [anexo] art. 65 n.º 4 (vigor 1900-01-01). Refusal, ban and renewal decisions must be reasoned and
communicated to the recluso. -/
def banDecisionFormOk (reasoned communicated : Bool) : Bool := reasoned && communicated

/-- No single ban period exceeds six months. -/
theorem ban_single_period_cap (periods : List Nat) (g : Bool) (h : banPeriodsValid periods g = true)
    (p : Nat) (hp : p ∈ periods) : p ≤ 6 := by
  simp only [banPeriodsValid, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  exact (h.1 p hp).2

/-- Observation: there is no overall limit, since renewals are for "iguais períodos" with no stated maximum: for every
total of months there is a valid chain of bans reaching it. -/
theorem art65_total_ban_unbounded (n : Nat) :
    ∃ periods : List Nat, banPeriodsValid periods true = true ∧ n ≤ periods.sum := by
  refine ⟨List.replicate n 1, ?_, ?_⟩
  · simp [banPeriodsValid, List.all_replicate]
  · have : ∀ k, (List.replicate k 1).sum = k := by
      intro k; induction k with
      | zero => rfl
      | succ k ih => simp [List.replicate_succ, ih]; omega
    rw [this]; exact Nat.le_refl n

/-! ## Art. 97: evasion -/

/-- Who must be told at once of an evasion or unauthorized absence. -/
inductive Destinatario
  | forcasSeguranca | directorGeral | tribunalDaMedida | tribunalExecucaoPenas
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 97 n.º 1 (vigor 1900-01-01). The director of the establishment communicates at once
the evasion or unauthorized absence to the security forces, the director-geral, the court under whose order the measure
is served and the tribunal de execução das penas; the capture is communicated too. -/
def evasionRecipients : List Destinatario :=
  [.forcasSeguranca, .directorGeral, .tribunalDaMedida, .tribunalExecucaoPenas]

/-- Source: Lei 115/2009 [anexo] art. 97 n.º 2 (vigor 1900-01-01). The contumácia procedure of arts. 335 to 337 of the
Código de Processo Penal applies to a convict who wilfully evaded, wholly or partly, a prison sentence or internment
measure; its declaration and the attachment (arresto) belong to the tribunal de execução das penas. -/
def contumaciaApplies (wilful evadedPrisonOrInternment : Bool) : Bool := wilful && evadedPrisonOrInternment

/-- Source: Lei 115/2009 [anexo] art. 97 n.º 2 b) (vigor 1900-01-01). Court competent for the declaration of contumácia and
the arresto. -/
def contumaciaCourt : Destinatario := .tribunalExecucaoPenas

theorem evasion_recipients_distinct : evasionRecipients.Nodup := by decide

/-! ## Art. 116: complaints -/

/-- The director's three alternatives on a complaint (n.º 2). -/
inductive DirectorAction
  | mediation
  | pronounce (afterDays : Nat)
  | forward
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 116 n.º 2 (vigor 1900-01-01). The director either resorts to mediation, or
pronounces within 30 days at most, or forwards at once to the competent body informing the recluso. -/
def directorActionLawful : DirectorAction → Bool
  | .mediation => true
  | .pronounce d => decide (d ≤ 30)
  | .forward => true

/-! ## Art. 118 and 122: modification of the execution of the sentence -/

/-- Source: Lei 115/2009 [anexo] art. 118 (vigor 1900-01-01). A convicted recluso may benefit from modification of the
execution of the sentence if no strong prevention or order and peace requirements oppose and one of: (a) gravely ill with
evolving, irreversible pathology not responding to therapy; (b) serious irreversible disability or disease creating
permanent dependence and incompatible with prison; (c) at least 70 years old and health or autonomy incompatible with prison
or capacity to understand the execution affected. -/
def modificationEligible (strongPrevention : Bool)
    (gravelyIllIrreversible gravelyDisabledDependent : Bool)
    (ageYears : Nat) (healthOrAutonomyIncompatible capacityAffected : Bool) : Bool :=
  !strongPrevention &&
  (gravelyIllIrreversible || gravelyDisabledDependent ||
    (decide (70 ≤ ageYears) && (healthOrAutonomyIncompatible || capacityAffected)))

/-- Age alone never suffices: with no medical condition no one is eligible, whatever the age. -/
theorem art118_age_alone_insufficient (s : Bool) (age : Nat) :
    modificationEligible s false false age false false = false := by
  simp [modificationEligible]

/-- Below 70 only conditions (a) or (b) can qualify. -/
theorem art118_under70_needs_a_or_b (s a b : Bool) (age : Nat) (h : age < 70) (x y : Bool) :
    modificationEligible s a b age x y = true → a = true ∨ b = true := by
  have : ¬ 70 ≤ age := by omega
  cases s <;> cases a <;> cases b <;> simp [modificationEligible, this]

/-- Strong prevention requirements block every case. -/
theorem art118_prevention_blocks (a b : Bool) (age : Nat) (x y : Bool) :
    modificationEligible true a b age x y = false := by
  simp [modificationEligible]

/-- Source: Lei 115/2009 [anexo] art. 122 n.º 1 (vigor 1900-01-01). The sentencing court that imposes a prison sentence may
at once apply the modification of its execution, when the material requirements are met at the moment of conviction (here:
`eligible` from `modificationEligible`). -/
def mayModifyAtSentencing (sentencesToPrison eligible : Bool) : Bool := sentencesToPrison && eligible

/-! ## Art. 151: urgent processes -/

/-- Reading of art. 151 n.º 1 on the words "com efeito suspensivo". -/
inductive Reading
  | onlyImpugnacao  -- only the impugnação has to be with suspensive effect
  | both            -- both verificação da legalidade and impugnação have to be with suspensive effect
  deriving DecidableEq, Repr

/-- Kinds of process mentioned (or not) by art. 151. -/
inductive Proc
  | adaptacaoLC | liberdadeCondicional | liberdadeProva
  | modificacaoDoencaGrave | modificacaoOutroMotivo
  | verificacaoLegalidade | impugnacao | outro
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 151 n.º 1 (vigor 1900-01-01). Processes that run during judicial holidays by law. -/
def urgentByLaw (rd : Reading) (suspensive : Bool) : Proc → Bool
  | .adaptacaoLC | .liberdadeCondicional | .liberdadeProva | .modificacaoDoencaGrave => true
  | .verificacaoLegalidade => match rd with
      | .onlyImpugnacao => true
      | .both => suspensive
  | .impugnacao => suspensive
  | .modificacaoOutroMotivo | .outro => false

/-- Source: Lei 115/2009 [anexo] art. 151 n.ºs 1 e 2 (vigor 1900-01-01). A process runs in holidays if urgent by law, or if
its delay may cause harm and the judge so decides by reasoned order (ex officio or on request). -/
def runsInHolidays (rd : Reading) (suspensive : Bool) (p : Proc)
    (delayMayCauseHarm judgeDecidesReasoned : Bool) : Bool :=
  urgentByLaw rd suspensive p || (delayMayCauseHarm && judgeDecidesReasoned)

/-- The two readings differ exactly for a verificação da legalidade without suspensive effect. -/
theorem reading_gap (suspensive : Bool) (p : Proc) :
    urgentByLaw .onlyImpugnacao suspensive p ≠ urgentByLaw .both suspensive p ↔
      (p = .verificacaoLegalidade ∧ suspensive = false) := by
  cases suspensive <;> cases p <;> simp [urgentByLaw]

/-- Only modification for doença grave, evolutiva e irreversível (art. 118 a)) is urgent by law; the other grounds of
modification (art. 118 b), c)) depend on the judge's decision of n.º 2. -/
theorem art151_modification_other_reason_not_urgent (rd : Reading) (s : Bool) :
    urgentByLaw rd s .modificacaoDoencaGrave = true ∧ urgentByLaw rd s .modificacaoOutroMotivo = false := by
  simp [urgentByLaw]

/-! ## Art. 152 and 153: deadlines and costs -/

/-- Source: Lei 115/2009 [anexo] art. 152 n.º 1 (vigor 1900-01-01). Unless the law says otherwise the deadline for any
procedural act is 10 days. -/
def actDeadlineDays (specific : Option Nat) : Nat := specific.getD 10

/-- Source: Lei 115/2009 [anexo] art. 153 n.ºs 1 e 2 (vigor 1900-01-01). Costs are due in proceedings before the tribunal de
execução das penas (as per the Regulamento das Custas Processuais), except in the indulto process, which pays none. -/
def costsDue (indultoProcess : Bool) : Bool := !indultoProcess

/-- Source: Lei 115/2009 [anexo] art. 153 n.ºs 3 e 4 (vigor 1900-01-01). Liquidation is made at the end by the secção de
processos within five days; on appeal, after the final decision becomes res judicata, in the court of first instance.
`finalEvent` is the date of the end of the process (or of the trânsito em julgado if there was an appeal). -/
def liquidationDeadline (finalEvent : Date) : Date := finalEvent.addDays 5

/-- Source: Lei 115/2009 [anexo] art. 153 n.º 5 (vigor 1900-01-01). Default interest runs on the amounts counted or
liquidated from the deadline the law fixes for their payment (strictly after it). -/
def defaultInterestRuns (today paymentDeadline : Date) : Bool := decide (paymentDeadline < today)

/-- No costs and hence no liquidation in an indulto process, whatever the deadline. -/
theorem indulto_no_costs : costsDue true = false := rfl

/-! ## Art. 155: forms of process -/

/-- The ten forms listed in art. 155 n.º 1. -/
inductive Forma
  | internamento | homologacao | liberdadeCondicional | licencaSaidaJurisdicional | verificacaoLegalidade
  | impugnacao | modificacaoExecucaoPrisao | regimePermanenciaHabitacao | indulto | cancelamentoProvisorioRegisto
  deriving DecidableEq, Repr

/-- The process followed. -/
inductive Processo
  | especial (f : Forma)
  | supletivo
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 155 (vigor 2017-11-21). A matter with a listed form follows it; every case without a
form listed in n.º 1 (and not in a separate law) follows the supplementary process. -/
def processoFor : Option Forma → Processo
  | some f => .especial f
  | none => .supletivo

/-! ## Art. 158: compulsory review of internment -/

/-- Source: Lei 115/2009 [anexo] art. 158 n.ºs 2 e 3 (vigor 1900-01-01). Last date for the judge's orders, and for the
reinsertion service and establishment reports: two months before the date calculated for the review. -/
def reviewLeadDeadline (calculatedReview : Date) : Date := shiftMonths calculatedReview (-2)

/-- Source: Lei 115/2009 [anexo] art. 158 n.ºs 2 e 3 (vigor 1900-01-01). An act is on time when done at the latest on
`reviewLeadDeadline`. -/
def reviewActOnTime (done calculatedReview : Date) : Bool := decide (done ≤ reviewLeadDeadline calculatedReview)

/-- Source: Lei 115/2009 [anexo] art. 158 n.ºs 4 e 5 (vigor 1900-01-01). The judge hears the internee if capable; the
Ministério Público and the defender are notified of the order setting the hearing and may attend. -/
def mustHearInternee (considerCapable : Bool) : Bool := considerCapable

theorem review_deadline_example :
    reviewLeadDeadline ⟨2025, 4, 30⟩ = ⟨2025, 2, 28⟩ ∧ reviewLeadDeadline ⟨2025, 1, 10⟩ = ⟨2024, 11, 10⟩ := by decide

/-! ## Arts. 160 and 167: defender then Ministério Público -/

/-- Source: Lei 115/2009 [anexo] art. 160 (vigor 1900-01-01). Before the decision the defender has five days to plead, then
the autos go to the Ministério Público for an opinion in the same period. Day numbers; `notified` is the notification of the
defender, `autosSent` the day the autos reach the Ministério Público. -/
def defenderDeadline (notified : Nat) : Nat := notified + 5

/-- Source: Lei 115/2009 [anexo] art. 167 n.º 1 (vigor 1900-01-01). Same sequence after the order closing the instruction:
the Ministério Público has five days from receipt of the autos. -/
def mpDeadline (autosSent : Nat) : Nat := autosSent + 5

/-- The latest the whole sequence can end when the autos go to the Ministério Público only once the defender's period is
over. -/
theorem latest_total_ten_days (notified : Nat) : mpDeadline (defenderDeadline notified) = notified + 10 := by
  simp [mpDeadline, defenderDeadline]

/-! ## Art. 169: replacement of prison by community work -/

/-- Source: Lei 115/2009 [anexo] art. 169 n.º 1 (vigor 1900-01-01). The request is timely if presented up to two months
before the date calculated for the compulsory review, or if made within the request for review. -/
def replacementRequestTimely (presented calculatedReview : Date) (inReviewRequest : Bool) : Bool :=
  decide (presented ≤ reviewLeadDeadline calculatedReview) || inReviewRequest

/-- Source: Lei 115/2009 [anexo] art. 169 n.º 1 (vigor 1900-01-01). The request states the convict's educational and
professional qualifications and professional and family situation; the entity where he wishes to work only "se possível". -/
def replacementRequestComplete (qualifications professionalSituation familySituation : Bool) : Bool :=
  qualifications && professionalSituation && familySituation

/-- Source: Lei 115/2009 [anexo] art. 169 n.º 4 (vigor 1900-01-01). The decision states the number of hours, the schedule
and the entity, and is notified to the recluso and Ministério Público and communicated to the reinsertion services and the
entity. -/
def replacementDecisionComplete (hours schedule entity : Bool) : Bool := hours && schedule && entity

/-! ## Art. 171: appeals -/

/-- Decisions treated by art. 171. -/
inductive Decisao
  | determinaInternamento | recusaInternamento | mantemInternamento | cessacaoInternamento
  | substituiPrisaoPorTrabalho | revogaTrabalho
  | concedeLiberdadeProva | recusaLiberdadeProva | revogaLiberdadeProva
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 171 n.ºs 1, 2 e 3 (vigor 2023-08-20). Decisions open to appeal. -/
def recorrivel : Decisao → Bool
  | .outra => false
  | _ => true

/-- Source: Lei 115/2009 [anexo] art. 171 n.º 4 (vigor 2023-08-20). Appeals with suspensive effect: those against the
decision that orders internment, that replaces the prison by community work or revokes it, or that revokes liberdade para
prova. -/
def suspensivo : Decisao → Bool
  | .determinaInternamento | .substituiPrisaoPorTrabalho | .revogaTrabalho | .revogaLiberdadeProva => true
  | _ => false

theorem suspensivo_implies_recorrivel (d : Decisao) : suspensivo d = true → recorrivel d = true := by
  cases d <;> simp [suspensivo, recorrivel]

/-- Appealable but without suspensive effect: exactly refusal or maintenance of internment, cessation, and granting or
refusal of liberdade para prova. -/
theorem nonsuspensive_appealable (d : Decisao) :
    (recorrivel d = true ∧ suspensivo d = false) ↔
      d ∈ [.recusaInternamento, .mantemInternamento, .cessacaoInternamento,
           .concedeLiberdadeProva, .recusaLiberdadeProva] := by
  cases d <;> simp [suspensivo, recorrivel]

/-! ## Art. 172: homologation of plans -/

/-- Order on an individual readaptation plan or therapeutic and rehabilitation plan. -/
inductive Despacho
  | homologa
  | naoHomologa (withReasons : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 172 n.º 2 (vigor 1900-01-01). The judge either homologates or refuses
"indicando as razões"; a refusal without reasons is not a valid order. -/
def despachoValid : Despacho → Bool
  | .homologa => true
  | .naoHomologa r => r

/-- Source: Lei 115/2009 [anexo] art. 172 n.ºs 3 e 4 (vigor 1900-01-01). After a refusal the establishment has 15 days,
from the communication, to reformulate the plan (n.º 4); this is the last day. -/
def reformulationDeadline (communicated : Date) : Date := communicated.addDays 15

/-- Source: Lei 115/2009 [anexo] art. 172 n.º 3 e 4 (vigor 1900-01-01). Persons who must be notified of the order: after a
homologation the Ministério Público and the recluso; after a refusal only the Ministério Público (and the establishment is
informed). `true` if the recluso is notified. -/
def reclusoNotified : Despacho → Bool
  | .homologa => true
  | .naoHomologa _ => false

/-- Observation: the recluso is notified of a homologation (n.º 3) but n.º 4 does not mention him for a refusal. -/
theorem art172_recluso_not_notified_of_refusal (r : Bool) :
    reclusoNotified .homologa = true ∧ reclusoNotified (.naoHomologa r) = false := by
  simp [reclusoNotified]

/-! ## Art. 173: instruction for liberdade condicional -/

/-- Source: Lei 115/2009 [anexo] art. 173 n.º 1 (vigor 1900-01-01). Last day for the judge to request the reports
(prison services, reinsertion services): 90 days before the date on which liberdade condicional is first admissible. -/
def reportsRequestDeadline (admissibleDay : Nat) : Nat := admissibleDay - 90

/-- Source: Lei 115/2009 [anexo] art. 173 n.º 2 (vigor 1900-01-01). The instruction must be concluded 60 days before the
admissible date. -/
def instructionDeadline (admissibleDay : Nat) : Nat := admissibleDay - 60

/-- The window between the request and the conclusion is exactly 30 days, so a report requested at the last moment can be
given a deadline of at most 30 days if the instruction is to close on time. -/
theorem reports_window (d : Nat) (h : 90 ≤ d) :
    reportsRequestDeadline d < instructionDeadline d ∧ instructionDeadline d < d ∧
    instructionDeadline d - reportsRequestDeadline d = 30 := by
  simp only [reportsRequestDeadline, instructionDeadline]; omega

end Law.Acts.Lei_115_2009.P001
