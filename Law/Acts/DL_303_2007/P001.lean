import Law.Common

/-!
# DL 303/2007, annex (Código de Processo Civil), batch 001: appeals (Capítulo VI)

## Articles formalized
685 (prazos), 685-A (ónus de alegar e concluir), 685-D (taxa de justiça em falta), 688 (reclamação), 691 (decisões
apeláveis), 691-B, 692-A, 693-A, 703, 704, 707, 709, 715 (apelação), 721, 724, 725, 732-B (revista), 764
(uniformização), 772, 774, 776 (revisão). Every article of the batch is formalized; none is triaged.

## Modelling choices and readings
* Periods are plain `Nat` numbers of days. `Date.addDays` gives "last day" arithmetic; the CPC rules on how days are
  counted (suspension in holidays, working days for procedural acts, multa for late acts) are not applied. Where the
  text says "dias" for a procedural step of the court or secretaria the number is exposed as a definition, not
  checked against a calendar.
* Art. 685 n.º 1: "salvo nos processos urgentes e nos demais casos expressamente previstos na lei" is an input
  `specialPeriod : Option Days` (e.g. the 15 days of art. 691 n.º 5, art. 724 n.º 1); `none` means the 30 days.
  Art. 685 n.º 7 adds 10 days to both the appeal and the response period.
* Art. 685 n.º 2: "antes de decorrido esse prazo" is read as: the revelia ended on or before the last day of the
  period counted from publication.
* Art. 685 n.º 3: if the party was neither present nor notified to attend, the oral decision falls back to the
  general rule (notification) of n.º 1.
* Art. 685 n.º 9: only the fact that the period is single (one deadline for all parties) is encoded; the text does not
  say from which notification it is counted.
* Art. 685-A n.º 5: "o disposto nos números anteriores" is read as including n.º 1 (the duty to conclude), so the
  Ministério Público appealing by legal imposition is exempt from n.ºs 1 to 4.
* Art. 685-D: "multa de igual montante, mas não inferior a 1 UC nem superior a 10 UC" is read as: the multa equals the
  omitted amount, clamped to [1 UC, 10 UC]. The UC (unidade de conta) is a parameter, in cents.
* Art. 691: the list of letters is an inductive type; letter k) does not exist in the text. Decisions that do not
  fall in any letter are `otherInterlocutory`. The 15-day reduction of n.º 5 does not cover n.º 1 nor letter h).
* Art. 709 n.º 5: the president's tie-break is modelled as: if no position has more than half of the votes, the
  president's position prevails.
* Art. 725: the "alçada da Relação" is a parameter. Condition d) is read as relevant only to an appeal of the n.º 1
  decision (final decision), as the text says.
* Art. 772: the text is ambiguous on whether the one-year extension of n.º 3 ("o prazo previsto no n.º 2") also lifts
  the five-year bar of n.º 2 or only the 60-day period. Both readings are modelled (`Reading`) and
  `readings_differ` gives a case where they disagree. This is a reading question, not a defect claimed. "Mais de
  cinco anos" is read as: the filing is barred strictly after the fifth anniversary (29 February moves to 28
  February in a non-leap year).
* Art. 774 n.º 1: the "sem prejuízo" of art. 685-C n.º 1 is not modelled (that article is outside the batch).
* Facts left to judgment ("não há motivo para revisão", "negligência", "dificuldade na fixação da caução",
  "interesse para o recorrente independentemente") are `Bool` inputs.

## Findings
None.

## Left out
Art. 685 n.º 6 (a list of what the respondent may contest: permission without a condition); art. 685-D n.º 1 deadline
of the secretaria's own notification; art. 688 n.º 5; art. 692-A n.º 2; art. 693-A n.º 1 beyond who values; art. 703
n.º 3 and 4 are modelled only as the choice of action; art. 732-B n.ºs 2, 3, 5 (references and publication in the
Diário da República); art. 772 n.ºs 1, 5; art. 774 n.º 4 and art. 709 n.ºs 2, 4 (revoked); art. 724 n.º 2 and 725
n.º 6 (revoked); art. 725 n.º 3 (processing regime, kept as `governingRegime`).
-/

namespace Law.Acts.DL_303_2007.P001

open Law

abbrev Days := Nat

/-! ## Art. 685: prazos -/

/-- How the decision reached the party, which fixes when the appeal period starts. -/
inductive DecisionKind where
  /-- n.º 1: ordinary case, the decision is notified. -/
  | notified (notifiedOn : Date)
  /-- n.º 2: revel party that is not to be notified under art. 255: published on `published`; if the revelia ended
  on `revelyEndedOn`, the decision must be notified on `notifiedOn`. -/
  | revelNotToBeNotified (published : Date) (revelyEndedOn : Option Date) (notifiedOn : Date)
  /-- n.º 3: oral decision reproduced in the record; `presentOrNotified` is whether the party was present or notified
  to attend; otherwise it is notified on `notifiedOn`. -/
  | oralReproduced (given : Date) (presentOrNotified : Bool) (notifiedOn : Date)
  /-- n.º 4: no notification is due; the party learned of the decision on `knewOn`. -/
  | noNotificationDue (knewOn : Date)

/-- Source: DL 303/2007 [anexo] art. 685 n.º 1 (vigor 1900-01-01). Appeal period: 30 days unless another period is expressly provided (urgent cases etc.). -/
def basePeriod (specialPeriod : Option Days) : Days := specialPeriod.getD 30

/-- Source: DL 303/2007 [anexo] art. 685 n.º 7 (vigor 1900-01-01). Appeal and response periods grow by 10 days when the appeal reappraises recorded evidence. -/
def recordedEvidenceExtra (reappraisesRecordedEvidence : Bool) : Days :=
  if reappraisesRecordedEvidence then 10 else 0

