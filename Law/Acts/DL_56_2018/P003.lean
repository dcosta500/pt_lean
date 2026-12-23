import Law.Common
import Law.Prazos.Counting

/-!
# DL 56/2018 (Regime Geral dos Organismos de Investimento Coletivo, anexo II), part 3: arts. 98 to 147

## Articles formalized
Third-country AIF managers authorised in Portugal (arts. 98, 99, 101, 102, 103, 107, 108), cross-border management (arts. 111,
112, 113), the depositary (arts. 120, 125, 128, 128-A), and the rules on portfolios and conflicts (arts. 141, 143, 144, 145, 146, 147).
All have vigor 1900-01-01 in the DB.

## Modelling choices and readings
* Money is `Cents` (EUR 125 000 = `12500000`), percentages are `Rate` (milli-percent) or are compared by cross-multiplication.
* "Prazo de N meses" is computed with `addMonths` (same day-of-month N months later, clamped to the last day of a shorter
  month; the statute gives no rule for 31 January + 1 month, so this is a reading). Prazos in days are calendar days
  (`Date.addDays`): the statute does not say "dias úteis" in these articles.
* Art. 98: the CMVM's decision is `refuse` / `accept`; the Banco de Portugal opinion is an `Option Bool`
  (`none` = no opinion yet). Nothing in art. 98 says what silence of the Banco de Portugal means, so it blocks the grant
  (n.º 5); with art. 101 n.º 3 the application is then deemed refused (`art98_silence_blocks_grant`).
* Art. 99: the conditions a) to h) are `Bool` facts; n.º 1 h) is computed from the capital figures. Art. 100 ("sem
  prejuízo") is outside the batch.
* Art. 101: "suspende-se" is read as stopping the clock: the three months are extended by the number of days suspended
  (the ESMA opinions, and at most the 10 days of art. 102 n.º 2). A decision notified after the extended deadline does not
  undo the deemed refusal of n.º 3.
* Art. 103 n.º 1: lapse if the authorisation is not used "no prazo de 12 meses" (first use after the end of the period, or
  none by then) or if activity has ceased "há, pelo menos, seis meses".
* Arts. 107 and 108: the two-year window is `[authorisation, authorisation + 24 months]` (closed on the last day) for
  art. 107 n.º 2 and the article 108 n.º 1 triggers; art. 108 n.º 3 ("após o período referido no n.º 1") starts on the following day.
  Art. 107 n.º 6 d) ("caso a CMVM concorde") is read as qualifying alínea d) only.
* Art. 111 n.º 4: the 20 days of the Banco de Portugal run from the request to it (the statute does not say from when).
* Art. 112 and the "imediatamente" of unforeseen changes: `notifiedImmediately` is a `Bool` input.
* Art. 125 n.º 6: a decision after the 15 days does not undo the authorisation deemed granted at the end of the period;
  the default replacement date is the last day of the month after the authorisation (a deemed authorisation is dated at the end of the period).
* Art. 128: the contract content is a checklist of `Bool`; the minimum content of the delegated regulations is one `Bool`.
* Art. 128-A n.º 8: the five years run "desde a data da sua finalização ou da sua apresentação": two readings are
  defined (`retentionEndFromFinalisation`, `retentionEndFromPresentation`) and they differ when the report is presented later than it was finished.
* Art. 143: for UCITS "todos os dias úteis" is `everyBusinessDay`; the periodicity the CMVM may authorise is the loosest allowed.
* Art. 144 n.º 5: "mais de 20 %, por referência ao valor menor". n.º 6: valuations in half-cents (twice the value) so that
  averages are exact. "Os dois valores mais próximos entre si" is read by absolute difference (`absLess`) or by the
  relative difference of n.º 5 (`relLess`).
* Art. 145 n.º 3 b): "em cada período de quatro anos" is checked on the windows that start at each valuation date.
  The literal condition cannot be met by a window containing a single valuation (`art145_3b_single_valuation`); this is read as concerning periods with the valuations a property normally accumulates, and is not reported as a finding.
* Art. 147 n.º 1: an operation is forbidden when the counterparty is in one of the listed categories and the operation is
  "suscetível de gerar conflitos de interesses" (`Bool` input). Art. 147 n.º 2 b) iii) 3.º (admission obtained within six months) is
  not a condition at the time of purchase: its failure triggers the duty of n.º 3 to sell within 15 days after the end of the period.
  Art. 147 n.º 9: two readings when both alíneas apply (`art147_9Cumulative`, `art147_9Alternative`).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None. Anexo II republishes the RGOIC, which DL 27/2023 art. 9.º a) revoked («São revogados: a) O
RGOIC»), in force since 2023-05-29; the DB prints it here without that mark.

## Notes (not findings)
* `art144_third_value_tie_abs`, `art144_third_value_tie_rel`: art. 144 n.º 6 does not say what
  happens when two different pairs of valuations are equally close and the third valuation is not
  the average of the first two. Withdrawn as a finding: it concerns the text of the revoked RGOIC.
  DL 161/2019 art. 18 n.º 7 has the same sentence.
* `art147_9_overlap`: if «que sejam de tipo fechado» in art. 147 n.º 9 b) qualifies only its second
  term, a) and b) both apply to a private-subscription AIF directed exclusively to professionals
  that is not closed-end. Withdrawn as a finding: it concerns the same revoked text, and the «ou»
  between a) and b) can be read as making either one enough.

## Left out
Art. 98 n.º 7, 99 n.ºs 2 to 5, 108 n.º 5 (referral to ESMA: powers, no decidable condition); art. 111 n.ºs 6 and 8 and art. 113 n.º 3
(certifications and information duties without condition); art. 120 n.ºs 6 to 8; art. 125 n.º 1 and the revoked n.ºs; art. 128 revoked alíneas and
the text of the delegated regulations; art. 128-A n.ºs 1, 3, 5; art. 141 fees themselves (only the prohibition); art. 143 n.º 1 (fair value by CMVM
regulation); art. 144 n.º 8 (regulation); art. 145 n.º 1 (plurality, "incompatibilidade" defined elsewhere); art. 146 n.º 1 ("influência significativa");
art. 147 n.º 6 (duty to know the relations).
-/

namespace Law.Acts.DL_56_2018.P003

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

theorem dim_ge (y m : Nat) : 28 ≤ Date.daysInMonth y m := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- `n` months after `t`: same day of the month, clamped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Last day of the month that follows the month of `t`. -/
def endOfNextMonth (t : Date) : Date :=
  let x := addMonths ⟨t.y, t.m, 1⟩ 1
  ⟨x.y, x.m, Date.daysInMonth x.y x.m⟩

/-- `v` is a reference date at most `n` months before the operation date `op`, counted back from
it. -/
def withinMonthsBefore (n : Nat) (v op : Date) : Bool :=
  decide (mesesAntes op n ≤ v) && decide (v ≤ op)

/-- Public bodies and persons that receive notices in these articles. -/
inductive Recipient
  | cmvm | bdp | esma | hostStateAuthorities | homeStateAuthorities | thirdCountryManager | legalRepresentative
  deriving DecidableEq, Repr

/-! ## Art. 98: procedure for authorising a third-country manager -/

inductive Art98Decision | refuse | accept
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 98 n.º 2 a) b) (vigor 1900-01-01). The CMVM refuses the application if the criteria of article 96 n.ºs 1 and 2 (choice of Portugal as reference Member State) are not met, and admits it if they are. -/
def art98Decision (criteriaMet : Bool) : Art98Decision := if criteriaMet then .accept else .refuse

/-- Source: DL 56/2018 [anexo2] art. 98 n.º 2 b) (vigor 1900-01-01). On admission the CMVM notifies ESMA (opinion on the assessment) and the Banco de Portugal (opinion on prudential requirements); a refusal notifies neither. -/
def art98Notified : Art98Decision → List Recipient
  | .refuse => []
  | .accept => [.esma, .bdp]

/-- Source: DL 56/2018 [anexo2] art. 98 n.º 2 b) ii) (vigor 1900-01-01). The Banco de Portugal must give its opinion within two months of the notification. -/
def art98BdpOpinionDue (notified : Date) : Date := addMonths notified 2

/-- Source: DL 56/2018 [anexo2] art. 98 n.º 3 n.º 4 (vigor 1900-01-01). The notice to ESMA must carry the manager's justification and the marketing strategy; the notice to the Banco de Portugal all the elements received. -/
def art98NoticesComplete (esmaHasJustification esmaHasMarketingStrategy bdpGetsAllElements : Bool) : Bool :=
  esmaHasJustification && esmaHasMarketingStrategy && bdpGetsAllElements

/-- Source: DL 56/2018 [anexo2] art. 98 n.º 5 (vigor 1900-01-01). The decision to authorise depends on a favourable opinion of the Banco de Portugal (`some true`). -/
def art98MayGrant (bdpOpinion : Option Bool) : Bool := bdpOpinion == some true