/-- Source: DL 303/2007 [anexo] art. 685 n.º 1 (vigor 1900-01-01). Length of the appeal period (n.º 1 base, plus the 10 days of n.º 7 for recorded evidence). -/
def appealPeriod (specialPeriod : Option Days) (reappraisesRecordedEvidence : Bool) : Days :=
  basePeriod specialPeriod + recordedEvidenceExtra reappraisesRecordedEvidence

/-- Source: DL 303/2007 [anexo] art. 685 n.º 5 (vigor 1900-01-01). The respondent answers in a period identical to the appeal period. -/
def responsePeriod (specialPeriod : Option Days) (reappraisesRecordedEvidence : Bool) : Days :=
  appealPeriod specialPeriod reappraisesRecordedEvidence

/-- Source: DL 303/2007 [anexo] art. 685 n.º 2 (vigor 1900-01-01). Revel party not to be notified: the period runs from publication, unless the revelia ended within the period, when it runs from notification. -/
def revelStart (period : Days) (published : Date) (revelyEndedOn : Option Date) (notifiedOn : Date) : Date :=
  match revelyEndedOn with
  | some e => if e ≤ published.addDays period then notifiedOn else published
  | none => published

/-- Source: DL 303/2007 [anexo] art. 685 n.º 3 (vigor 1900-01-01). Oral decision: the period runs from the day it was given if the party was present or notified to attend. -/
def oralStart (given : Date) (presentOrNotified : Bool) (notifiedOn : Date) : Date :=
  if presentOrNotified then given else notifiedOn

/-- Source: DL 303/2007 [anexo] art. 685 n.º 4 (vigor 1900-01-01). Where no notification is due the period runs from the day the interested party learned of the decision (together with n.ºs 1 to 3: first day of the period for each kind of decision). -/
def periodStart (period : Days) : DecisionKind → Date
  | .notified n => n
  | .revelNotToBeNotified p e n => revelStart period p e n
  | .oralReproduced g pn n => oralStart g pn n
  | .noNotificationDue k => k

/-- Source: DL 303/2007 [anexo] art. 685 n.º 1 (vigor 1900-01-01). Last day of the appeal period for a decision of the given kind. -/
def appealDeadline (specialPeriod : Option Days) (reappraises : Bool) (k : DecisionKind) : Date :=
  let p := appealPeriod specialPeriod reappraises
  (periodStart p k).addDays p

/-- Source: DL 303/2007 [anexo] art. 685 n.º 8 (vigor 1900-01-01). The appellant may answer the extension of the appeal's scope within 15 days of notification of the respondent's request. -/
def amplificationReplyDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 15

/-- Source: DL 303/2007 [anexo] art. 685 n.º 9 (vigor 1900-01-01). With several appellants or respondents, even with different lawyers, the period for the alegações is single: every party has the same deadline. -/
def SingleAlegacaoPeriod {P : Type} (deadline : P → Date) : Prop := ∀ p q, deadline p = deadline q

/-- Source: DL 303/2007 [anexo] art. 685 n.º 2 (vigor 1900-01-01). If the revelia ends within the period, the appeal period is counted from notification, not from publication. -/
theorem revel_ended_in_time_counts_from_notification (period : Days) (p n e : Date)
    (h : e ≤ p.addDays period) : revelStart period p (some e) n = n := by
  simp [revelStart, h]

/-! ## Art. 685-A: conclusions -/

/-- What the appellant's alegação and conclusions contain. -/
structure Conclusions where
  /-- The appeal concerns matters of law (n.º 2 applies). -/
  lawMatter : Bool
  deficient : Bool
  obscure : Bool
  complex : Bool
  /-- n.º 2 a): the legal rules violated are indicated. -/
  indicatesNormsViolated : Bool
  /-- n.º 2 b): the meaning in which the rules should have been interpreted and applied is indicated. -/
  indicatesInterpretation : Bool
  /-- n.º 2 c) condition: the appellant invokes an error in determining the applicable rule. -/
  invokesErrorInDeterminingNorm : Bool
  /-- n.º 2 c): the rule that should have been applied is indicated. -/
  indicatesNormToApply : Bool

/-- Source: DL 303/2007 [anexo] art. 685-A n.º 2 (vigor 1900-01-01). In an appeal on matters of law the conclusions lack a required specification (a, b, or c when an error in the applicable rule is invoked). -/
def Conclusions.missingSpecifications (c : Conclusions) : Bool :=
  c.lawMatter && (!c.indicatesNormsViolated || !c.indicatesInterpretation ||
    (c.invokesErrorInDeterminingNorm && !c.indicatesNormToApply))

/-- Source: DL 303/2007 [anexo] art. 685-A n.º 3 (vigor 1900-01-01). The relator must invite the appellant to complete, clarify or summarise when the conclusions are deficient, obscure, complex or lack the specifications; the Ministério Público appealing by legal imposition is exempt (n.º 5). -/
def mustInvite (mpAppealsByLegalImposition : Bool) (c : Conclusions) : Bool :=
  !mpAppealsByLegalImposition &&
    (c.deficient || c.obscure || c.complex || c.missingSpecifications)

/-- Source: DL 303/2007 [anexo] art. 685-A n.º 3 (vigor 1900-01-01). The appellant has five days from the invitation to comply. -/
def inviteDeadline (invitedOn : Date) : Date := invitedOn.addDays 5

/-- Source: DL 303/2007 [anexo] art. 685-A n.º 4 (vigor 1900-01-01). The respondent may answer the addition or clarification within five days. -/
def answerToAdditionDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 5

/-- Outcome of the conclusions check. -/
inductive ConclusionsOutcome where
  | accepted
  | notKnownInAffectedPart
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 685-A n.º 3 (vigor 1900-01-01). Sanction: if an invitation was required and the appellant did not comply within the five days, the appeal is not known in the affected particle -/
def conclusionsOutcome (mp : Bool) (c : Conclusions) (compliedWithInvitation : Bool) : ConclusionsOutcome :=
  if mustInvite mp c && !compliedWithInvitation then .notKnownInAffectedPart else .accepted

/-- Source: DL 303/2007 [anexo] art. 685-A n.º 5 (vigor 1900-01-01). The Ministério Público appealing by legal imposition is never sanctioned under n.º 3, whatever its conclusions contain. -/
theorem mp_exempt (c : Conclusions) (comp : Bool) :
    conclusionsOutcome true c comp = .accepted := by
  simp [conclusionsOutcome, mustInvite]

/-- Source: DL 303/2007 [anexo] art. 685-A n.º 2 (vigor 1900-01-01). A missing specification by itself triggers the invitation, never an immediate rejection. -/
theorem missing_spec_invites (c : Conclusions) (h : c.missingSpecifications = true) :
    mustInvite false c = true := by
  simp [mustInvite, h]

/-! ## Art. 685-D: missing court fee -/

/-- Proof the party gives about the court fee. -/
structure FeeProof where
  paid : Bool
  legalAidGranted : Bool
  awaitingLegalAidDecision : Bool
  legalAidRequestProved : Bool

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 3 (vigor 1900-01-01). The fee is proved by payment, by legal aid granted, or, for a party awaiting the legal aid decision, alternatively by proving the request was filed. -/
def FeeProof.satisfied (p : FeeProof) : Bool :=
  p.paid || p.legalAidGranted || (p.awaitingLegalAidDecision && p.legalAidRequestProved)

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 1 (vigor 1900-01-01). When neither payment nor legal aid was proved at the due moment the secretaria notifies the party. -/
def secretariaMustNotify (proofAtDueMoment : FeeProof) : Bool := !proofAtDueMoment.satisfied

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 1 (vigor 1900-01-01). The party has 10 days from the notification to pay. -/
def feePaymentDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 10

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 1 (vigor 1900-01-01). Multa for late payment: equal to the omitted amount but not below 1 UC nor above 10 UC (amounts in cents; `uc` is the unidade de conta). -/
def lateFee (omitted uc : Int) : Int := max (min omitted (10 * uc)) uc

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 1 (vigor 1900-01-01). Amount to pay within the 10 days: the omitted fee plus the multa. -/
def totalDue (omitted uc : Cents) : Cents := omitted + lateFee omitted uc

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 2 (vigor 1900-01-01). At the end of the 10 days, without proof of payment or legal aid, the court orders the alegação, request or response to be withdrawn from the file. -/
def filingStruck (proofAtEndOfPeriod : FeeProof) : Bool := !proofAtEndOfPeriod.satisfied

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 1 (vigor 1900-01-01). The multa is always between 1 UC and 10 UC, however small or large the omitted fee. -/
theorem lateFee_bounds (omitted uc : Int) (h : 0 ≤ uc) :
    uc ≤ lateFee omitted uc ∧ lateFee omitted uc ≤ 10 * uc := by
  unfold lateFee; omega

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 1 (vigor 1900-01-01). Inside the band the multa equals the omitted amount (so the party pays double). -/
theorem lateFee_equals_omitted (omitted uc : Int) (h1 : uc ≤ omitted) (h2 : omitted ≤ 10 * uc) :
    lateFee omitted uc = omitted := by
  unfold lateFee; omega

/-- Source: DL 303/2007 [anexo] art. 685-D n.º 2 (vigor 1900-01-01). A party that only proves it requested legal aid is not struck as long as the decision is awaited. -/
theorem awaiting_aid_not_struck : filingStruck ⟨false, false, true, true⟩ = false := by decide

/-! ## Art. 688: complaint against refusal to admit the appeal -/

/-- Source: DL 303/2007 [anexo] art. 688 n.º 1 (vigor 1900-01-01). The appellant may complain to the competent higher court within 10 days of notification of the order refusing the appeal. -/
def complaintDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 10

/-- Source: DL 303/2007 [anexo] art. 688 n.º 2 (vigor 1900-01-01). The respondent may answer in an identical period (10 days), counted here from the notification of the complaint. -/
def complaintAnswerDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 10

/-- Source: DL 303/2007 [anexo] art. 688 n.º 3 (vigor 1900-01-01). The documents with which a complaint must always be instructed. -/
structure ComplaintFile where
  appealRequest : Bool
  alegacoes : Bool
  appealedDecision : Bool
  orderComplainedAgainst : Bool

/-- Source: DL 303/2007 [anexo] art. 688 n.º 3 (vigor 1900-01-01). The complaint is "sempre instruída" with all four documents. -/
def ComplaintFile.wellInstructed (f : ComplaintFile) : Bool :=
  f.appealRequest && f.alegacoes && f.appealedDecision && f.orderComplainedAgainst

/-- Source: DL 303/2007 [anexo] art. 688 n.º 4 (vigor 1900-01-01). The relator decides within 10 days of the complaint, either admitting the appeal or maintaining the order. -/
def relatorDecisionDeadline (receivedOn : Date) : Date := receivedOn.addDays 10

/-- Source: DL 303/2007 [anexo] art. 688 n.º 6 (vigor 1900-01-01). If the appeal is admitted, the court below must send up the main file within 10 days of the requisition. -/
def fileSendUpDeadline (requisitionedOn : Date) : Date := requisitionedOn.addDays 10

/-! ## Art. 691: which decisions are appealable by apelação -/