/-- Source: DL 56/2018 [anexo2] art. 98 n.º 6 (vigor 1900-01-01). Authorising against ESMA's opinion: the CMVM must inform ESMA and the Banco de Portugal and, if the manager intends to market in other Member States, their authorities and, where applicable, those of the home States of the AIF managed. -/
def art98ContraryToEsmaInform (marketsInOtherStates homeStatesApplicable : Bool) : List Recipient :=
  [.esma, .bdp] ++ (if marketsInOtherStates then [.hostStateAuthorities] ++ (if homeStatesApplicable then [.homeStateAuthorities] else []) else [])

theorem art98_silence_blocks_grant : art98MayGrant none = false := rfl

theorem art98_unfavourable_blocks_grant : art98MayGrant (some false) = false := rfl

theorem art98_refusal_notifies_nobody (c : Bool) (h : c = false) : art98Notified (art98Decision c) = [] := by
  subst h; rfl

/-! ## Art. 99: conditions of authorisation -/

/-- Whether the third-country manager manages the AIF itself ("autogerida") or has an external manager ("heterogerida"). -/
inductive MgmtKind | externallyManaged | selfManaged
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 99 n.º 1 h) (vigor 1900-01-01). Minimum initial capital: EUR 125 000 if externally managed ("heterogerida"), EUR 300 000 if self-managed ("autogerida"). -/
def art99MinInitialCapital : MgmtKind → Cents
  | .externallyManaged => 12500000
  | .selfManaged => 30000000

/-- Facts for the conditions of art. 99 n.º 1, one field per alínea (c) is `repIsContactPoint` and `repComplianceFunction`). -/
structure Art99Facts where
  portugalChosenAndProcedureFollowed : Bool -- a)
  legalRepresentativeInPortugal : Bool -- b)
  repIsContactPoint : Bool -- c) i)
  repComplianceFunction : Bool -- c) ii)
  cooperationArrangements : Bool -- d)
  notOnFatfNonCooperativeList : Bool -- e)
  oecdArt26TaxAgreement : Bool -- f)
  supervisionNotImpeded : Bool -- g)
  mgmt : MgmtKind
  initialCapital : Cents -- h)
  ownFundsOfArticle71 : Bool -- h)
  deriving Repr

/-- Source: DL 56/2018 [anexo2] art. 99 n.º 1 h) (vigor 1900-01-01). Condition h): the minimum initial capital for the kind of management, and own funds as required by article 71. -/
def Art99Facts.capitalOk (f : Art99Facts) : Bool :=
  decide (art99MinInitialCapital f.mgmt ≤ f.initialCapital) && f.ownFundsOfArticle71

/-- Source: DL 56/2018 [anexo2] art. 99 n.º 1 (vigor 1900-01-01). The CMVM may authorise only if all of the conditions a) to h) are satisfied (without prejudice to art. 100, outside the batch). -/
def art99MayAuthorise (f : Art99Facts) : Bool :=
  f.portugalChosenAndProcedureFollowed && f.legalRepresentativeInPortugal && f.repIsContactPoint && f.repComplianceFunction &&
  f.cooperationArrangements && f.notOnFatfNonCooperativeList && f.oecdArt26TaxAgreement && f.supervisionNotImpeded && f.capitalOk

/-- The conditions of art. 99 n.º 1, by alínea. -/
inductive Art99Cond | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 99 n.º 2 (vigor 1900-01-01). The CMVM may refer a disagreement to ESMA about conditions a) to e) and g) only, not f) or h). -/
def art99EsmaReferralScope : Art99Cond → Bool
  | .f | .h => false
  | _ => true

theorem art99_capital_threshold_hetero (c : Cents) :
    decide (art99MinInitialCapital .externallyManaged ≤ c) = true ↔ 12500000 ≤ c := by
  simp [art99MinInitialCapital]

/-- A self-managed entity needs strictly more capital than an externally managed one: EUR 125 000 suffices only for the latter. -/
theorem art99_self_managed_needs_more : art99MinInitialCapital .externallyManaged < art99MinInitialCapital .selfManaged := by
  decide

theorem art99_capital_monotone (k : MgmtKind) (c c' : Cents) (own : Bool) (h : c ≤ c')
    (f : Art99Facts) (hf : f.mgmt = k ∧ f.initialCapital = c ∧ f.ownFundsOfArticle71 = own) :
    f.capitalOk = true → ({ f with initialCapital := c' }).capitalOk = true := by
  obtain ⟨hk, hc, ho⟩ := hf
  simp only [Art99Facts.capitalOk, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h1, h2⟩
  rw [← hc] at h
  exact ⟨Int.le_trans h1 h, h2⟩

/-! ## Art. 101: decision on the application -/

/-- Days by which the three months of art. 101 n.º 1 are suspended: the ESMA opinions (n.º 2 a)) and the period given under art. 102 n.º 2 (n.º 2 b)), which is at most 10 days. -/
structure Art101Suspension where
  esmaOpinionDays : Nat
  art102CureDays : Nat
  deriving Repr

/-- Source: DL 56/2018 [anexo2] art. 101 n.º 2 (vigor 1900-01-01). Total suspension in days: the days of the ESMA opinions plus the days given under art. 102 n.º 2, capped at the 10 days that provision allows. -/
def Art101Suspension.days (s : Art101Suspension) : Nat := s.esmaOpinionDays + min s.art102CureDays 10

/-- Source: DL 56/2018 [anexo2] art. 101 n.º 1 (vigor 1900-01-01). The decision must be notified within three months of receipt of the completely instructed application, extended by the suspension of n.º 2. -/
def art101Deadline (received : Date) (s : Art101Suspension) : Date := (addMonths received 3).addDays s.days

inductive Art101Outcome | decisionInTime | deemedRefused
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 101 n.º 3 (vigor 1900-01-01). If no decision is notified within the deadline the authorisation is deemed refused ("indeferida"). `decisionNotified` is the date the decision was notified, if any. -/
def art101Outcome (received : Date) (s : Art101Suspension) (decisionNotified : Option Date) : Art101Outcome :=
  match decisionNotified with
  | some d => if d ≤ art101Deadline received s then .decisionInTime else .deemedRefused
  | none => .deemedRefused

theorem art101_no_decision_is_refusal (r : Date) (s : Art101Suspension) : art101Outcome r s none = .deemedRefused := rfl

/-- Silence of the Banco de Portugal (art. 98 n.º 5) means no authorisation, and with no decision by the deadline the application is deemed refused. -/
theorem art98_silence_then_deemed_refusal (r : Date) (s : Art101Suspension) :
    art98MayGrant none = false ∧ art101Outcome r s none = .deemedRefused := ⟨rfl, rfl⟩

theorem art101_art102_cure_capped (n : Nat) : (Art101Suspension.days ⟨0, n⟩) ≤ 10 := by
  show 0 + min n 10 ≤ 10
  omega

theorem art101_example : art101Deadline ⟨2024, 1, 31⟩ ⟨0, 0⟩ = ⟨2024, 4, 30⟩ := by decide +kernel

/-! ## Art. 102: refusal -/

/-- Source: DL 56/2018 [anexo2] art. 102 n.º 2 (vigor 1900-01-01). Before refusing, the CMVM notifies the applicants and gives them at most 10 days to remedy the insufficiency and comment; this is the longest period it may give. -/
def art102MaxCureDays : Nat := 10

inductive Art102Step | noGround | mustNotifyFirst | refuse | groundRemedied
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 102 n.º 1 (vigor 1900-01-01). Refusal is mandatory when a ground of article 22 n.º 1 a), b) or n.º 2 exists; under n.º 2 it must be preceded by a notice with a period of at most 10 days, and if the insufficiency is remedied in it there is nothing to refuse. -/
def art102Step (ground : Bool) (noticeGiven : Bool) (remediedInPeriod : Bool) : Art102Step :=
  if !ground then .noGround
  else if !noticeGiven then .mustNotifyFirst
  else if remediedInPeriod then .groundRemedied
  else .refuse

/-- Source: DL 56/2018 [anexo2] art. 102 n.º 2 (vigor 1900-01-01). The period given to the applicants is valid if it is at most 10 days. -/
def art102PeriodValid (days : Nat) : Bool := decide (days ≤ art102MaxCureDays)

theorem art102_no_refusal_without_notice (r : Bool) : art102Step true false r = .mustNotifyFirst := rfl

/-! ## Art. 103: lapse, renunciation, revocation -/

/-- Source: DL 56/2018 [anexo2] art. 103 n.º 1 (vigor 1900-01-01). The authorisation lapses if not used within 12 months of being granted (first use after that period, or none by `today`), or if activity ceased at least six months ago. -/
def art103Lapses (authorised : Date) (firstUse ceasedOn : Option Date) (today : Date) : Bool :=
  let notUsedInTime :=
    match firstUse with
    | none => decide (addMonths authorised 12 < today)
    | some u => decide (addMonths authorised 12 < u)
  let ceased :=
    match ceasedOn with
    | none => false
    | some c => decide (addMonths c 6 ≤ today)
  notUsedInTime || ceased

/-- Source: DL 56/2018 [anexo2] art. 103 n.º 2 n.º 3 (vigor 1900-01-01). The authorisation ends by lapse or express renunciation; the CMVM may revoke it for serious or systematic breach, false statements or irregular means, or when the conditions of the grant are no longer met. -/
def art103MayRevoke (graveOrSystematicBreach falseStatementsOrIrregular conditionsNoLongerMet : Bool) : Bool :=
  graveOrSystematicBreach || falseStatementsOrIrregular || conditionsNoLongerMet

/-- Source: DL 56/2018 [anexo2] art. 103 n.º 2 (vigor 1900-01-01). The authorisation is no longer in force when it has lapsed or the manager has expressly renounced it. -/
def art103Ended (lapsed renounced : Bool) : Bool := lapsed || renounced

theorem art103_cessation_exact : art103Lapses ⟨2024, 1, 1⟩ (some ⟨2024, 1, 1⟩) (some ⟨2024, 3, 15⟩) ⟨2024, 9, 15⟩ = true ∧
    art103Lapses ⟨2024, 1, 1⟩ (some ⟨2024, 1, 1⟩) (some ⟨2024, 3, 15⟩) ⟨2024, 9, 14⟩ = false := by
  decide

theorem art103_twelve_months : art103Lapses ⟨2024, 1, 1⟩ none none ⟨2025, 1, 1⟩ = false ∧
    art103Lapses ⟨2024, 1, 1⟩ none none ⟨2025, 1, 2⟩ = true := by decide

/-! ## Arts. 107 and 108: change of marketing strategy and reference Member State -/

/-- Source: DL 56/2018 [anexo2] art. 107 n.º 2 (vigor 1900-01-01). The manager must notify the CMVM, before implementing it, a change of marketing strategy made within two years of the initial authorisation that leads to another reference Member State. -/
def art107MustNotifyBefore (authorised changeDate : Date) (changesStrategy determinesOtherState : Bool) : Bool :=
  changesStrategy && determinesOtherState && decide (changeDate ≤ addMonths authorised 24)

/-- Source: DL 56/2018 [anexo2] art. 107 n.º 3 (vigor 1900-01-01). The notice must justify the assessment and give the new legal representative, established in the new reference Member State. -/
def art107NoticeComplete (justifiesAssessment givesRepresentativeInfo representativeInNewState : Bool) : Bool :=
  justifiesAssessment && givesRepresentativeInfo && representativeInNewState

/-- Source: DL 56/2018 [anexo2] art. 107 n.º 6 (vigor 1900-01-01). After ESMA's opinion the CMVM notifies its decision to the manager, the initial legal representative and ESMA, and to the authorities of the new reference State only if it agrees with ESMA's assessment. -/
def art107DecisionRecipients (agreesWithEsma : Bool) : List Recipient :=
  [.thirdCountryManager, .legalRepresentative, .esma] ++ (if agreesWithEsma then [.homeStateAuthorities] else [])

/-- Source: DL 56/2018 [anexo2] art. 107 n.º 7 (vigor 1900-01-01). The CMVM's competence over the manager ends from the date the file is transmitted to the new reference State. -/
def art107CmvmCompetent (transmitted : Option Date) (today : Date) : Bool :=
  match transmitted with
  | none => true
  | some t => decide (today < t)

/-- Source: DL 56/2018 [anexo2] art. 107 n.º 8 (vigor 1900-01-01). If the CMVM's final assessment is contrary to ESMA's opinion it must give reasons and inform ESMA, the authorities of the other Member States where the AIF are marketed, and, where applicable, those of the AIF's home States. -/
def art107ContraryToEsmaInform (homeStatesApplicable : Bool) : List Recipient :=
  [.esma, .hostStateAuthorities] ++ (if homeStatesApplicable then [.homeStateAuthorities] else [])

/-- Source: DL 56/2018 [anexo2] art. 108 n.º 1 (vigor 1900-01-01). The CMVM must require the manager to indicate the reference State on the strategy actually followed when, within two years of authorisation, the activity shows the declared strategy was not followed, false statements were made about it, or art. 107 n.ºs 2 and 3 were breached. -/
def art108MustRequireIndication (authorised eventDate : Date) (strategyNotFollowed falseStatements breachedArt107 : Bool) : Bool :=
  decide (eventDate ≤ addMonths authorised 24) && (strategyNotFollowed || falseStatements || breachedArt107)

/-- Source: DL 56/2018 [anexo2] art. 108 n.º 2 (vigor 1900-01-01). The authorisation is revoked if the manager does not comply with the CMVM's request. -/
def art108Revoked (requested complied : Bool) : Bool := requested && !complied

/-- Source: DL 56/2018 [anexo2] art. 108 n.º 3 (vigor 1900-01-01). After the two-year period a manager that changed its strategy may apply to change its reference Member State. -/
def art108MayRequestChange (authorised changeDate : Date) (changedStrategy : Bool) : Bool :=
  changedStrategy && decide (addMonths authorised 24 < changeDate)

/-- No change date is both inside the art. 107 n.º 2 window and after it (art. 108 n.º 3): the two regimes partition the dates. -/
theorem art107_108_partition (a c : Date) :
    (art107MustNotifyBefore a c true true = true) ↔ ¬ (art108MayRequestChange a c true = true) := by
  simp [art107MustNotifyBefore, art108MayRequestChange, date_le_iff, date_lt_iff]

theorem art107_notified_when_agree : art107DecisionRecipients true = art107DecisionRecipients false ++ [.homeStateAuthorities] := rfl

/-! ## Art. 111: freedom of establishment and services -/

inductive Art111Mode | direct | branch
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 111 n.º 2 n.º 3 (vigor 1900-01-01). The communication to the Banco de Portugal and the CMVM must name the Member States and give an activities programme; for a branch also the organisation, the address for documents and the persons responsible. -/
def art111CommunicationComplete (mode : Art111Mode) (statesAndProgramme : Bool) (branchOrganisation branchAddress branchManagers : Bool) : Bool :=
  statesAndProgramme && (mode == .direct || (branchOrganisation && branchAddress && branchManagers))

/-- Source: DL 56/2018 [anexo2] art. 111 n.º 4 (vigor 1900-01-01). The CMVM sends the documentation to the host authorities within one month of receipt (direct management, n.º 2) or two months (branch, n.º 3). -/
def art111SendDeadline (received : Date) : Art111Mode → Date
  | .direct => addMonths received 1
  | .branch => addMonths received 2

/-- Source: DL 56/2018 [anexo2] art. 111 n.º 4 (vigor 1900-01-01). The Banco de Portugal gives its favourable opinion within 20 days (counted from the request, a reading). -/
def art111BdpOpinionDue (requested : Date) : Date := requested.addDays 20

/-- Source: DL 56/2018 [anexo2] art. 111 n.º 4 n.º 5 (vigor 1900-01-01). The documentation is sent only after a favourable opinion of the Banco de Portugal, and if both authorities consider that the management complies and will comply with the Regime Geral and the manager otherwise complies. -/
def art111MayTransmit (bdpFavourable cmvmConsidersCompliant bdpConsidersCompliant otherwiseCompliant : Bool) : Bool :=
  bdpFavourable && cmvmConsidersCompliant && bdpConsidersCompliant && otherwiseCompliant

/-- Source: DL 56/2018 [anexo2] art. 111 n.º 7 (vigor 1900-01-01). The manager may start providing services in the host States from the date of the CMVM's notification of the transmission. -/
def art111MayStartServices (notifiedOn : Option Date) (today : Date) : Bool :=
  match notifiedOn with
  | none => false
  | some n => decide (n ≤ today)

/-- Adding more months always gives a later date (the clamped day never matters, being at most 31). -/
theorem addMonths_lt (t : Date) (n n' : Nat) (h : n < n') : addMonths t n < addMonths t n' := by
  rw [date_lt_iff]
  have h1 := dim_le ((t.y * 12 + (t.m - 1) + n) / 12) ((t.y * 12 + (t.m - 1) + n) % 12 + 1)
  have h2 := dim_le ((t.y * 12 + (t.m - 1) + n') / 12) ((t.y * 12 + (t.m - 1) + n') % 12 + 1)
  have h3 := dim_ge ((t.y * 12 + (t.m - 1) + n) / 12) ((t.y * 12 + (t.m - 1) + n) % 12 + 1)
  simp only [addMonths, Date.key]
  omega