/-- First-instance decisions, by the letters of art. 691 n.º 2. -/
inductive Decision where
  | endsProcess           -- n.º 1
  | judgeImpediment       -- a)
  | competence            -- b)
  | fine                  -- c)
  | pecuniaryObligation   -- d)
  | cancelRegistry        -- e)
  | suspendInstance       -- f)
  | afterFinalDecision    -- g)
  | saneadorOnMerit       -- h)
  | evidenceAdmission     -- i)
  | incidentDismissal     -- j)
  | injunction            -- l)
  | uselessIfLater        -- m): impugnation with the final appeal would be absolutely useless
  | otherExpressLaw       -- n)
  | otherInterlocutory    -- n.º 3: any other decision
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 691 n.º 1 (vigor 1900-01-01). Final decisions and the letters of n.º 2 are appealable at once; every other decision is not (n.º 3). -/
def appealableNow : Decision → Bool
  | .otherInterlocutory => false
  | _ => true

/-- Where a decision can be challenged. -/
inductive Route where
  | immediateAppeal
  | withFinalAppeal
  | singleAppealAfterTransit
  | noRoute
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 691 n.º 3 (vigor 1900-01-01). A non-appealable decision is challenged in the appeal against the final decision or against the injunction decision of letter l); if there is none, n.º 4 allows a single appeal after the final decision's transit, when the interlocutory decision matters independently of it. -/
def route (d : Decision) (finalOrInjunctionAppealed independentInterest : Bool) : Route :=
  if appealableNow d then .immediateAppeal
  else if finalOrInjunctionAppealed then .withFinalAppeal
  else if independentInterest then .singleAppealAfterTransit
  else .noRoute

/-- Source: DL 303/2007 [anexo] art. 691 n.º 5 (vigor 1900-01-01). The decisions of letters a) to g) and i) to n), the single appeal of n.º 4, and urgent processes have 15 days to appeal and file alegações; the final decision and letter h) do not. -/
def reducedTo15 (d : Decision) (r : Route) (urgent : Bool) : Bool :=
  urgent || r == .singleAppealAfterTransit ||
    (r == .immediateAppeal &&
      match d with
      | .endsProcess | .saneadorOnMerit | .otherInterlocutory => false
      | _ => true)

/-- Source: DL 303/2007 [anexo] art. 691 n.º 5 (vigor 1900-01-01). Appeal period for the decision, combining the reduction with the general rule of article 685 (n.º 1). -/
def apelacaoPeriod (d : Decision) (r : Route) (urgent reappraises : Bool) : Days :=
  appealPeriod (if reducedTo15 d r urgent then some 15 else none) reappraises

/-- Source: DL 303/2007 [anexo] art. 691 n.º 5 (vigor 1900-01-01). The appeal from the final decision, and from a saneador deciding the merits, keeps 30 days (outside urgent processes) while any other immediate interlocutory appeal has 15. -/
theorem final_and_saneador_keep_30 (rec : Bool) :
    apelacaoPeriod .endsProcess .immediateAppeal false rec = 30 + recordedEvidenceExtra rec ∧
    apelacaoPeriod .saneadorOnMerit .immediateAppeal false rec = 30 + recordedEvidenceExtra rec ∧
    apelacaoPeriod .fine .immediateAppeal false rec = 15 + recordedEvidenceExtra rec := by
  simp [apelacaoPeriod, reducedTo15, appealPeriod, basePeriod]

/-- Source: DL 303/2007 [anexo] art. 691 n.º 5 (vigor 1900-01-01). An interlocutory appeal is at most as long as the appeal from the final decision (15 never exceeds 30). -/
theorem interlocutory_not_longer (d : Decision) (urgent rec : Bool) :
    apelacaoPeriod d .immediateAppeal urgent rec ≤ apelacaoPeriod .endsProcess .immediateAppeal false rec := by
  cases d <;> cases urgent <;> cases rec <;> simp [apelacaoPeriod, reducedTo15, appealPeriod, basePeriod, recordedEvidenceExtra]

/-! ## Art. 691-B, 692-A, 693-A -/

/-- Source: DL 303/2007 [anexo] art. 691-B n.º 1 (vigor 1900-01-01). In an appeal with separate ascent, the parties must indicate after the conclusions the pieces of the file they want certified. -/
def mustIndicatePieces (subidaEmSeparado : Bool) : Bool := subidaEmSeparado

/-- Source: DL 303/2007 [anexo] art. 691-B n.º 2 (vigor 1900-01-01). The secretaria makes available, for five days, the pieces not available on the Ministry of Justice web page. -/
def secretariaAccessDays : Days := 5

/-- Source: DL 303/2007 [anexo] art. 691-B n.º 3 (vigor 1900-01-01). Pieces made available electronically count as certificate to instruct the appeal. -/
def validAsCertificate (availableElectronically : Bool) : Bool := availableElectronically

/-- Source: DL 303/2007 [anexo] art. 692-A n.º 1 (vigor 1900-01-01). The suspensive effect granted under the preceding article's n.º 4 lapses if the appeal stood still for more than 30 days through the appellant's negligence. -/
def suspensiveEffectLapses (daysStopped : Days) (appellantNegligent : Bool) : Bool :=
  decide (30 < daysStopped) && appellantNegligent

/-- Source: DL 303/2007 [anexo] art. 693-A n.º 1 (vigor 1900-01-01). If fixing the bond is difficult, its value is computed by a single expert appointed by the judge; otherwise no expert (number of experts). -/
def bondExperts (difficultToFix : Bool) : Nat := if difficultToFix then 1 else 0

/-- Source: DL 303/2007 [anexo] art. 693-A n.º 2 (vigor 1900-01-01). The bond must be given within 10 days of the order of article 685-C. -/
def bondDeadline (orderOn : Date) : Date := orderOn.addDays 10

/-- Source: DL 303/2007 [anexo] art. 693-A n.º 2 (vigor 1900-01-01). If the bond is not given in time, a traslado is extracted (with the sentence and the other pieces the judge finds indispensable) and the appeal proceeds. -/
def traslado (bondGivenInTime : Bool) : Bool := !bondGivenInTime

/-! ## Art. 703, 704: hearing before changing the effect / not knowing the appeal -/

inductive Party where
  | appellant
  | appellee
  deriving DecidableEq, Repr

/-- The other side. -/
def Party.opposite : Party → Party
  | .appellant => .appellee
  | .appellee => .appellant

/-- Source: DL 303/2007 [anexo] art. 703 n.º 1 (vigor 1900-01-01). Before deciding to change the effect of the appeal, the relator hears the parties within five days; if a party raised the question in its alegação, only the opposing party that has not had a chance to answer is heard (n.º 2). -/
def partiesToHear (raisedInAlegacaoBy : Option Party) (oppositeHadChanceToAnswer : Bool) : List Party :=
  match raisedInAlegacaoBy with
  | none => [.appellant, .appellee]
  | some p => if oppositeHadChanceToAnswer then [] else [p.opposite]

/-- Source: DL 303/2007 [anexo] art. 703 n.º 1 (vigor 1900-01-01). The hearing period is five days. -/
def effectHearingDays : Days := 5

/-- Which way the effect of the appeal is changed. -/
inductive EffectChange where
  | devolutiveToSuspensive
  | suspensiveToDevolutive
  deriving DecidableEq, Repr

/-- Action ordered after the effect is changed. -/
inductive EffectAction where
  | officeSuspendingExecution
  | traslado (extraPieces : Bool)
  | nothing
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 703 n.º 3 (vigor 1900-01-01). If a devolutive appeal becomes suspensive, an office (identifying only the sentence) is sent to suspend execution if the appellant requests; if a suspensive appeal becomes devolutive, a traslado (the acórdão and the sentence, plus other pieces if the appellee asks) is issued if the appellee requests (n.º 4). -/
def effectAction (c : EffectChange) (appellantRequests appelleeRequests extraPiecesRequested : Bool) : EffectAction :=
  match c with
  | .devolutiveToSuspensive => if appellantRequests then .officeSuspendingExecution else .nothing
  | .suspensiveToDevolutive => if appelleeRequests then .traslado extraPiecesRequested else .nothing

/-- Source: DL 303/2007 [anexo] art. 704 n.º 1 (vigor 1900-01-01). Before deciding not to know the appeal's object, the relator hears each party for 10 days; if the appellee raised it in its alegação, article 703 n.º 2 applies (the appellant, if it has not answered). -/
def partiesToHearNotKnowing (raisedByAppelleeInAlegacao appellantHadChanceToAnswer : Bool) : List Party :=
  if raisedByAppelleeInAlegacao then partiesToHear (some .appellee) appellantHadChanceToAnswer
  else [.appellant, .appellee]

/-- Source: DL 303/2007 [anexo] art. 704 n.º 1 (vigor 1900-01-01). The hearing period before not knowing the appeal is 10 days (twice the five of article 703). -/
def notKnowingHearingDays : Days := 10

/-- Source: DL 303/2007 [anexo] art. 703 n.º 2 (vigor 1900-01-01). A question raised by the appellee in its alegação and not answered leads to hearing the appellant only. -/
theorem appellee_raised_hears_appellant :
    partiesToHear (some .appellee) false = [.appellant] := rfl

/-! ## Art. 707, 709: preparing and judging -/

/-- Source: DL 303/2007 [anexo] art. 707 n.º 1 (vigor 1900-01-01). The relator drafts the acórdão within 30 days after the preliminary questions are decided. -/
def draftDeadline (preliminaryQuestionsDecidedOn : Date) : Date := preliminaryQuestionsDecidedOn.addDays 30

/-- How the adjuntos see the case. -/
inductive Vista where
  | simultaneousElectronic
  | simultaneousCopies
  | sequentialOriginal
  | dispensed
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 707 n.º 2 (vigor 1900-01-01). Simultaneous electronic vista if technically possible, otherwise copies (n.º 2); if the volume makes copying too slow, the file goes to each adjunto in turn (n.º 3); the relator may dispense the vistos with the adjuntos' agreement when the nature of the questions or the need for speed advise it (n.º 4). -/
def vista (technicallyPossible copyingTooSlow : Bool) (nature_or_speedAdvises adjuntosAgree : Bool) : Vista :=
  if nature_or_speedAdvises && adjuntosAgree then .dispensed
  else if technicallyPossible then .simultaneousElectronic
  else if copyingTooSlow then .sequentialOriginal
  else .simultaneousCopies

/-- Source: DL 303/2007 [anexo] art. 707 n.º 3 (vigor 1900-01-01). Days the vista takes: five days simultaneously, five each in sequence (n.º 3); the period for copies is not stated. -/
def vistaDays : Vista → Option Days
  | .simultaneousElectronic => some 5
  | .simultaneousCopies => none
  | .sequentialOriginal => some 10
  | .dispensed => some 0

/-- Source: DL 303/2007 [anexo] art. 707 n.º 3 (vigor 1900-01-01). The sequential vista takes twice as long as the simultaneous one. -/
theorem sequential_twice_simultaneous :
    vistaDays .sequentialOriginal = (vistaDays .simultaneousElectronic).map (· * 2) := rfl

/-- Source: DL 303/2007 [anexo] art. 709 n.º 1 (vigor 1900-01-01). The case is put on the table as soon as the relator's 30-day drafting period has elapsed. -/
def canBeTabled (today preliminaryQuestionsDecidedOn : Date) : Bool :=
  decide (draftDeadline preliminaryQuestionsDecidedOn < today)

/-- Source: DL 303/2007 [anexo] art. 709 n.º 3 (vigor 1900-01-01). On the judgment day the relator presents the draft and then the adjuntos vote in the order of their intervention in the case (order of the list). -/
def votingOrder (relator : α) (adjuntosInOrder : List α) : List α := relator :: adjuntosInOrder

/-- Source: DL 303/2007 [anexo] art. 709 n.º 5 (vigor 1900-01-01). The position with more than half of the votes, if any. -/
def majorityPosition {α : Type} [DecidableEq α] (votes : List α) : Option α :=
  votes.find? (fun v => decide (votes.length < 2 * votes.count v))