/-- The two-month branch deadline is later than the one-month direct-management deadline. -/
theorem art111_branch_later (r : Date) : art111SendDeadline r .direct ≤ art111SendDeadline r .branch := by
  simp only [art111SendDeadline]
  exact Nat.le_of_lt (addMonths_lt r 1 2 (by decide))

/-! ## Art. 112: changes to the elements communicated -/

/-- Source: DL 56/2018 [anexo2] art. 112 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Changes are notified in writing to the CMVM at least one month
before they take effect when foreseen, immediately when unforeseen. -/
def art112NoticeTimely (foreseen : Bool) (noticeDate effectDate : Date) (notifiedImmediately : Bool) : Bool :=
  if foreseen then decide (noticeDate ≤ mesesAntes effectDate 1) else notifiedImmediately

/-- Notice on 31 January for 29 February: the last day was 29 January. -/
example : art112NoticeTimely true ⟨2024, 1, 31⟩ ⟨2024, 2, 29⟩ false = false := by decide

/-- Source: DL 56/2018 [anexo2] art. 112 n.º 2 (vigor 1900-01-01). On a prior notice of a foreseen change, the CMVM must in due time tell the managers the change cannot be adopted when it would put the management in breach or the manager is not compliant. -/
def art112MustObject (priorNoticeOfForeseenChange changeImpliesBreach managerNonCompliant : Bool) : Bool :=
  priorNoticeOfForeseenChange && (changeImpliesBreach || managerNonCompliant)

/-- Source: DL 56/2018 [anexo2] art. 112 n.º 3 (vigor 1900-01-01). The CMVM must take measures, including if necessary an express ban on marketing, when the manager adopts changes in breach of the CMVM's notice, unforeseen changes have the consequences of n.º 2, or the manager is non-compliant. -/
def art112MustTakeMeasures (adoptedInBreachOfNotice unforeseenWithConsequences managerNonCompliant : Bool) : Bool :=
  adoptedInBreachOfNotice || unforeseenWithConsequences || managerNonCompliant

theorem art112_one_month_exact :
    art112NoticeTimely true ⟨2024, 1, 10⟩ ⟨2024, 2, 10⟩ false = true ∧
    art112NoticeTimely true ⟨2024, 1, 11⟩ ⟨2024, 2, 10⟩ false = false := by decide

theorem art112_unforeseen_ignores_dates (a b : Date) (i : Bool) : art112NoticeTimely false a b i = i := rfl

/-! ## Art. 113: cooperation in supervision -/

/-- Source: DL 56/2018 [anexo2] art. 113 n.º 1 (vigor 1900-01-01). The CMVM gives the clarifications asked by the UCITS home State authority within 10 days of receiving the request. -/
def art113ClarificationDue (received : Date) : Date := received.addDays 10

inductive Art113Measure | ensureInformationOrEndBreach | askThirdCountrySupervisor | communicateMeasuresToHost
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 113 n.º 2 n.º 3 (vigor 1900-01-01). When the host authority reports a refusal to give required information or continued breach, the CMVM takes the measures to obtain the information or end the breach, additionally asks the third-country supervisor for a third-country manager, and communicates its measures to the host authority. -/
def art113Measures (thirdCountryManager : Bool) : List Art113Measure :=
  [.ensureInformationOrEndBreach] ++ (if thirdCountryManager then [.askThirdCountrySupervisor] else []) ++ [.communicateMeasuresToHost]

/-- Source: DL 56/2018 [anexo2] art. 113 n.º 4 (vigor 1900-01-01). The Banco de Portugal or the CMVM may revoke the authorisation or cancel the registration of the manager of a UCITS authorised in another Member State only after consulting the home State authorities. -/
def art113MayRevokeOrCancel (managesUcitsOfOtherState consultedHomeAuthorities : Bool) : Bool :=
  !managesUcitsOfOtherState || consultedHomeAuthorities

/-- Source: DL 56/2018 [anexo2] art. 113 n.º 5 (vigor 1900-01-01). The CMVM, after prior information to the Banco de Portugal, must immediately notify the UCITS home State authorities of problems that may materially affect the manager's capacity or of non-compliance with chapter I of title II. -/
def art113MustNotifyHome (materialProblem breachOfChapterI : Bool) : Bool := materialProblem || breachOfChapterI

theorem art113_third_country_extra : art113Measures true = [Art113Measure.ensureInformationOrEndBreach] ++ [.askThirdCountrySupervisor] ++ [.communicateMeasuresToHost] := rfl

/-! ## Art. 120: depositary -/

/-- Facts about an investment firm for art. 120 n.º 2 b): custody authorisation, capital requirements under article 92 of Regulation (UE) 575/2013 including operational risk, and requirements i) to ix). -/
structure InvestmentFirmFacts where
  authorisedForCustody : Bool
  ownFundsRequirementsAndOperationalRisk : Bool
  infrastructure : Bool -- i)
  policiesAndProcedures : Bool -- ii)
  soundAdminAndInternalControl : Bool -- iii)
  conflictsOfInterest : Bool -- iv)
  records : Bool -- v)
  continuity : Bool -- vi)
  repute : Bool -- vii)
  collectiveSuitability : Bool -- viii)
  honesty : Bool -- ix)
  deriving Repr

/-- Source: DL 56/2018 [anexo2] art. 120 n.º 2 b) (vigor 1900-01-01). An investment firm may be a depositary if authorised for custody, subject to the own-funds requirements, and it meets all of requirements i) to ix). -/
def InvestmentFirmFacts.eligible (f : InvestmentFirmFacts) : Bool :=
  f.authorisedForCustody && f.ownFundsRequirementsAndOperationalRisk && f.infrastructure && f.policiesAndProcedures &&
  f.soundAdminAndInternalControl && f.conflictsOfInterest && f.records && f.continuity && f.repute && f.collectiveSuitability && f.honesty

/-- Candidate depositary: a credit institution (is it one of those of article 3 a) to d) of the RGICSF; own funds) or an investment firm. -/
inductive DepositaryKind
  | creditInstitution (isArt3AToD : Bool) (ownFunds : Cents)
  | investmentFirm (facts : InvestmentFirmFacts)

/-- Source: DL 56/2018 [anexo2] art. 120 n.º 2 n.º 3 (vigor 1900-01-01). A depositary must be established in Portugal and be a credit institution of article 3 a) to d) of the RGICSF with own funds of at least EUR 5 000 000, or an investment firm meeting art. 120 n.º 2 b). -/
def art120Eligible (establishedInPortugal : Bool) : DepositaryKind → Bool
  | .creditInstitution isA ownFunds => establishedInPortugal && isA && decide (500000000 ≤ ownFunds)
  | .investmentFirm f => establishedInPortugal && f.eligible

/-- Source: DL 56/2018 [anexo2] art. 120 n.º 1 (vigor 1900-01-01). The portfolio assets of an organism are entrusted to a single depositary. -/
def art120SingleDepositary (numberOfDepositaries : Nat) : Bool := numberOfDepositaries == 1

/-- Source: DL 56/2018 [anexo2] art. 120 n.º 4 n.º 5 (vigor 1900-01-01). Services to entities outside the depositary's consolidation perimeter must be on non-discriminatory economic terms; the CMVM may ask the reasons for a refusal to provide them. -/
def art120NonDiscriminationOk (outsidePerimeter nonDiscriminatoryTerms : Bool) : Bool := !outsidePerimeter || nonDiscriminatoryTerms

/-- Source: DL 56/2018 [anexo2] art. 120 n.º 5 (vigor 1900-01-01). The CMVM may ask the depositary to justify a refusal to serve an entity outside its consolidation perimeter. -/
def art120CmvmMayAskJustification (outsidePerimeter refused : Bool) : Bool := outsidePerimeter && refused

theorem art120_own_funds_cliff :
    art120Eligible true (.creditInstitution true 499999999) = false ∧
    art120Eligible true (.creditInstitution true 500000000) = true := by decide

theorem art120_must_be_established_in_portugal (k : DepositaryKind) : art120Eligible false k = false := by
  cases k <;> simp [art120Eligible]

/-! ## Art. 125: replacement of the depositary -/

inductive Requester | organism | manager
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 125 n.º 2 (vigor 1900-01-01). The replacement needs CMVM authorisation, requested by the organism if it has corporate form and otherwise by the manager. -/
def art125Requester (corporateForm : Bool) : Requester := if corporateForm then .organism else .manager

/-- Source: DL 56/2018 [anexo2] art. 125 n.º 2 (vigor 1900-01-01). The request is made with the express agreement of the current and the future depositary or, exceptionally and duly justified, unilaterally by one of them. -/
def art125RequestValid (agreementOfBoth unilateral exceptionalAndJustified : Bool) : Bool :=
  agreementOfBoth || (unilateral && exceptionalAndJustified)