/-- Source: DL 303/2007 [anexo] art. 709 n.º 5 (vigor 1900-01-01). The decision is by majority; the president, who directs the discussion, breaks the tie when no majority can be formed. -/
def collegialDecision {α : Type} [DecidableEq α] (votes : List α) (presidentPosition : α) : α :=
  (majorityPosition votes).getD presidentPosition

/-- Source: DL 303/2007 [anexo] art. 709 n.º 5 (vigor 1900-01-01). With the relator and two adjuntos and only two possible positions a majority always exists, so the president's tie-break is never needed. -/
theorem three_judges_two_positions_have_majority (a b c : Bool) :
    (majorityPosition [a, b, c]).isSome = true := by
  revert a b c; decide

/-- Source: DL 303/2007 [anexo] art. 709 n.º 5 (vigor 1900-01-01). With three judges and three different positions no majority exists and the president's position prevails. -/
theorem three_positions_president_prevails :
    collegialDecision [1, 2, 3] 2 = 2 := by decide

/-! ## Art. 715: substitution rule -/

/-- Source: DL 303/2007 [anexo] art. 715 n.º 1 (vigor 1900-01-01). Even when the court declares the decision ending the process null, it must still know the object of the appeal. -/
def mustKnowObject (decisionEndsProcess declaredNull : Bool) : Bool := decisionEndsProcess && declaredNull

/-- Source: DL 303/2007 [anexo] art. 715 n.º 2 (vigor 1900-01-01). The Relação decides, in the same acórdão that revokes, the questions the lower court left undecided, if the appeal succeeds, nothing prevents it, and it has the necessary elements. -/
def mustDecideSkippedQuestions (lowerCourtSkippedQuestions appealSucceeds nothingPrevents hasElements : Bool) : Bool :=
  lowerCourtSkippedQuestions && appealSucceeds && nothingPrevents && hasElements

/-- Source: DL 303/2007 [anexo] art. 715 n.º 3 (vigor 1900-01-01). Before the decision the relator hears each party for 10 days. -/
def substitutionHearingDays : Days := 10

/-! ## Art. 721, 724: revista -/

/-- A judgment of the Relação and its circumstances. -/
structure RelacaoJudgment where
  /-- Given under art. 691 n.º 1 (final decision). -/
  underN1 : Bool
  /-- Given under art. 691 n.º 2 h) (saneador on the merits). -/
  underN2h : Bool
  /-- Given while the process was pending in the Relação. -/
  pendingInRelacao : Bool
  /-- n.º 2 a): relative incompetence of the Relação. -/
  relativeIncompetence : Bool
  /-- n.º 2 b): impugnation with the revista would be absolutely useless. -/
  uselessWithRevista : Bool
  /-- n.º 2 c): other cases expressly provided by law. -/
  otherExpressLaw : Bool
  /-- n.º 3: confirms the first-instance decision, without dissenting vote, even on other grounds. -/
  confirmsWithoutDissent : Bool
  /-- n.º 3: one of the cases of the following article (exception to double conforme). -/
  doubleConformeException : Bool

/-- Source: DL 303/2007 [anexo] art. 721 n.º 3 (vigor 1900-01-01). Revista lies from the Relação's final decision or saneador on the merits (n.º 1), except a confirmation without dissent of the first-instance decision, unless one of the cases of the next article applies. -/
def revistaAdmissible (j : RelacaoJudgment) : Bool :=
  (j.underN1 || j.underN2h) && !(j.confirmsWithoutDissent && !j.doubleConformeException)

/-- Where a Relação judgment given during the process may be challenged. -/
inductive RevistaRoute where
  | immediate
  | withFinalRevista
  | singleAfterTransit
  | noRoute
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 721 n.º 2 (vigor 1900-01-01). Judgments given while pending in the Relação are impugned only in the final revista, except a) relative incompetence, b) absolute uselessness, c) other express cases (immediate); if there is no admissible final revista, n.º 4 allows a single revista after transit when it matters independently. -/
def pendingRoute (j : RelacaoJudgment) (finalRevistaExistsAndAdmissible independentInterest : Bool) : RevistaRoute :=
  if !j.pendingInRelacao then .noRoute
  else if j.relativeIncompetence || j.uselessWithRevista || j.otherExpressLaw then .immediate
  else if finalRevistaExistsAndAdmissible then .withFinalRevista
  else if independentInterest then .singleAfterTransit
  else .noRoute

/-- Source: DL 303/2007 [anexo] art. 721 n.º 4 (vigor 1900-01-01). The single revista is filed within 15 days of the transit of the decision of n.º 1. -/
def singleRevistaDeadline (transitOn : Date) : Date := transitOn.addDays 15

/-- Source: DL 303/2007 [anexo] art. 721 n.º 5 (vigor 1900-01-01). First-instance interlocutory decisions impugned with the final sentence (article 691 n.º 3) cannot be the object of the revista. -/
def interlocutoryRevistaAllowed (impugnedWithFinalSentence : Bool) : Bool := !impugnedWithFinalSentence

/-- Source: DL 303/2007 [anexo] art. 724 n.º 1 (vigor 1900-01-01). Revista period: 15 days in the cases of article 721 n.º 2 a) to c) and in urgent processes; otherwise the general 30 days of article 685. -/
def revistaPeriod (route : RevistaRoute) (urgent : Bool) : Days :=
  basePeriod (if urgent || route == .immediate then some 15 else none)

/-- Source: DL 303/2007 [anexo] art. 724 n.º 1 (vigor 1900-01-01). Ordinary revista has 30 days, the immediate interlocutory one 15. -/
theorem revista_periods :
    revistaPeriod .withFinalRevista false = 30 ∧ revistaPeriod .immediate false = 15 := by decide

/-- Source: DL 303/2007 [anexo] art. 721 n.º 3 (vigor 1900-01-01). A dissent-free confirmation closes the revista unless an exception applies. -/
theorem double_conforme_blocks (j : RelacaoJudgment) (h1 : j.confirmsWithoutDissent = true)
    (h2 : j.doubleConformeException = false) : revistaAdmissible j = false := by
  simp [revistaAdmissible, h1, h2]

/-! ## Art. 725: per saltum -/

/-- Decisions from which per saltum may be requested. -/
inductive PerSaltumDecision where
  | finalDecision   -- art. 691 n.º 1
  | saneadorOnMerit -- art. 691 n.º 2 h)
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 725 n.º 1 (vigor 1900-01-01). The parties may ask in the conclusions for the appeal to go directly to the STJ, if cumulatively a) the cause's value exceeds the Relação's alçada; b) the loss exceeds half of it; c) only questions of law are raised; d) in the appeal of a final decision, no interlocutory decision is impugned. -/
def perSaltumAdmissible (d : PerSaltumDecision) (requestedInConclusions : Bool)
    (causeValue lossValue alcadaRelacao : Cents) (onlyLawQuestions impugnsInterlocutory : Bool) : Bool :=
  requestedInConclusions &&
  decide (alcadaRelacao < causeValue) &&
  decide (alcadaRelacao < 2 * lossValue) &&
  onlyLawQuestions &&
  (match d with
   | .finalDecision => !impugnsInterlocutory
   | .saneadorOnMerit => true)

/-- Source: DL 303/2007 [anexo] art. 725 n.º 2 (vigor 1900-01-01). When the respondent makes the request the appellant may comment within 10 days. -/
def appellantCommentDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 10

/-- Which rules govern the per saltum appeal. -/
inductive Aspect where
  | processing
  | effects
  deriving DecidableEq, Repr

inductive Regime where
  | revista
  | apelacao
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 725 n.º 3 (vigor 1900-01-01). The per saltum appeal is processed as revista, except for its effects, governed by the rules of the apelação. -/
def governingRegime : Aspect → Regime
  | .processing => .revista
  | .effects => .apelacao

/-- Decision of the relator on a per saltum appeal. -/
inductive RelatorDecision where
  | admits
  | sendsBackToRelacao
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 725 n.º 4 (vigor 1900-01-01). The relator's decision sending the process back to the Relação is final; only the admission (n.º 5) can be complained about to the conferência. -/
def complaintToConferenciaAllowed : RelatorDecision → Bool
  | .admits => true
  | .sendsBackToRelacao => false

/-- Source: DL 303/2007 [anexo] art. 725 n.º 1 (vigor 1900-01-01). A request for per saltum on a final decision fails if any interlocutory decision is impugned, even if the values are met. -/
theorem interlocutory_blocks_per_saltum (alcada cause loss : Cents) :
    perSaltumAdmissible .finalDecision true cause loss alcada true true = false := by
  simp [perSaltumAdmissible]

/-! ## Art. 732-B: joint sections -/

/-- Source: DL 303/2007 [anexo] art. 732-B n.º 1 (vigor 1900-01-01). When the joint sections are ordered to judge, the Ministério Público has 10 days to give an opinion on the question requiring uniformisation. -/
def mpOpinionDeadline (receivedOn : Date) : Date := receivedOn.addDays 10

/-- Source: DL 303/2007 [anexo] art. 732-B n.º 4 (vigor 1900-01-01). The judgment requires the presence of at least three quarters of the judges in office in the civil sections. -/
def quorum (inOffice present : Nat) : Bool := decide (3 * inOffice ≤ 4 * present)

/-- Source: DL 303/2007 [anexo] art. 732-B n.º 4 (vigor 1900-01-01). A quorum is always an absolute majority of the judges in office (when there are any). -/
theorem quorum_is_majority (inOffice present : Nat) (h : 0 < inOffice)
    (hq : quorum inOffice present = true) : inOffice < 2 * present := by
  simp [quorum] at hq; omega

/-! ## Art. 764: appeal for uniformisation of case law -/

/-- Source: DL 303/2007 [anexo] art. 764 n.º 1 (vigor 1900-01-01). The appeal is filed within 30 days of the transit of the appealed acórdão. -/
def uniformisationDeadline (transitOn : Date) : Date := transitOn.addDays 30

/-- Source: DL 303/2007 [anexo] art. 764 n.º 2 (vigor 1900-01-01). The respondent has the same period, from notification of the filing of the appellant's alegação. -/
def uniformisationAnswerDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 30

/-! ## Art. 772: appeal for revision -/

/-- The grounds of art. 771, by letter. -/
inductive Ground where
  | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- The dates relevant to starting the 60-day period. -/
structure RevisionDates where
  /-- a): transit of the judgment on which the revision is founded. -/
  transitOfFoundingJudgment : Date
  /-- f): the founding decision became final. -/
  foundingDecisionFinal : Date
  /-- g): the appellant learned of the judgment. -/
  knowledgeOfJudgment : Date
  /-- other grounds: the appellant obtained the document or learned of the fact. -/
  documentOrFactKnown : Date

/-- Source: DL 303/2007 [anexo] art. 772 n.º 2 (vigor 1900-01-01). The 60 days count from: a) transit of the founding judgment; f) the founding decision becoming final; g) knowledge of the judgment; otherwise from obtaining the document or learning of the fact. -/
def revisionStart : Ground → RevisionDates → Date
  | .a, d => d.transitOfFoundingJudgment
  | .f, d => d.foundingDecisionFinal
  | .g, d => d.knowledgeOfJudgment
  | _, d => d.documentOrFactKnown

/-- Source: DL 303/2007 [anexo] art. 772 n.º 2 (vigor 1900-01-01). Length of the revision period. -/
def revisionPeriodDays : Days := 60