/-- Source: DL 56/2018 [anexo2] art. 125 n.º 3 (vigor 1900-01-01). The decision is notified within 15 days of receipt of the completely instructed request. -/
def art125Deadline (received : Date) : Date := received.addDays 15

inductive Art125Outcome | authorised | refused | deemedAuthorised
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 125 n.º 6 (vigor 1900-01-01). If the CMVM has not decided by the end of the period the authorisation is deemed granted. `decision` is the date and content (`true` = granted) of a decision notified. -/
def art125Outcome (received : Date) (decision : Option (Date × Bool)) : Art125Outcome :=
  match decision with
  | none => .deemedAuthorised
  | some (d, g) => if d ≤ art125Deadline received then (if g then .authorised else .refused) else .deemedAuthorised

/-- Source: DL 56/2018 [anexo2] art. 125 n.º 3 (vigor 1900-01-01). The replacement takes place at the end of the month after the month of authorisation, or on another date indicated by the requester with the express agreement of all the entities of n.º 2. -/
def art125ReplacementDate (authorisedOn : Date) (agreedOtherDate : Option Date) : Date :=
  match agreedOtherDate with
  | some d => d
  | none => endOfNextMonth authorisedOn

theorem art125_silence_authorises (r : Date) : art125Outcome r none = .deemedAuthorised := rfl

theorem art125_late_refusal_is_ineffective (r d : Date) (h : ¬ d ≤ art125Deadline r) :
    art125Outcome r (some (d, false)) = .deemedAuthorised := by
  simp [art125Outcome, h]

theorem art125_default_date_example : art125ReplacementDate ⟨2024, 1, 31⟩ none = ⟨2024, 2, 29⟩ ∧
    art125ReplacementDate ⟨2024, 12, 5⟩ none = ⟨2025, 1, 31⟩ := by decide

/-- The default replacement date is after the authorisation date. -/
theorem art125_default_date_after (t : Date) (h : 1 ≤ t.m) (h3 : t.d ≤ 31) :
    t < art125ReplacementDate t none := by
  rw [date_lt_iff]
  have h1 := dim_ge ((t.y * 12 + (t.m - 1) + 1) / 12) ((t.y * 12 + (t.m - 1) + 1) % 12 + 1)
  simp only [art125ReplacementDate, endOfNextMonth, addMonths, Date.key]
  omega

/-! ## Art. 128: content of the depositary contract -/

inductive ContractRegime | ucits | aif
  deriving DecidableEq, Repr

/-- Content items of the depositary contract (art. 128). -/
structure DepositaryContract where
  remuneration : Bool -- n.º 1
  minimumContentOfDelegatedRegulation : Bool -- n.º 1 a) UCITS (Reg. Delegado 2016/438 art. 2) or b) AIF (Reg. Delegado 231/2013 art. 83)
  informationList : Bool -- n.º 4 a)
  confidentiality : Bool -- n.º 4 b)
  amlResponsibilities : Bool -- n.º 4 c)
  confidentialityLeavesSupervisorsAccess : Bool -- n.º 5
  subcontractingDataCommitment : Bool -- n.º 6 a)
  subcontractingCriteriaCommitment : Bool -- n.º 6 b)
  subcontractingLiabilityStatement : Bool -- n.º 6 c)
  duration : Bool -- n.º 7 a)
  amendmentAndTermination : Bool -- n.º 7 b)
  handoverProcedure : Bool -- n.º 7 c)
  electronicRecordKeeping : Bool -- n.º 7 d)
  deriving Repr

/-- Source: DL 56/2018 [anexo2] art. 128 n.º 1 n.º 4 n.º 5 n.º 6 n.º 7 (vigor 1900-01-01). The contract must include the remuneration and the minimum content of the delegated regulation for the regime (UCITS or AIF), the information-exchange, confidentiality and AML items (without hindering supervisors' access), the subcontracting items if subcontracting is foreseen, and the matters of n.º 7 (the electronic record only where electronic means are accepted). -/
def art128ContractComplete (c : DepositaryContract) (subcontractingForeseen electronicMeansAccepted : Bool) : Bool :=
  c.remuneration && c.minimumContentOfDelegatedRegulation &&
  c.informationList && c.confidentiality && c.amlResponsibilities && c.confidentialityLeavesSupervisorsAccess &&
  (!subcontractingForeseen || (c.subcontractingDataCommitment && c.subcontractingCriteriaCommitment && c.subcontractingLiabilityStatement)) &&
  c.duration && c.amendmentAndTermination && c.handoverProcedure && (!electronicMeansAccepted || c.electronicRecordKeeping)

/-- The delegated regulation that supplies the minimum content: article 2 of Regulation 2016/438 (UCITS) or article 83 of Regulation 231/2013 (AIF). -/
def art128DelegatedRegulationArticle : ContractRegime → Nat
  | .ucits => 2
  | .aif => 83

/-! ## Art. 128-A: centralised system run by the depositary -/

/-- Source: DL 56/2018 [anexo2] art. 128-A n.º 2 (vigor 1900-01-01). A credit institution may manage a centralised securities system for the units of each organism it is depositary of, without CMVM registration or authorisation, if cumulatively: the management regulation says so and names the registering intermediaries; the units are not admitted to a regulated market, MTF or OTF; and it complies with article 22 n.º 3 d) and e) and article 24 of Delegated Regulation 2017/565. -/
def art128AMayManageSystem (isCreditInstitution isDepositary inManagementRegulation unitsNotAdmittedToTrading complies565 : Bool) : Bool :=
  isCreditInstitution && isDepositary && inManagementRegulation && unitsNotAdmittedToTrading && complies565

/-- Source: DL 56/2018 [anexo2] art. 128-A n.º 4 n.º 5 (vigor 1900-01-01). Registering intermediaries immediately tell the depositary of the first individualised account; the depositary may bar other intermediaries from holding accounts, and force transfers, for breach of the system's rules. -/
def art128ADepositaryMayForceTransfer (breachOfSystemRules : Bool) : Bool := breachOfSystemRules

/-- Source: DL 56/2018 [anexo2] art. 128-A n.º 6 n.º 7 (vigor 1900-01-01). Compliance reports: monthly by the internal control unit and yearly by internal audit; the annual report, and the monthly reports that identify failures, go to the board of directors. -/
def art128AReportMustReachBoard (annual : Bool) (identifiesFailures : Bool) : Bool := annual || identifiesFailures

/-- Source: DL 56/2018 [anexo2] art. 128-A n.º 8 (vigor 1900-01-01). Reading 1: the five years of retention run from the date the report is finished. -/
def retentionEndFromFinalisation (finalised : Date) : Date := addMonths finalised 60

/-- Source: DL 56/2018 [anexo2] art. 128-A n.º 8 (vigor 1900-01-01). Reading 2: the five years of retention run from the date of its presentation to the administration body. -/
def retentionEndFromPresentation (presented : Date) : Date := addMonths presented 60

theorem art128A_readings_differ : retentionEndFromFinalisation ⟨2024, 1, 31⟩ ≠ retentionEndFromPresentation ⟨2024, 3, 1⟩ := by decide

theorem art128A_board_always_sees_annual (f : Bool) : art128AReportMustReachBoard true f = true := rfl

/-! ## Art. 141: investing in other organisms -/

/-- Links between the investing organism and the organism it invests in (art. 141 n.º 1). -/
structure Art141Link where
  sameManagerDirectOrSubcontracted : Bool
  sameMarketingEntity : Bool
  groupOrDomination : Bool
  commonManagement : Bool
  capitalHolding : Rate -- direct or indirect, milli-percent
  deriving Repr

/-- Source: DL 56/2018 [anexo2] art. 141 n.º 1 (vigor 1900-01-01). Subscription and redemption fees cannot be charged when the target organism is managed or marketed by the same manager, or by an entity in a domination or group relationship, or linked by common management or by a direct or indirect capital holding above 20 %. -/
def art141FeesForbidden (l : Art141Link) : Bool :=
  l.sameManagerDirectOrSubcontracted || l.sameMarketingEntity || l.groupOrDomination || l.commonManagement || decide (20000 < l.capitalHolding)

/-- Source: DL 56/2018 [anexo2] art. 141 n.º 1 (vigor 1900-01-01). A subscription or redemption fee is allowed only if the link does not forbid fees, or the fee is zero. -/
def art141FeeAllowed (l : Art141Link) (fee : Cents) : Bool := !art141FeesForbidden l || decide (fee = 0)

/-- Source: DL 56/2018 [anexo2] art. 141 n.º 2 (vigor 1900-01-01). An organism that plans to invest 30 % or more of its assets in units of other organisms must state in its constitutive documents the maximum management fees chargeable at both levels. -/
def art141MustStateMaxFees (investedInOrganisms totalAssets : Cents) : Bool := decide (30 * totalAssets ≤ 100 * investedInOrganisms)

theorem art141_holding_threshold_strict (l : Art141Link) (h : l = ⟨false, false, false, false, 20000⟩) : art141FeesForbidden l = false := by
  subst h; decide

theorem art141_just_above : art141FeesForbidden ⟨false, false, false, false, 20001⟩ = true := by decide

theorem art141_thirty_percent_inclusive : art141MustStateMaxFees 30 100 = true ∧ art141MustStateMaxFees 29 100 = false := by decide

/-! ## Art. 143: valuation and disclosure -/

inductive OicType | ucits | oiavmOpen | oiavmClosed | oii | oianf
  deriving DecidableEq, Repr

inductive Periodicity | everyBusinessDay | everyMonths (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 143 n.º 2 (vigor 1900-01-01). Loosest periodicity of valuation and disclosure: every business day for UCITS (up to one month if the CMVM authorises), monthly for open OIAVM, OII and closed OIAVM, monthly for OIAnF (up to six months if the CMVM authorises). -/
def art143LoosestPeriodicity (t : OicType) (cmvmAuthorisesLonger : Bool) : Periodicity :=
  match t, cmvmAuthorisesLonger with
  | .ucits, false => .everyBusinessDay
  | .ucits, true => .everyMonths 1
  | .oianf, true => .everyMonths 6
  | _, _ => .everyMonths 1

/-- Source: DL 56/2018 [anexo2] art. 143 n.º 2 (vigor 1900-01-01). The value is due on every subscription, redemption, repayment or cancellation, and in any case when the periodicity has run out: with at most one business day since the previous valuation, or by the previous date plus the months allowed. -/
def art143ValuationDue (t : OicType) (auth : Bool) (eventToday : Bool) (previous today : Date) (businessDaysSincePrevious : Nat) : Bool :=
  eventToday ||
  match art143LoosestPeriodicity t auth with
  | .everyBusinessDay => decide (1 ≤ businessDaysSincePrevious)
  | .everyMonths n => decide (addMonths previous n ≤ today)

theorem art143_authorisation_only_for_ucits_and_oianf (t : OicType) (h : t ≠ .ucits ∧ t ≠ .oianf) :
    art143LoosestPeriodicity t true = art143LoosestPeriodicity t false := by
  obtain ⟨h1, h2⟩ := h
  cases t <;> simp_all [art143LoosestPeriodicity]

theorem art143_oianf_six_months : art143LoosestPeriodicity .oianf true = .everyMonths 6 := rfl

/-! ## Art. 144: valuation of real estate -/

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 1 a) (vigor 1900-01-01). A periodic valuation by at least two experts is overdue when more than 12 months have passed since the last one, or, for open OII, more than the redemption period when that is shorter. -/
def art144PeriodicOverdue (lastValuation today : Date) (openOiiRedemptionMonths : Option Nat) : Bool :=
  decide (addMonths lastValuation (min 12 (openOiiRedemptionMonths.getD 12)) < today)

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 1 b) d) f) (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Valuations before an acquisition or disposal
(reference date at most six months before the contract date), before a capital increase or
reduction, and before in-kind liquidation (valuation at most six months before the operation) must
be recent enough. -/
def art144RecentEnough (valuationDate operationDate : Date) : Bool :=
  withinMonthsBefore 6 valuationDate operationDate

/-- Operation on 31 August: the valuation may be of 28 February, not of the 27th. -/
example :
    art144RecentEnough ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = true ∧
    art144RecentEnough ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = false := by decide

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 1 e) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Before a merger or split of OII a new valuation is
required if the last one was made more than six months before the effective date. -/
def art144NewValuationBeforeMergerSplit (lastValuation effectDate : Date) : Bool :=
  decide (lastValuation < mesesAntes effectDate 6)

/-- Effect on 31 August: a valuation of 27 February is too old, and one of the 28th is not. -/
example :
    art144NewValuationBeforeMergerSplit ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = true ∧
    art144NewValuationBeforeMergerSplit ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = false := by decide

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 1 c) (vigor 1900-01-01). Two valuers are needed whenever one of the periodic or operation triggers applies, or circumstances likely to change the value significantly occur (a `Bool` input). -/
def art144NeedsTwoValuers (periodicOverdue operationTrigger significantChange : Bool) : Bool :=
  periodicOverdue || operationTrigger || significantChange

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 2 (vigor 1900-01-01). For construction projects: a valuation before the start; at least every 12 months and when circumstances change significantly; and, for capital increase, reduction, merger, split or liquidation, at most three months before. -/
def art144ConstructionBeforeStart (valuationDate startDate : Date) : Bool := decide (valuationDate ≤ startDate)

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 2 c) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. For construction projects, the valuation preceding a
capital operation, merger, split or liquidation is at most three months old. -/
def art144ConstructionRecentEnough (valuationDate operationDate : Date) : Bool :=
  withinMonthsBefore 3 valuationDate operationDate

/-- Operation on 31 May: the valuation may be of 28 February, not of the 27th. -/
example :
    art144ConstructionRecentEnough ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ = true ∧
    art144ConstructionRecentEnough ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ = false := by decide

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 2 b) (vigor 1900-01-01). Construction projects: valuation overdue after 12 months. -/
def art144ConstructionOverdue (lastValuation today : Date) : Bool := decide (addMonths lastValuation 12 < today)

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 5 (vigor 1900-01-01). The two values differ by more than 20 % of the lower one, so a third valuer is required. -/
def art144ThirdValuerRequired (v1 v2 : Int) : Bool := decide (20 * min v1 v2 < 100 * (max v1 v2 - min v1 v2))

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 4 (vigor 1900-01-01). With two valuations (no third needed) the value is their simple average; twice the value is returned so that no rounding is invented. -/
def art144ValueDoubledTwo (v1 v2 : Int) : Int := v1 + v2

/-- Absolute closeness: the pair `p` is strictly closer than `q`. -/
def absLess (p q : Int × Int) : Bool := decide ((p.1 - p.2).natAbs < (q.1 - q.2).natAbs)

/-- Relative closeness (as in n.º 5, relative to the lower value): the pair `p` is strictly closer than `q`. -/
def relLess (p q : Int × Int) : Bool :=
  let lp := min p.1 p.2
  let hp := max p.1 p.2
  let lq := min q.1 q.2
  let hq := max q.1 q.2
  decide ((hp - lp) * lq < (hq - lq) * lp)

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 6 (vigor 1900-01-01). Admissible values (doubled) once there are three valuations: the third if it equals the average of the first two, otherwise the average of the two closest to each other (several if the closest pairs tie). -/
def art144ThirdCandidates (less : Int × Int → Int × Int → Bool) (v1 v2 v3 : Int) : List Int :=
  if 2 * v3 = v1 + v2 then [2 * v3]
  else
    let ps := [(v1, v2), (v1, v3), (v2, v3)]
    (ps.filter fun p => ps.all fun q => !less q p).map fun p => p.1 + p.2

/-- Whether art. 144 n.º 6 fixes one value. -/
def art144Determinate (less : Int × Int → Int × Int → Bool) (v1 v2 v3 : Int) : Bool :=
  match art144ThirdCandidates less v1 v2 v3 with
  | [] => false
  | x :: xs => xs.all (· == x)

/-- Source: DL 56/2018 [anexo2] art. 144 n.º 7 (vigor 1900-01-01). From entry into the organism's assets until a valuation required under n.ºs 1 and 2 is made, the property is valued at acquisition cost. -/
def art144ValueBasis (requiredValuationDone : Bool) : Bool := requiredValuationDone

theorem art144_twenty_percent_boundary : art144ThirdValuerRequired 100 120 = false ∧ art144ThirdValuerRequired 100 121 = true := by decide

theorem art144_symmetric (a b : Int) : art144ThirdValuerRequired a b = art144ThirdValuerRequired b a := by
  simp [art144ThirdValuerRequired, Int.min_comm, Int.max_comm]

theorem art144_third_equals_average : art144ThirdCandidates absLess 100 200 150 = [300] := by decide

theorem art144_third_picks_closest_pair : art144ThirdCandidates absLess 100 200 110 = [210] := by decide

/-- Absolute closeness: valuations 100, 200 and 300 are in arithmetic progression, so the pairs
(100, 200) and (200, 300) are equally close; the third value is not the average of the first two,
and the text gives two values (150 and 250). -/
theorem art144_third_value_tie_abs :
    art144ThirdValuerRequired 100 200 = true ∧ art144ThirdCandidates absLess 100 200 300 = [300, 500] ∧
    art144Determinate absLess 100 200 300 = false := by decide

/-- Relative closeness, as in n.º 5: valuations 100, 200 and 400 have a relative gap of 100 %
between 100 and 200 and between 200 and 400, so again two admissible values (150 and 300). -/
theorem art144_third_value_tie_rel :
    art144ThirdValuerRequired 100 200 = true ∧ art144ThirdCandidates relLess 100 200 400 = [300, 600] ∧
    art144Determinate relLess 100 200 400 = false := by decide