/-- `n` years later; 29 February becomes 28 February when the target year is not leap. -/
def addYears (t : Date) (n : Nat) : Date :=
  if t.m == 2 && t.d == 29 && !Date.isLeap (t.y + n) then ⟨t.y + n, 2, 28⟩ else ⟨t.y + n, t.m, t.d⟩

/-- The later of two dates. -/
def laterOf (a b : Date) : Date := if a ≤ b then b else a

/-- Two readings of art. 772 n.º 3: whether the extension also lifts the five-year bar. -/
inductive Reading where
  | extensionOnlyOnSixtyDays
  | extensionAlsoLiftsFiveYearBar
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 772 n.º 4 (vigor 1900-01-01). With abnormal delay in the founding case and risk of caducidade, the appeal may be filed before the founding decision, asking at once for suspension of the instance until that decision is final. -/
def earlyFilingPermitted (abnormalDelay riskOfCaducidade : Bool) : Bool := abnormalDelay && riskOfCaducidade

/-- Source: DL 303/2007 [anexo] art. 772 n.º 2 (vigor 1900-01-01). The filing is timely if within 60 days from the start (or earlier under n.º 4), not more than five years after the transit, and, where n.º 3 applies (incapacity cured on `capacityOrRepresentativeChangeOn`), the period does not end before one year after that date (under either reading of whether the five-year bar is also extended). -/
def revisionTimely (r : Reading) (gr : Ground) (dates : RevisionDates) (transitOn : Date)
    (capacityOrRepresentativeChangeOn : Option Date) (earlyPermitted : Bool) (filing : Date) : Bool :=
  let start := revisionStart gr dates
  let periodEnd0 := start.addDays revisionPeriodDays
  let periodEnd := match capacityOrRepresentativeChangeOn with
    | some c => laterOf periodEnd0 (addYears c 1)
    | none => periodEnd0
  let barEnd0 := addYears transitOn 5
  let barEnd := match r, capacityOrRepresentativeChangeOn with
    | .extensionAlsoLiftsFiveYearBar, some c => laterOf barEnd0 (addYears c 1)
    | _, _ => barEnd0
  (earlyPermitted || decide (start ≤ filing)) && decide (filing ≤ periodEnd) && decide (filing ≤ barEnd)

/-- Source: DL 303/2007 [anexo] art. 772 n.º 3 (vigor 1900-01-01). The two readings differ: judgment transit 2000-01-01, capacity regained 2007-01-01, fact learned 2006-12-31, filed 2007-06-01; allowed if the extension also lifts the five-year bar, refused otherwise. -/
theorem readings_differ :
    revisionTimely .extensionOnlyOnSixtyDays .b ⟨⟨2000,1,1⟩, ⟨2000,1,1⟩, ⟨2000,1,1⟩, ⟨2006,12,31⟩⟩
      ⟨2000,1,1⟩ (some ⟨2007,1,1⟩) false ⟨2007,6,1⟩ = false ∧
    revisionTimely .extensionAlsoLiftsFiveYearBar .b ⟨⟨2000,1,1⟩, ⟨2000,1,1⟩, ⟨2000,1,1⟩, ⟨2006,12,31⟩⟩
      ⟨2000,1,1⟩ (some ⟨2007,1,1⟩) false ⟨2007,6,1⟩ = true := by
  decide

/-! ## Art. 774, 776 -/

/-- Source: DL 303/2007 [anexo] art. 774 n.º 1 (vigor 1900-01-01). The court dismisses the request if it was not instructed as the preceding article requires or if it recognises at once that there is no ground for revision. -/
def revisionDismissed (instructedAsRequired noGroundForRevisionAtOnce : Bool) : Bool :=
  !instructedAsRequired || noGroundForRevisionAtOnce

/-- Source: DL 303/2007 [anexo] art. 774 n.º 2 (vigor 1900-01-01). Once admitted, the respondent is notified personally to answer within 20 days. -/
def revisionAnswerDeadline (notifiedPersonallyOn : Date) : Date := notifiedPersonallyOn.addDays 20

/-- Source: DL 303/2007 [anexo] art. 774 n.º 3 (vigor 1900-01-01). Receiving the appeal does not suspend execution of the appealed decision. -/
def revisionSuspendsExecution : Bool := false

/-- What follows when the revision succeeds. -/
inductive RevisionConsequence where
  | citeDefendantAgain
  | newDecisionAfterWrittenArguments (daysEachParty : Days)
  | reinstructAndRejudge
  | annulDecision
  deriving DecidableEq, Repr

/-- Source: DL 303/2007 [anexo] art. 776 n.º 1 (vigor 1900-01-01). Grounds a) to f) revoke the decision; then: e) annul the acts after citation and cite the defendant; a), c), f) new decision after the indispensable steps, 20 days each party for written arguments; b), d) re-instruct and rejudge reusing what survives. Ground g) (n.º 2) annuls the decision. -/
def consequence : Ground → RevisionConsequence
  | .e => .citeDefendantAgain
  | .a | .c | .f => .newDecisionAfterWrittenArguments 20
  | .b | .d => .reinstructAndRejudge
  | .g => .annulDecision

/-- Source: DL 303/2007 [anexo] art. 776 n.º 1 (vigor 1900-01-01). The decision is revoked for grounds a) to f), and annulled (a different act) for g). -/
def decisionRevoked : Ground → Bool
  | .g => false
  | _ => true

/-- Source: DL 303/2007 [anexo] art. 776 n.º 2 (vigor 1900-01-01). Ground g) is the only one that does not lead to a new judgment or a new instruction: the decision is only annulled. -/
theorem only_g_annuls (gr : Ground) : consequence gr = .annulDecision ↔ gr = .g := by
  cases gr <;> simp [consequence]

end Law.Acts.DL_303_2007.P001