/-! ## Art. 145: plurality and rotation of valuers -/

/-- A valuation: the experts (by number) that took part. -/
abbrev Valuation := List Nat

/-- Source: DL 56/2018 [anexo2] art. 145 n.º 2 (vigor 1900-01-01). Each valuation must include at least one expert who did not take part in the previous valuation. -/
def art145NewValuerPresent (previous current : Valuation) : Bool := current.any fun e => !previous.contains e

/-- Source: DL 56/2018 [anexo2] art. 145 n.º 3 a) (vigor 1900-01-01). The same expert cannot value a property on more than two successive dates (history oldest first). -/
def art145NoThreeInARow (e : Nat) : List Valuation → Bool
  | a :: b :: c :: rest => !(a.contains e && b.contains e && c.contains e) && art145NoThreeInARow e (b :: c :: rest)
  | _ => true

/-- Source: DL 56/2018 [anexo2] art. 145 n.º 3 b) (vigor 1900-01-01). In a four-year period the same expert cannot take part in more than 50 % of the valuations. -/
def art145HalfLimit (e : Nat) (valuationsInPeriod : List Valuation) : Bool :=
  decide (2 * (valuationsInPeriod.filter (·.contains e)).length ≤ valuationsInPeriod.length)

/-- Source: DL 56/2018 [anexo2] art. 145 n.º 3 b) (vigor 1900-01-01). The 50 % limit checked on every four-year window (48 months) starting at a valuation date; valuations are `(date, experts)`. -/
def art145HalfLimitAllWindows (e : Nat) (vs : List (Date × Valuation)) : Bool :=
  vs.all fun s => art145HalfLimit e ((vs.filter fun v => decide (s.1 ≤ v.1) && decide (v.1 < addMonths s.1 48)).map (·.2))

/-- Source: DL 56/2018 [anexo2] art. 145 n.º 4 (vigor 1900-01-01). Construction or rehabilitation projects and significant works are excepted from n.ºs 2 and 3: the same experts may make all valuations until the project is completed. -/
def art145RotationApplies (constructionOrSignificantWorks : Bool) : Bool := !constructionOrSignificantWorks

theorem art145_three_in_a_row : art145NoThreeInARow 1 [[1, 2], [1, 3], [1, 4]] = false ∧ art145NoThreeInARow 1 [[1, 2], [1, 3], [2, 4], [1, 5]] = true := by decide

/-- A window containing a single valuation always breaks the 50 % limit for each of its experts. -/
theorem art145_3b_single_valuation (e : Nat) (v : Valuation) (h : v.contains e = true) : art145HalfLimit e [v] = false := by
  have h' : (e ∈ v) := List.contains_iff_mem.mp h
  simp [art145HalfLimit, h']

theorem art145_half_limit_example : art145HalfLimit 1 [[1, 2], [3, 4], [1, 5], [6, 7]] = true ∧ art145HalfLimit 1 [[1, 2], [3, 4], [1, 5]] = false := by decide

/-! ## Art. 146: limits on holdings (UCITS) -/

/-- Categories of art. 146 n.º 3 and the limit of each, in milli-percent. -/
inductive HoldingKind | nonVotingShares | bonds | unitsOfUcitsOrOiavm
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 146 n.º 3 (vigor 1900-01-01). The UCITS managed together cannot hold more than 20 % of the non-voting shares of an issuer, 50 % of its bonds, or 60 % of the units of the same UCITS or OIAVM. -/
def art146Limit : HoldingKind → Rate
  | .nonVotingShares => 20000
  | .bonds => 50000
  | .unitsOfUcitsOrOiavm => 60000

/-- Source: DL 56/2018 [anexo2] art. 146 n.º 3 (vigor 1900-01-01). The holding (units held out of the total of the issuer) is within the limit; exactly the limit is allowed ("mais de"). -/
def art146WithinLimit (k : HoldingKind) (held total : Nat) : Bool := decide (held * 100000 ≤ (art146Limit k).toNat * total)

/-- Source: DL 56/2018 [anexo2] art. 146 n.º 2 (vigor 1900-01-01). The manager cannot, for all the UCITS it manages, acquire shares conferring more than 20 % of the voting rights in an entity or allowing significant influence over its management. -/
def art146VotingAllowed (votingRightsHeld votingRightsTotal : Nat) (significantInfluence : Bool) : Bool :=
  decide (votingRightsHeld * 100000 ≤ 20000 * votingRightsTotal) && !significantInfluence

/-- Source: DL 56/2018 [anexo2] art. 146 n.º 1 (vigor 1900-01-01). The manager acting jointly with relevant persons or closely linked entities cannot carry out, for all the UCITS, operations liable to give it significant influence over any entity. -/
def art146JointInfluenceAllowed (operationLikelyToGiveSignificantInfluence : Bool) : Bool := !operationLikelyToGiveSignificantInfluence

theorem art146_boundaries :
    art146WithinLimit .nonVotingShares 20 100 = true ∧ art146WithinLimit .nonVotingShares 21 100 = false ∧
    art146WithinLimit .bonds 50 100 = true ∧ art146WithinLimit .unitsOfUcitsOrOiavm 61 100 = false := by decide

theorem art146_limits_ordered : art146Limit .nonVotingShares < art146Limit .bonds ∧ art146Limit .bonds < art146Limit .unitsOfUcitsOrOiavm := by decide

/-! ## Art. 147: forbidden operations -/

/-- Facts about the counterparty for the categories of art. 147 n.º 1 a) to j). Percentages in milli-percent. -/
structure Counterparty where
  isPromoterOfCorporateOrganism : Bool -- a)
  isManagerItself : Bool -- b)
  isHeteroManagedCorporateOrganism : Bool -- c)
  holdingInManagerOrOrganism : Rate -- d) capital or voting rights held in the manager or the heteromanaged corporate organism
  inDominionOrGroupWithManager : Bool -- e)
  holdingOfManagerOrGroup : Rate -- f) held by the manager or a group entity in the counterparty
  isDepositary : Bool -- g)
  relatedToDepositaryByDToF : Bool -- g) in a relation of d) to f) with the depositary
  isOrganMemberOfAToG : Bool -- h)
  isStaffOfAToF : Bool -- i)
  isOtherOrganismSameOrRelatedManagers : Bool -- j)
  deriving Repr

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 1 (vigor 1900-01-01). The counterparty is in one of the categories a) to j) (shareholdings above 10 % for d) and above 20 % for f)). -/
def Counterparty.listed (c : Counterparty) : Bool :=
  c.isPromoterOfCorporateOrganism || c.isManagerItself || c.isHeteroManagedCorporateOrganism || decide (10000 < c.holdingInManagerOrOrganism) ||
  c.inDominionOrGroupWithManager || decide (20000 < c.holdingOfManagerOrGroup) || c.isDepositary || c.relatedToDepositaryByDToF ||
  c.isOrganMemberOfAToG || c.isStaffOfAToF || c.isOtherOrganismSameOrRelatedManagers

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 1 (vigor 1900-01-01). The manager cannot carry out, for the organisms it manages, an operation liable to cause a conflict of interest with a listed counterparty. -/
def art147Forbidden (c : Counterparty) (liableToConflict : Bool) : Bool := c.listed && liableToConflict

/-- Facts for the exception of art. 147 n.º 2. -/
structure Art147_2Facts where
  regulatedMarketOrMtfAnonymous : Bool -- a)
  priceBetterThanMarketOrFirmOffers : Bool -- b) i)
  clearProvenAdvantage : Bool -- b) i), ii) and v)
  noTradesOrBidsIn15Days : Bool -- b) ii)
  publicOfferWithAdmissionUndertaking : Bool -- b) iii) 1.º
  issuerHasSameTypeAdmitted : Bool -- b) iii) 2.º
  netRedemptions : Cents -- b) iv)
  netAssetValue : Cents
  redemptionWindowDays : Nat
  noLiquidMeansAndBorrowingExhausted : Bool
  clearProvenDisadvantage : Bool

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 2 b) iv) (vigor 1900-01-01). Net redemption requests exceed 10 % of the organism's net asset value within a period of at most five days. -/
def Art147_2Facts.redemptionPressure (f : Art147_2Facts) : Bool :=
  decide (10 * f.netAssetValue < 100 * f.netRedemptions) && decide (f.redemptionWindowDays ≤ 5)

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 2 (vigor 1900-01-01). Buying or selling financial instruments with listed counterparties is allowed on a regulated market or MTF with an unknown counterparty, or if one of conditions i) to v) holds (iii) at purchase: the public offer with the admission undertaking and an issuer with instruments of the same type already admitted; the six-month admission is policed by n.º 3). -/
def art147_2Permitted (f : Art147_2Facts) : Bool :=
  f.regulatedMarketOrMtfAnonymous ||
  (f.priceBetterThanMarketOrFirmOffers && f.clearProvenAdvantage) ||
  (f.noTradesOrBidsIn15Days && f.clearProvenAdvantage) ||
  (f.publicOfferWithAdmissionUndertaking && f.issuerHasSameTypeAdmitted) ||
  (f.redemptionPressure && f.noLiquidMeansAndBorrowingExhausted && !f.clearProvenDisadvantage) ||
  f.clearProvenAdvantage

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 3 (vigor 1900-01-01). If admission to trading is not obtained within six months of the application the instruments are sold within the 15 days after the end of that period. -/
def art147_3SaleDeadline (applicationDate : Date) : Date := (addMonths applicationDate 6).addDays 15

/-- Price rules of art. 147 n.º 4 b) ii): which side of the trade the organism is on. -/
inductive PropertyTrade | organismSells | organismBuys | betweenTwoOrganisms
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 4 b) ii) (vigor 1900-01-01). The price is at least the highest expert value when the organism sells, at most the lowest when it buys, and the average of the values for a trade between two organisms. -/
def art147_4bPriceOk (t : PropertyTrade) (price : Cents) (values : List Cents) : Bool :=
  match values with
  | [] => false
  | v :: vs =>
    match t with
    | .organismSells => decide (vs.foldl max v ≤ price)
    | .organismBuys => decide (price ≤ vs.foldl min v)
    | .betweenTwoOrganisms => decide (price * (v :: vs).length = (v :: vs).foldl (· + ·) 0)

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 4 b) c) (vigor 1900-01-01). Real-estate purchases, sales and leases with listed counterparties: the price must derive from the valuation reports of art. 144 (a `Bool`) and meet the price rule; for a lease the written opinion of at least two experts, at most six months old, and a rent at least the highest value indicated. -/
def art147_4bAllowed (t : PropertyTrade) (priceFromValuationReports : Bool) (price : Cents) (values : List Cents) : Bool :=
  priceFromValuationReports && art147_4bPriceOk t price values

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 4 c) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Lease or other onerous use of real estate: written
opinions of at least two experts, each at most six months old at the operation date, and a rent
not below the highest value they indicate. -/
def art147_4cAllowed (operationDate : Date) (opinions : List (Date × Cents)) (rent : Cents) : Bool :=
  decide (2 ≤ opinions.length) && opinions.all (fun o => withinMonthsBefore 6 o.1 operationDate) &&
  decide (opinions.foldl (fun m o => max m o.2) 0 ≤ rent)

/-- Operation on 31 August: two opinions of 28 February are recent enough, and one of the 27th is
not. -/
example :
    let permitida := fun d : Date =>
      art147_4cAllowed ⟨2026, 8, 31⟩ [(d, 90000), (⟨2026, 2, 28⟩, 100000)] 100000
    permitida ⟨2026, 2, 28⟩ = true ∧ permitida ⟨2026, 2, 27⟩ = false := by decide

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 4 a) (vigor 1900-01-01). A listed entity may be guarantor or counterparty of a capital-guaranteed organism if the manager shows the CMVM that management is autonomous of any call on the guarantee. -/
def art147_4aAllowed (demonstratedAutonomyToCmvm : Bool) : Bool := demonstratedAutonomyToCmvm

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 5 (vigor 1900-01-01). Operations under n.º 2 b) and n.º 4 b) and c) are communicated to the CMVM within five days after they are made, with a reasoned declaration of the administration body. -/
def art147_5CommunicationDue (operationDate : Date) : Date := operationDate.addDays 5

/-- Kinds of AIF for art. 147 n.º 9. -/
structure AifProfile where
  privateSubscription : Bool
  exclusivelyProfessional : Bool
  closedEnd : Bool
  deriving DecidableEq, Repr

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 9 (vigor 1900-01-01). Alínea a) applies to AIF addressed exclusively to professional investors that are not closed-end. -/
def AifProfile.alineaA (p : AifProfile) : Bool := p.exclusivelyProfessional && !p.closedEnd

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 9 (vigor 1900-01-01). Alínea b) applies to private-subscription AIF or AIF addressed exclusively to professional investors that are closed-end. -/
def AifProfile.alineaB (p : AifProfile) : Bool := p.privateSubscription || (p.exclusivelyProfessional && p.closedEnd)

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 9 b) (vigor 1900-01-01). The resolution was taken by 75 % of the votes cast and by a majority of the votes of the units of participants not in a relationship of n.º 1. -/
def art147_9AssemblyOk (votesFor votesCast : Nat) (votesForUnrelated votesCastUnrelated : Nat) : Bool :=
  decide (75 * votesCast ≤ 100 * votesFor) && decide (votesCastUnrelated < 2 * votesForUnrelated)

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 9 (vigor 1900-01-01). Reading "cumulative": a profile covered by both alíneas needs the agreement of all participants and the assembly approval. Operations by AIF outside both alíneas are not exempt from communication. -/
def art147_9Cumulative (p : AifProfile) (agreementOfAll : Bool) (assemblyOk : Bool) : Option Bool :=
  if p.alineaA || p.alineaB then some ((!p.alineaA || agreementOfAll) && (!p.alineaB || assemblyOk)) else none

/-- Source: DL 56/2018 [anexo2] art. 147 n.º 9 (vigor 1900-01-01). Reading "alternative": a profile covered by both alíneas may use either route. -/
def art147_9Alternative (p : AifProfile) (agreementOfAll : Bool) (assemblyOk : Bool) : Option Bool :=
  if p.alineaA || p.alineaB then some ((p.alineaA && agreementOfAll) || (p.alineaB && assemblyOk)) else none

/-- As modelled, a private-subscription AIF directed exclusively to professionals and not closed-end
falls under both alíneas of n.º 9, and the two readings of how they combine differ (agreement of all
participants alone). -/
theorem art147_9_overlap :
    (⟨true, true, false⟩ : AifProfile).alineaA = true ∧ (⟨true, true, false⟩ : AifProfile).alineaB = true ∧
    art147_9Cumulative ⟨true, true, false⟩ true false = some false ∧ art147_9Alternative ⟨true, true, false⟩ true false = some true := by
  decide

theorem art147_9_readings_agree_outside_overlap (p : AifProfile) (a b : Bool) (h : ¬ (p.alineaA = true ∧ p.alineaB = true)) :
    art147_9Cumulative p a b = art147_9Alternative p a b := by
  obtain ⟨x, y, z⟩ := p
  cases x <;> cases y <;> cases z <;> cases a <;> cases b <;> simp_all [art147_9Cumulative, art147_9Alternative, AifProfile.alineaA, AifProfile.alineaB]

theorem art147_9_assembly_thresholds :
    art147_9AssemblyOk 75 100 6 10 = true ∧ art147_9AssemblyOk 74 100 6 10 = false ∧ art147_9AssemblyOk 75 100 5 10 = false := by decide

/-- Alíneas i) and ii) of n.º 2 b) both require the same "inequívoca e comprovada vantagem" as alínea v), so they add nothing to it. -/
theorem art147_2_i_ii_redundant (f : Art147_2Facts) :
    art147_2Permitted f = (f.regulatedMarketOrMtfAnonymous || (f.publicOfferWithAdmissionUndertaking && f.issuerHasSameTypeAdmitted) ||
      (f.redemptionPressure && f.noLiquidMeansAndBorrowingExhausted && !f.clearProvenDisadvantage) || f.clearProvenAdvantage) := by
  unfold art147_2Permitted
  cases f.clearProvenAdvantage <;> simp

theorem art147_4b_sale_and_purchase_rules_collide (a b p : Cents) (h : art147_4bPriceOk .organismSells p [a, b] = true)
    (h2 : art147_4bPriceOk .organismBuys p [a, b] = true) : a = b := by
  simp [art147_4bPriceOk] at h h2
  have h5 : max (a : Int) b ≤ min (a : Int) b := Int.le_trans h h2
  exact Int.le_antisymm (Int.le_trans (Int.le_max_left a b) (Int.le_trans h5 (Int.min_le_right a b)))
    (Int.le_trans (Int.le_max_right a b) (Int.le_trans h5 (Int.min_le_left a b)))

theorem art147_4b_between_is_average : art147_4bPriceOk .betweenTwoOrganisms 150 [100, 200] = true := by decide

theorem art147_3_deadline_example : art147_3SaleDeadline ⟨2024, 1, 10⟩ = ⟨2024, 7, 25⟩ := by decide +kernel

theorem art147_listed_thresholds_strict :
    (⟨false, false, false, 10000, false, 20000, false, false, false, false, false⟩ : Counterparty).listed = false ∧
    (⟨false, false, false, 10001, false, 0, false, false, false, false, false⟩ : Counterparty).listed = true := by decide

end Law.Acts.DL_56_2018.P003
