import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Estatuto do Medicamento (DL 176/2006): AIM, mutual recognition, manufacturing, distribution, classification, labelling

## Articles formalized
20 (well-established use), 26-A (post-authorisation injunction), 29 (holder's obligations: the decidable ones),
31 (n.os 3, 4), 37 (transfer of the AIM), 42/43 (mutual recognition: reference / involved state), 45 (arbitration),
49/50/52 (decentralised procedure: reference / involved state, arbitration), 61 (director técnico), 63 (samples),
68 (batch documents), 72-A (registration of active-substance operators), 76 (certification), 85 (parallel importer),
94 (wholesale authorisation), 95-A (registration of AIM holders as wholesalers), 101 (suspension / revocation),
103 n.º 4 (comparticipação kept), 108 (suspension for labelling), 113 (classification), 130 (radiopharmaceutical labels).

## Modelling choices and readings
* Periods in days: «Salvo disposição em contrário, todos os prazos previstos no presente
  decreto-lei são fixados em dias consecutivos, obedecendo o seu cômputo ao disposto no artigo
  279.º do Código Civil» (art. 196 n.º 1). The periods for an act end on `actEnd`: an
  end on a Sunday or a holiday moves to the first working day (CC art. 279 e)), and a Saturday
  counts as one. The calendar is the national one, without the four holidays suspended from 2013 to
  2015 (`Law.Prazos.calendario`). The notices in advance (arts. 72-A n.º 3 and 103 n.º 4) are
  counted from the notice and do not move. Where the statute says "dias úteis", a caller-supplied
  calendar `isBD : Date → Bool` is used.
* Art. 196 n.º 2: in the authorisation procedures, the periods of INFARMED are suspended while the
  applicant is asked for further elements, «até à data da recepção». Only `tacitlyAuthorised` takes
  the suspensions, because there they decide the result; the other dates of arts. 37, 42, 43, 49
  and 50 are those of a procedure without suspension. A request counts only if made by the last day
  then running, so a later one does not undo a tacit authorisation; days shared by two requests
  count once; and the period does not end before the day the elements are received.
* Art. 31 n.º 4: silence counts only after the last day of the period. Under CPA art. 130 n.º 2 a
  notification sent on the first working day after it («se a notificação do ato não for expedida
  até ao primeiro dia útil seguinte ao termo do prazo da decisão») would still be in time.
* Facts left to judgment ("uso clínico bem estabelecido" being demonstrated, "eficácia reconhecida", "nível de segurança
  aceitável", "dúvidas quanto aos riscos", "interesse comunitário", "razões de saúde pública") are `Bool` inputs.
* Periods in years are counted in months with `Law.Prazos.addMonths` (CC art. 279 c)), which takes
  29 February to the last day of February.
* Art. 61 n.º 1 e) "durante um prazo que não pode ser inferior a cinco anos" does not say from when the five years run; it is
  read as running from the date of the record (here: the certification of the lot), which is the same reading art. 68 n.º 2
  makes explicit (`retention_61e_eq_68_2`).
* Art. 63 n.º 4 lets the retention period of raw-material samples be reduced "designadamente" if their stability period is
  shorter; the only reduction modelled is to the end of that stability period. «Pode ser reduzido»
  does not say who decides: it is read as the holder's option, so `rawMaterialSampleKeptUntil` is
  the earliest day allowed, and keeping the samples the full two years is also lawful.
* Art. 72-A n.º 5: "até 31 de janeiro de cada ano" is read as the 31 January after the year in which the change happened.
* Art. 108 n.º 2: suspension lasts "até que" the labelling is in conformity; modelled through the date compliance was restored.
* Art. 85 n.º 5: «até ao final do segundo ano após a cessação da autorização» is counted from date
  to date (two years from the cessation, CC art. 279 c)). The other reading is 31 December of the
  second calendar year after that of the cessation.
* Art. 113 n.º 6: «durante o período de um ano após a primeira alteração» ends at 24:00 of the
  corresponding day of the next year (CC art. 279 c)): the bar lasts while
  `asOf ≤ first change + 12 months`.
* Arts. 45 n.º 1 b) / 52 n.º 1 b): "o INFARMED se proponha" is an input; the requesters of n.º 3 are an enumeration.
* Art. 130 n.º 2: the "quando for caso disso" activity data is required only if the case calls for it (`activityDataApplies`).

## Findings
None.

## Left out
Art. 29 n.º 1 a)-d), f)-m), o), n.os 2, 3, 5, 6, 8, 9, 11 (general duties without a decidable
condition); art. 31 n.os 1, 2, 5; art. 42 n.º 3, art. 49 n.º 3, art. 43 n.º 1 "salvo nos casos
previstos no artigo seguinte" (the exceptions are in other articles);
art. 45 n.os 4-8 and art. 52 n.os 4-7 (procedure of the CHMP/PRAC, defined by EU law); art. 63 n.os 5-7; art. 68 n.os 1, 4, 5;
art. 76 n.os 2, 3, 5; art. 85 n.os 1-4, 6; art. 94 n.os 1, 3; art. 95-A n.º 4; art. 103 n.os 1, 3; art. 113 n.os 3, 4.
-/

namespace Law.Acts.DL_176_2006.P001

open Law
open Law.Prazos (addMonths fimDoPrazo passaFim)

/-! ## Helpers -/

/-- Last day of a period of `n` days for an act, counted from `trigger`: an end on a Sunday or a
holiday moves to the first working day.

Source: DL 176/2006 [decreto] art. 196 n.º 1 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def actEnd (trigger : Date) (n : Nat) : Date := fimDoPrazo trigger n

/-- Later of two dates. -/
def dmax (a b : Date) : Date := if a ≤ b then b else a

theorem le_dmax_left (a b : Date) : a ≤ dmax a b := by
  unfold dmax
  split
  · assumption
  · exact Nat.le_refl a.key

theorem le_dmax_right (a b : Date) : b ≤ dmax a b := by
  unfold dmax
  split
  · exact Nat.le_refl b.key
  · rename_i h
    have h' : ¬ a.key ≤ b.key := h
    show b.key ≤ a.key
    omega

theorem le_addMonths_years (t : Date) (k : Nat) (hm : t.m ≤ 12) (hd : t.d ≤ 99) :
    t ≤ addMonths t (12 * (k + 1)) := by
  show t.key ≤ (addMonths t (12 * (k + 1))).key
  have hy : t.y + 1 ≤ t.y + (t.m - 1 + 12 * (k + 1)) / 12 := by omega
  simp only [addMonths, Date.key]
  omega

/-- First business day strictly after `d`, for a calendar `isBD` (search bounded at 366 days). -/
def nextBDAux (isBD : Date → Bool) (d : Date) : Nat → Date
  | 0 => d
  | f + 1 => if isBD d then d else nextBDAux isBD (d.addDays 1) f

def nextBD (isBD : Date → Bool) (d : Date) : Date := nextBDAux isBD (d.addDays 1) 366

/-- `k` business days after `d`. -/
def addBD (isBD : Date → Bool) : Nat → Date → Date
  | 0, d => d
  | k + 1, d => addBD isBD k (nextBD isBD d)

/-- Monday to Friday, no holidays (illustration only). -/
def weekdays (d : Date) : Bool := d.weekday < 5

/-- All the other states in `l` approved (with a date) within `days` of `notified`. -/
def approvedWithin (notified : Date) (days : Nat) (l : List (Option Date)) : Prop :=
  ∀ a ∈ l, ∃ d, a = some d ∧ notified ≤ d ∧ d ≤ actEnd notified days

/-! ## Art. 20 — uso clínico bem estabelecido -/

/-- Facts about the active substances of the medicinal product. -/
structure WellEstablishedUse where
  yearsOfUseInCommunity : Nat
  efficacyRecognised : Bool
  safetyAcceptable : Bool

/-- Source: DL 176/2006 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Exemption from the pre-clinical and clinical trials of art. 15 n.º 2 i): at least ten years of well-established clinical use in the Community, recognised efficacy and acceptable safety. -/
def exemptFromTrials (u : WellEstablishedUse) : Prop :=
  10 ≤ u.yearsOfUseInCommunity ∧ u.efficacyRecognised = true ∧ u.safetyAcceptable = true

instance (u : WellEstablishedUse) : Decidable (exemptFromTrials u) := by
  unfold exemptFromTrials; infer_instance

/-- Source: DL 176/2006 [decreto] art. 20 n.º 2 (vigor 1900-01-01). When exempt, the trial results must be replaced by adequate scientific literature and the art. 15 n.º 5 report must justify using it. -/
def exemptionApplicationValid (u : WellEstablishedUse) (adequateBibliography reportJustifies : Bool) : Prop :=
  exemptFromTrials u → adequateBibliography = true ∧ reportJustifies = true

theorem exempt_mono (u : WellEstablishedUse) (n : Nat) (h : exemptFromTrials u) (hn : u.yearsOfUseInCommunity ≤ n) :
    exemptFromTrials { u with yearsOfUseInCommunity := n } := by
  obtain ⟨h1, h2, h3⟩ := h
  exact ⟨by simp only []; omega, h2, h3⟩

/-! ## Art. 26-A — injunção pós-autorização -/

/-- Source: DL 176/2006 [decreto] art. 26-A n.º 1 (vigor 2013-02-15). INFARMED may impose a post-authorisation safety study only if there are doubts about the risks, or the knowledge of the disease or clinical methodology indicates earlier efficacy assessments may need significant revision. -/
def mayImposeInjunction (doubtsOnRisks efficacyAssessmentsMayNeedRevision : Bool) : Prop :=
  doubtsOnRisks = true ∨ efficacyAssessmentsMayNeedRevision = true

/-- Source: DL 176/2006 [decreto] art. 26-A n.º 2 (vigor 2013-02-15). The injunction must be reasoned, notified to the holder, and state objectives and deadlines for carrying out and presenting the studies. -/
def injunctionFormValid (reasoned notified hasObjectives hasDeadlines : Bool) : Prop :=
  reasoned = true ∧ notified = true ∧ hasObjectives = true ∧ hasDeadlines = true

/-- Source: DL 176/2006 [decreto] art. 26-A n.º 3 (vigor 2013-02-15). The holder's request to be
heard is in time if made within 30 days after receiving the notification. -/
def hearingRequestInTime (received request : Date) : Prop :=
  received ≤ request ∧ request ≤ actEnd received 30

instance (a b : Date) : Decidable (hearingRequestInTime a b) := by
  unfold hearingRequestInTime; infer_instance

/-- INFARMED's decision after the written observations. -/
inductive InjunctionDecision | revoke | confirm
  deriving DecidableEq

/-- Source: DL 176/2006 [decreto] art. 26-A n.os 4 and 5 (vigor 2013-02-15). Only a confirmed injunction amends the AIM (study becomes a condition) and updates the risk management system. -/
def aimAmendedByInjunction : InjunctionDecision → Bool
  | .confirm => true
  | .revoke => false

/-- Source: DL 176/2006 [decreto] art. 26-A n.º 6 (vigor 2013-02-15). When the doubts of n.º 1 a) concern more than one medicinal product, INFARMED (with the PRAC) seeks a joint study. -/
def seeksJointStudy (doubtsOnRisks : Bool) (numberOfProducts : Nat) : Prop :=
  doubtsOnRisks = true ∧ 1 < numberOfProducts

example : hearingRequestInTime ⟨2026, 1, 1⟩ ⟨2026, 1, 31⟩ := by decide +kernel
example : ¬ hearingRequestInTime ⟨2026, 1, 1⟩ ⟨2026, 2, 1⟩ := by decide +kernel

/-- Received on 1 May 2026: the 30 days end on Sunday, the 31st, and pass to Monday, 1 June. -/
example :
    hearingRequestInTime ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ ∧
    ¬ hearingRequestInTime ⟨2026, 5, 1⟩ ⟨2026, 6, 2⟩ := by
  decide +kernel

/-- 1 December 2014 was not a holiday: the 30 days from 1 November end on it. -/
example : hearingRequestInTime ⟨2014, 11, 1⟩ ⟨2014, 12, 1⟩ ∧
    ¬ hearingRequestInTime ⟨2014, 11, 1⟩ ⟨2014, 12, 2⟩ := by
  decide +kernel

/-! ## Art. 29 — obrigações do titular -/

/-- Source: DL 176/2006 [decreto] art. 29 n.º 1 n) (vigor 2019-08-17). On request, the
pharmacovigilance master file copy must be delivered within seven days at most. -/
def masterFileOnTime (requested delivered : Date) : Prop :=
  requested ≤ delivered ∧ delivered ≤ actEnd requested 7

/-- Source: DL 176/2006 [decreto] art. 29 n.º 1 e) (vigor 2019-08-17). Immediate notification to INFARMED of a suspension of marketing or withdrawal is due when the efficacy or public health is at stake. -/
def mustNotifyWithdrawalImmediately (suspensionOrWithdrawal efficacyAtStake publicHealthAtStake : Bool) : Prop :=
  suspensionOrWithdrawal = true ∧ (efficacyAtStake = true ∨ publicHealthAtStake = true)

/-- Source: DL 176/2006 [decreto] art. 29 n.º 4 (vigor 2019-08-17). On INFARMED's request the
holder must submit the consolidated dossier by the deadline INFARMED fixes (fixed days after the
request). -/
def consolidatedDossierOnTime (requested delivered : Date) (fixedDays : Nat) : Prop :=
  requested ≤ delivered ∧ delivered ≤ actEnd requested fixedDays

/-- Source: DL 176/2006 [decreto] art. 29 n.º 7 (vigor 2019-08-17). The holder must fill the wholesalers' orders that are backed by orders from national pharmacies or hospital pharmacy services and may not refuse supply. -/
def mustSupplyOrder (wholesalerHasPharmacyOrders : Bool) : Prop :=
  wholesalerHasPharmacyOrders = true

/-- Source: DL 176/2006 [decreto] art. 29 n.º 10 (vigor 2019-08-17). After the n.º 1 e) notification, if there is a potential public-health risk, INFARMED may request the shortage-prevention plan. -/
def mayRequestShortagePlan (notifiedUnderE potentialPublicHealthRisk : Bool) : Prop :=
  notifiedUnderE = true ∧ potentialPublicHealthRisk = true

/-! ## Art. 31 — alterações -/

/-- A request of INFARMED for further elements: the day it was made and the day they were received
(`none` while they are missing).

Source: DL 176/2006 [decreto] art. 196 n.º 2 (vigor 1900-01-01). -/
structure Suspensao where
  pedido : Date
  recepcao : Option Date

/-- Last day of the period of art. 31 n.º 4, or `none` while it is suspended. `dias` and `ate` are
the days already suspended and the day number up to which they were counted. The requests are
listed in the order in which they were made.

Source: DL 176/2006 [decreto] art. 196 n.º 2 (vigor 1900-01-01). -/
def fimComSuspensoes (submitted : Date) (dias ate : Nat) : List Suspensao → Option Date
  | [] => some (dmax (actEnd submitted (90 + dias)) (Date.ofDays ate))
  | x :: resto =>
    if x.pedido ≤ dmax (actEnd submitted (90 + dias)) (Date.ofDays ate) then
      x.recepcao.bind fun r =>
        fimComSuspensoes submitted (dias + (r.toDays - max x.pedido.toDays ate))
          (max ate r.toDays) resto
    else fimComSuspensoes submitted dias ate resto

/-- `fimComSuspensoes` from the day of submission. -/
def fimDaDecisao (submitted : Date) (suspensoes : List Suspensao) : Option Date :=
  fimComSuspensoes submitted 0 submitted.toDays suspensoes

/-- Source: DL 176/2006 [decreto] art. 31 n.º 4 (vigor 2013-09-06). A request to change a label or
leaflet element not related to the SmPC is decided within 90 days; after that without a decision
it is tacitly authorised.

Source: DL 176/2006 [decreto] art. 196 n.º 2 (vigor 1900-01-01). The suspensions lengthen the 90
days. -/
def tacitlyAuthorised (unrelatedToSmPC : Bool) (submitted : Date) (suspensoes : List Suspensao)
    (decided : Option Date) (asOf : Date) : Prop :=
  unrelatedToSmPC = true ∧
  (fimDaDecisao submitted suspensoes).any (fun fim =>
    decide (fim < asOf) && decided.all fun d => decide (fim < d)) = true

instance (u : Bool) (s : Date) (l : List Suspensao) (d : Option Date) (a : Date) :
    Decidable (tacitlyAuthorised u s l d a) := by
  unfold tacitlyAuthorised; infer_instance

/-- Submitted on 2 March 2026: the 90 days end on Sunday, 31 May, and pass to 1 June. With 10 days
of suspension they end on 10 June, a holiday, and pass to the 11th. A request with no answer yet
keeps the period open. -/
example :
    ¬ tacitlyAuthorised true ⟨2026, 3, 2⟩ [] none ⟨2026, 6, 1⟩ ∧
    tacitlyAuthorised true ⟨2026, 3, 2⟩ [] none ⟨2026, 6, 2⟩ ∧
    ¬ tacitlyAuthorised true ⟨2026, 3, 2⟩ [⟨⟨2026, 4, 1⟩, some ⟨2026, 4, 11⟩⟩] none
      ⟨2026, 6, 11⟩ ∧
    ¬ tacitlyAuthorised true ⟨2026, 3, 2⟩ [⟨⟨2026, 4, 1⟩, none⟩] none ⟨2027, 1, 4⟩ := by
  decide +kernel

/-- A request of 8 June, after the last day, does not undo the authorisation; one made on 1 June,
the last day, suspends the period. -/
example :
    tacitlyAuthorised true ⟨2026, 3, 2⟩ [⟨⟨2026, 6, 8⟩, some ⟨2026, 6, 18⟩⟩] none
      ⟨2026, 6, 11⟩ ∧
    ¬ tacitlyAuthorised true ⟨2026, 3, 2⟩ [⟨⟨2026, 6, 1⟩, some ⟨2026, 6, 11⟩⟩] none
      ⟨2026, 6, 11⟩ ∧
    tacitlyAuthorised true ⟨2026, 3, 2⟩ [⟨⟨2026, 6, 1⟩, some ⟨2026, 6, 11⟩⟩] none
      ⟨2026, 6, 12⟩ := by
  decide +kernel

/-- Two requests that overlap, from 1 to 11 April and from 6 to 16 April, suspend 15 days, not
20: the period ends on 15 June. -/
example :
    fimDaDecisao ⟨2026, 3, 2⟩ [⟨⟨2026, 4, 1⟩, some ⟨2026, 4, 11⟩⟩,
      ⟨⟨2026, 4, 6⟩, some ⟨2026, 4, 16⟩⟩] = some ⟨2026, 6, 15⟩ := by
  decide +kernel

/-- Source: DL 176/2006 [decreto] art. 31 n.º 3 (vigor 2013-09-06). A request to become a generic follows the procedure of type II alterations. -/
def conversionToGenericIsTypeII (_requestedGeneric : Bool) : Bool := true

theorem not_tacit_if_decided_in_time (u : Bool) (s d asOf fim : Date) (l : List Suspensao)
    (hf : fimDaDecisao s l = some fim) (h : d ≤ fim) :
    ¬ tacitlyAuthorised u s l (some d) asOf := by
  intro ⟨_, h2⟩
  simp only [hf, Option.any_some, Option.all_some, Bool.and_eq_true, decide_eq_true_eq] at h2
  have h3 : fim.key < d.key := h2.2
  have h4 : d.key ≤ fim.key := h
  omega

/-- A request for elements made after the last day leaves that day where it was, so it does not
undo a tacit authorisation. -/
theorem late_request_keeps_end (s fim : Date) (x : Suspensao) (l : List Suspensao)
    (dias ate : Nat) (hf : fimComSuspensoes s dias ate l = some fim) (h : fim < x.pedido) :
    fimComSuspensoes s dias ate (l ++ [x]) = some fim := by
  induction l generalizing dias ate with
  | nil =>
    simp only [fimComSuspensoes, Option.some.injEq] at hf
    have hx : ¬ x.pedido ≤ dmax (actEnd s (90 + dias)) (Date.ofDays ate) := by
      rw [hf]; exact Nat.not_le.mpr h
    rw [List.nil_append, fimComSuspensoes, if_neg hx, fimComSuspensoes, hf]
  | cons y l ih =>
    rw [fimComSuspensoes] at hf
    rw [List.cons_append, fimComSuspensoes]
    split at hf
    · rename_i hy
      rw [if_pos hy]
      cases hr : y.recepcao with
      | none => rw [hr] at hf; cases hf
      | some r => rw [hr] at hf; exact ih _ _ hf
    · rename_i hy
      rw [if_neg hy]
      exact ih _ _ hf

/-! ## Art. 37 — transferência -/

/-- Documents of the application (art. 37 n.º 2 a)-i)), one flag each. -/
structure TransferDocs where
  a_name : Bool
  b_identification : Bool
  c_commonProposalOnDate : Bool
  d_fileAvailable : Bool
  e_smpcAndPackaging : Bool
  f_feesPaid : Bool
  g_qualifications : Bool
  h_pharmacovigilanceOfficer : Bool
  i_scientificDepartment : Bool

/-- Facts of a transfer application. `signedByBoth` says, for c), d), g), h), i), that they are signed by applicant and transferee. -/
structure TransferApplication where
  docs : TransferDocs
  presentedByHolder : Bool
  signedByBoth : Bool
  numberOfTransfersRequested : Nat
  transfereeEstablishedInMemberState : Bool

/-- Source: DL 176/2006 [decreto] art. 37 n.º 1 (vigor 1900-01-01). INFARMED decides within 60
days of the presentation of a valid application. -/
def transferDecisionDue (validApplication : Date) : Date := actEnd validApplication 60

/-- Source: DL 176/2006 [decreto] art. 37 n.os 2 and 3 (vigor 1900-01-01). The application is presented by the holder with all nine documents, and the documents of c), d), g), h), i) are signed by both parties. -/
def transferApplicationConforming (x : TransferApplication) : Prop :=
  x.presentedByHolder = true ∧
  x.docs.a_name = true ∧ x.docs.b_identification = true ∧ x.docs.c_commonProposalOnDate = true ∧
  x.docs.d_fileAvailable = true ∧ x.docs.e_smpcAndPackaging = true ∧ x.docs.f_feesPaid = true ∧
  x.docs.g_qualifications = true ∧ x.docs.h_pharmacovigilanceOfficer = true ∧ x.docs.i_scientificDepartment = true ∧
  x.signedByBoth = true

/-- Source: DL 176/2006 [decreto] art. 37 n.º 4 (vigor 1900-01-01). One transfer per application, which must be refused if the application does not conform to n.os 1-3 or the transferee is not established in a Member State. -/
def transferMustBeRefused (x : TransferApplication) : Prop :=
  ¬ transferApplicationConforming x ∨ x.numberOfTransfersRequested ≠ 1 ∨
  x.transfereeEstablishedInMemberState = false

/-- The refusal grounds are exhaustive and exclusive: a transfer is not refused exactly when the application conforms, asks for one transfer and the transferee is established in a Member State. -/
theorem transfer_not_refused_iff (x : TransferApplication) :
    ¬ transferMustBeRefused x ↔
      transferApplicationConforming x ∧ x.numberOfTransfersRequested = 1 ∧
        x.transfereeEstablishedInMemberState = true := by
  unfold transferMustBeRefused
  cases h : x.transfereeEstablishedInMemberState <;> simp

/-! ## Arts. 42, 43, 49, 50 — reconhecimento mútuo e procedimento descentralizado -/

/-- Source: DL 176/2006 [decreto] art. 42 n.º 1 (vigor 1900-01-01). INFARMED is reference Member State in mutual recognition when the first authorisation was granted in Portugal. -/
def isReferenceStateMutualRecognition (firstAuthorisedInPortugal : Bool) : Prop :=
  firstAuthorisedInPortugal = true

/-- Source: DL 176/2006 [decreto] art. 42 n.º 2 (vigor 1900-01-01). As reference state, INFARMED presents the assessment report (or its update) within 90 days of receiving a valid request. -/
def mrReportDue (validRequest : Date) : Date := actEnd validRequest 90

/-- Source: DL 176/2006 [decreto] art. 42 n.º 4 (vigor 1900-01-01). The procedure is closed and the decision notified when every other involved state approved the documents and notified INFARMED within 90 days of the n.º 3 notification. -/
def mrProcedureClosed (notified : Date) (approvals : List (Option Date)) : Prop :=
  approvedWithin notified 90 approvals

/-- Source: DL 176/2006 [decreto] art. 43 n.º 1 (vigor 1900-01-01). As involved state, INFARMED approves the report and drafts within 90 days of receipt. -/
def mrInvolvedApprovalDue (received : Date) : Date := actEnd received 90

/-- Source: DL 176/2006 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Once the reference state has communicated an agreement among the states, INFARMED adopts the authorisation decision within 30 days (counted from that communication). -/
def mrInvolvedDecisionDue (agreementCommunicated : Date) : Date :=
  actEnd agreementCommunicated 30

/-- Source: DL 176/2006 [decreto] art. 49 n.º 1 (vigor 1900-01-01). INFARMED is reference state in the decentralised procedure when the applicant so requests. -/
def isReferenceStateDecentralised (applicantRequests : Bool) : Prop :=
  applicantRequests = true

/-- Source: DL 176/2006 [decreto] art. 49 n.º 2 (vigor 1900-01-01). As reference state INFARMED presents the assessment report and the drafts (SmPC, labelling, leaflet) within 120 days of a valid request. -/
def decentralisedReportDue (validRequest : Date) : Date := actEnd validRequest 120

/-- Source: DL 176/2006 [decreto] art. 49 n.º 4 (vigor 1900-01-01). The procedure is closed when the other states approve within 90 days of the n.º 3 notification. -/
def decentralisedProcedureClosed (notified : Date) (approvals : List (Option Date)) : Prop :=
  approvedWithin notified 90 approvals

/-- Source: DL 176/2006 [decreto] art. 50 n.º 1 (vigor 1900-01-01). As involved state, INFARMED approves the report and drafts within 90 days of receipt. -/
def decentralisedInvolvedApprovalDue (received : Date) : Date := actEnd received 90

/-- Source: DL 176/2006 [decreto] art. 50 n.º 2 (vigor 1900-01-01). Once the reference state communicated an agreement, INFARMED decides within 30 days (counted from that communication). -/
def decentralisedInvolvedDecisionDue (agreementCommunicated : Date) : Date :=
  actEnd agreementCommunicated 30

/-- Nominal ends on Sunday, 31 May 2026: 60, 90, 120 and 30 days that pass to Monday, 1 June. -/
example :
    transferDecisionDue ⟨2026, 4, 1⟩ = ⟨2026, 6, 1⟩ ∧ mrReportDue ⟨2026, 3, 2⟩ = ⟨2026, 6, 1⟩ ∧
    decentralisedReportDue ⟨2026, 1, 31⟩ = ⟨2026, 6, 1⟩ ∧
    mrInvolvedDecisionDue ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel

theorem approved_within_nil (n : Date) (d : Nat) : approvedWithin n d [] := by
  intro a ha; cases ha

/-- With no other state involved the procedure is vacuously closed, and a single state that never answers keeps it open. -/
theorem unanswered_keeps_open (n : Date) : ¬ mrProcedureClosed n [none] := by
  intro h
  obtain ⟨d, hd, _⟩ := h none (by simp)
  cases hd

/-! ## Arts. 45 and 52 — arbitragem -/

/-- Who may request the intervention of the CHMP (art. 45 n.º 3 / art. 52 n.º 3). -/
inductive Requester | commission | infarmed | applicantOrHolder
  deriving DecidableEq

/-- Facts for the grounds of arbitration. -/
structure ArbitrationFacts where
  noAgreementInCoordinationGroupWithin60Days : Bool
  communityInterest : Bool
  infarmedProposesChangeSuspensionOrRevocation : Bool
  divergentDecisions : Bool
  beforeDecisionToChangeTerms : Bool

/-- Source: DL 176/2006 [decreto] art. 45 n.os 1 and 2 (vigor 2013-09-06). CHMP intervention may be requested if no agreement within 60 days in the Coordination Group, or in the community interest when INFARMED proposes to change, suspend or revoke, or (n.º 2) on divergent decisions or before a decision to change the terms. -/
def chmpMayBeAsked45 (f : ArbitrationFacts) : Prop :=
  f.noAgreementInCoordinationGroupWithin60Days = true ∨
  (f.communityInterest = true ∧ f.infarmedProposesChangeSuspensionOrRevocation = true) ∨
  f.divergentDecisions = true ∨ f.beforeDecisionToChangeTerms = true

/-- Source: DL 176/2006 [decreto] art. 52 n.os 1 and 2 (vigor 2013-09-06). Same grounds as art. 45 for the decentralised procedure. -/
def chmpMayBeAsked52 (f : ArbitrationFacts) : Prop :=
  f.noAgreementInCoordinationGroupWithin60Days = true ∨
  (f.communityInterest = true ∧ f.infarmedProposesChangeSuspensionOrRevocation = true) ∨
  f.divergentDecisions = true ∨ f.beforeDecisionToChangeTerms = true

/-- Source: DL 176/2006 [decreto] art. 45 n.º 3 (vigor 2013-09-06). The European Commission, INFARMED, the applicant or the holder may request it; all three enumerated requesters are covered. -/
def mayRequestChmp (_r : Requester) : Bool := true

/-- Source: DL 176/2006 [decreto] art. 52 n.º 3 (vigor 2013-09-06). Same list of requesters as art. 45 n.º 3. -/
def mayRequestChmp52 (_r : Requester) : Bool := true

/-- Body to which the question goes. -/
inductive Forum | chmp | prac
  deriving DecidableEq

/-- Source: DL 176/2006 [decreto] art. 45 n.º 6 (vigor 2013-09-06). If a case of art. 174 n.º 1 occurs, the art. 174-175-B procedure is started and the question goes to the PRAC. -/
def forum45 (art174Case : Bool) : Forum := if art174Case then .prac else .chmp

/-- Source: DL 176/2006 [decreto] art. 52 n.os 5 and 6 (vigor 2013-09-06). A case of art. 174 n.º 1, or arbitration resulting from the pharmacovigilance assessment of an authorised product, sends the question to the PRAC. -/
def forum52 (art174Case pharmacovigilanceArbitration : Bool) : Forum :=
  if art174Case || pharmacovigilanceArbitration then .prac else .chmp

/-- Source: DL 176/2006 [decreto] art. 45 n.º 8 (vigor 2013-09-06). To protect public health INFARMED may, cumulatively or not, refer the question to the Agency or provisionally suspend the AIM and the use of the product when urgent action is needed. -/
def provisionalSuspensionAllowed45 (publicHealthRequiresChange urgentActionNeeded : Bool) : Prop :=
  publicHealthRequiresChange = true ∧ urgentActionNeeded = true

/-- Source: DL 176/2006 [decreto] art. 52 n.º 7 (vigor 2013-09-06). Same measures as art. 45 n.º 8 in the decentralised procedure. -/
def provisionalSuspensionAllowed52 (publicHealthRequiresChange urgentActionNeeded : Bool) : Prop :=
  publicHealthRequiresChange = true ∧ urgentActionNeeded = true

/-- Source: DL 176/2006 [decreto] art. 45 n.º 9 (vigor 2013-09-06). The art. 45 n.º 1 b) decision with reasons is notified to the Commission and the other states by the end of the first business day after it. -/
def notificationDeadline45 (isBD : Date → Bool) (decision : Date) : Date := nextBD isBD decision

/-- Source: DL 176/2006 [decreto] art. 52 n.º 8 (vigor 2013-09-06). Same notification deadline for the art. 52 n.º 1 b) decision. -/
def notificationDeadline52 (isBD : Date → Bool) (decision : Date) : Date := nextBD isBD decision

/-- A decision on a Friday must be notified by the following Monday (weekends, no holidays). -/
theorem notify_friday_to_monday :
    notificationDeadline45 weekdays ⟨2026, 12, 11⟩ = ⟨2026, 12, 14⟩ := by decide +kernel

/-- The PRAC route is the same under art. 45 and art. 52 whenever an art. 174 case occurs. -/
theorem forums_agree_on_174 (p : Bool) : forum45 true = forum52 true p := by
  simp [forum45, forum52]

/-! ## Art. 61 — director técnico -/

/-- Facts of a manufactured lot for the director técnico's analysis duty. -/
structure LotImport where
  manufacturedInMemberState : Bool
  alreadyMarketedElsewhereWithSignedReports : Bool
  thirdStateWithAgreementEquivalentGMP : Bool

/-- Source: DL 176/2006 [decreto] art. 61 n.º 1 b) and n.º 2 (vigor 2013-09-06). A lot not manufactured in a Member State needs full qualitative and quantitative analysis, unless it was already marketed in another Member State with signed control reports, or comes from a third state that by agreement with the Community guarantees GMP and equivalent control. -/
def mustAnalyseLot (l : LotImport) : Prop :=
  l.manufacturedInMemberState = false ∧
  ¬ (l.alreadyMarketedElsewhereWithSignedReports = true ∨ l.thirdStateWithAgreementEquivalentGMP = true)

/-- Source: DL 176/2006 [decreto] art. 61 n.º 1 e) (vigor 2013-09-06). Records and reports must be kept at least until one year after the lot's expiry and for not less than five years (read as from the certification of the lot). -/
def retention61e (certification lotExpiry : Date) : Date :=
  dmax (addMonths lotExpiry 12) (addMonths certification 60)

/-- Source: DL 176/2006 [decreto] art. 61 n.º 5 (vigor 2013-09-06). On the director's non-compliance INFARMED may suspend, or ask the professional body to suspend, his functions until the end of the criminal, contra-ordenacional or disciplinary proceedings. -/
def mayRequestSuspensionOfDirector (nonCompliance proceedingsInstitutedOrToBe : Bool) : Prop :=
  nonCompliance = true ∧ proceedingsInstitutedOrToBe = true

/-! ## Art. 63 — conservação de amostras -/

/-- Source: DL 176/2006 [decreto] art. 63 n.º 1 (vigor 2018-05-01). Samples of finished lots are kept at least until one year after the lot's expiry. -/
def finishedLotSampleKeptUntil (expiry : Date) : Date := addMonths expiry 12

/-- Source: DL 176/2006 [decreto] art. 63 n.º 2 (vigor 2018-05-01). Samples of bulk investigational lots and main packaging components are kept at least two years after the later of conclusion or formal cessation of the last trial using the lots. -/
def experimentalSampleKeptUntil (conclusion formalCessation : Date) : Date :=
  addMonths (dmax conclusion formalCessation) 24

/-- Source: DL 176/2006 [decreto] art. 63 n.os 3 and 4 (vigor 2018-05-01). Raw-material samples
(except solvents, gases, water): the shortest retention allowed, two years after release of the
medicinal product, or to the end of the materials' stability period if that is shorter. -/
def rawMaterialSampleKeptUntil (release : Date) (stabilityEnd : Option Date) : Date :=
  match stabilityEnd with
  | none => addMonths release 24
  | some s => if s ≤ addMonths release 24 then s else addMonths release 24

/-! ## Art. 68 — certificação e conservação dos documentos -/

/-- Source: DL 176/2006 [decreto] art. 68 n.º 2 (vigor 2018-05-01). Batch documentation is kept at least one year after expiry or five years after certification, whichever is longer. -/
def batchDocsKeptUntil (expiry certification : Date) : Date :=
  dmax (addMonths expiry 12) (addMonths certification 60)

/-- Source: DL 176/2006 [decreto] art. 68 n.º 3 (vigor 2018-05-01). Documentation of investigational batches is kept at least five years from the conclusion or formal cessation of the last trial using them (read: the later of the two, as in art. 63 n.º 2). -/
def investigationalDocsKeptUntil (conclusion formalCessation : Date) : Date :=
  addMonths (dmax conclusion formalCessation) 60

/-- Art. 61 n.º 1 e) (read from certification) and art. 68 n.º 2 prescribe the same date. -/
theorem retention_61e_eq_68_2 (c e : Date) : retention61e c e = batchDocsKeptUntil e c := rfl

/-- The art. 68 n.º 2 date never falls before either of its two bounds. -/
theorem batch_docs_bounds (e c : Date) :
    addMonths e 12 ≤ batchDocsKeptUntil e c ∧ addMonths c 60 ≤ batchDocsKeptUntil e c :=
  ⟨le_dmax_left _ _, le_dmax_right _ _⟩

/-- The retention date is after certification (five years at least). -/
theorem batch_docs_after_certification (e c : Date) (hm : c.m ≤ 12) (hc : c.d ≤ 99) :
    c ≤ batchDocsKeptUntil e c :=
  Nat.le_trans (le_addMonths_years c 4 hm hc) (le_dmax_right _ _)

/-! ## Art. 72-A — registo do circuito de substâncias ativas -/

/-- Source: DL 176/2006 [decreto] art. 72-A n.º 3 (vigor 2013-09-06). Registration must be requested at least 60 days before the intended start of activity. -/
def registrationLeadTimeOk (request intendedStart : Date) : Prop :=
  request.addDays 60 ≤ intendedStart

instance (a b : Date) : Decidable (registrationLeadTimeOk a b) := by
  unfold registrationLeadTimeOk; infer_instance

/-- Source: DL 176/2006 [decreto] art. 72-A n.º 4 (vigor 2013-09-06). If INFARMED announces an inspection within 60 days of receipt, activity may not start before its express decision to that effect; if it does not announce one in that period the applicant may start. -/
def mayStartActivity72A (receipt : Date) (inspectionAnnounced : Option Date) (expressClearance : Bool) (asOf : Date) : Prop :=
  match inspectionAnnounced with
  | some a => if a ≤ actEnd receipt 60 then expressClearance = true else actEnd receipt 60 < asOf
  | none => actEnd receipt 60 < asOf

/-- Source: DL 176/2006 [decreto] art. 72-A n.º 5 (vigor 2013-09-06). The registered data are updated by 31 January of each year, but immediately when a change may affect the quality or safety of the substances. -/
def registrationUpdateDue (changeDate : Date) (impactOnQualityOrSafety : Bool) : Date :=
  if impactOnQualityOrSafety then changeDate
  else passaFim ⟨changeDate.y + 1, 1, 31⟩

/-- 31 January 2027 is a Sunday: the changes of 2026 are due by Monday, 1 February. -/
example : registrationUpdateDue ⟨2026, 5, 4⟩ false = ⟨2027, 2, 1⟩ := by decide +kernel

/-- Source: DL 176/2006 [decreto] art. 72-A n.º 2 (vigor 2013-09-06). The registration application must contain name/domicile, the substances, facilities and equipment details, and an e-mail address (the list is not exhaustive: "entre outras"). -/
def registrationApplicationHasMandatoryItems (nameAndDomicile substances facilities email : Bool) : Prop :=
  nameAndDomicile = true ∧ substances = true ∧ facilities = true ∧ email = true

/-- An applicant who requests registration only 59 days before the intended start fails n.º 3. -/
example : ¬ registrationLeadTimeOk ⟨2026, 1, 1⟩ ⟨2026, 3, 1⟩ := by decide
example : registrationLeadTimeOk ⟨2026, 1, 1⟩ ⟨2026, 3, 2⟩ := by decide

/-! ## Art. 76 — certificação -/

/-- Source: DL 176/2006 [decreto] art. 76 n.º 1 (vigor 2013-02-15). On request INFARMED issues the manufacturing-authorisation certificate within ten business days. -/
def certificateDue (isBD : Date → Bool) (request : Date) : Date := addBD isBD 10 request

/-- Source: DL 176/2006 [decreto] art. 76 n.º 4 (vigor 2013-02-15). A manufacturer without an AIM must give INFARMED a declaration of the reasons. -/
def manufacturerMustDeclareNoAIM (holdsAIM : Bool) : Prop := holdsAIM = false

theorem certificate_example :
    certificateDue weekdays ⟨2026, 12, 7⟩ = ⟨2026, 12, 21⟩ := by decide +kernel

/-! ## Art. 85 — importador paralelo -/

/-- Source: DL 176/2006 [decreto] art. 85 n.º 5 (vigor 1900-01-01). Lot data are kept until the end of the second year after cessation of the parallel-import authorisation and in any case at least two years after the lot's expiry. -/
def parallelImporterKeepsLotDataUntil (cessation lotExpiry : Date) : Date :=
  dmax (addMonths cessation 24) (addMonths lotExpiry 24)

/-! ## Art. 94 and 95-A — distribuição por grosso -/

/-- Source: DL 176/2006 [decreto] art. 94 n.º 2 (vigor 2019-08-17). Wholesale distribution always needs INFARMED's authorisation, except in the cases of art. 95. -/
def wholesaleNeedsAuthorisation (exemptUnderArt95 : Bool) : Prop := exemptUnderArt95 = false

/-- Source: DL 176/2006 [decreto] art. 94 n.º 4 (vigor 2019-08-17). Changes to the authorisation data and the start, suspension or cessation of activity must be communicated within 30 business days of the event. -/
def wholesaleCommunicationDue (isBD : Date → Bool) (event : Date) : Date := addBD isBD 30 event

/-- Elements of the registration under art. 95-A n.º 2 a)-e). -/
structure RegistrationElements where
  nameAndAddress : Bool
  taxNumber : Bool
  technicalDirector : Bool
  establishmentLocation : Bool
  logisticsOperatorContract : Bool

/-- Source: DL 176/2006 [decreto] art. 95-A n.º 2 (vigor 2019-08-17). The electronic registration must include all five elements listed. -/
def registrationComplete (r : RegistrationElements) : Prop :=
  r.nameAndAddress = true ∧ r.taxNumber = true ∧ r.technicalDirector = true ∧
  r.establishmentLocation = true ∧ r.logisticsOperatorContract = true

/-- Source: DL 176/2006 [decreto] art. 95-A n.º 3 (vigor 2019-08-17). Changes to the dispensation conditions or the registered data must be communicated within 30 business days of the event. -/
def registrationChangeCommunicationDue (isBD : Date → Bool) (event : Date) : Date := addBD isBD 30 event

/-- Arts. 94 n.º 4 and 95-A n.º 3 give the same communication deadline. -/
theorem same_communication_deadline (isBD : Date → Bool) (e : Date) :
    wholesaleCommunicationDue isBD e = registrationChangeCommunicationDue isBD e := rfl

/-! ## Art. 101 — suspensão, revogação e interdição -/

/-- Source: DL 176/2006 [decreto] art. 101 n.º 1 (vigor 2019-08-17). INFARMED may suspend the wholesale authorisation on a violation of the rules or of the authorisation conditions. -/
def maySuspendWholesale (violationOfRules violationOfConditions : Bool) : Prop :=
  violationOfRules = true ∨ violationOfConditions = true

/-- Source: DL 176/2006 [decreto] art. 101 n.os 2 and 4 (vigor 2019-08-17). The interested party gets a period of not less than 30 days to correct the deficiencies, unless public-health reasons justify immediate suspension or revocation. -/
def correctionPeriodValid (days : Nat) (immediateForPublicHealth : Bool) : Prop :=
  immediateForPublicHealth = true ∨ 30 ≤ days

/-- Measures on non-correction. -/
structure WholesaleMeasures where
  revoke : Bool
  interdict : Bool

/-- Source: DL 176/2006 [decreto] art. 101 n.º 3 (vigor 2019-08-17). Failure to correct leads to revocation and/or an interdiction of the activity, the latter only in the cases of art. 95. -/
def measuresValid (art95Case : Bool) (m : WholesaleMeasures) : Prop :=
  (m.revoke = true ∨ m.interdict = true) ∧ (m.interdict = true → art95Case = true)

/-- Outside the cases of art. 95 the only measure open is revocation alone. -/
theorem outside_art95_only_revocation (m : WholesaleMeasures) (h : measuresValid false m) :
    m.revoke = true ∧ m.interdict = false := by
  obtain ⟨h1, h2⟩ := h
  cases hi : m.interdict
  · rw [hi] at h1; simpa using h1
  · rw [hi] at h2; simp at h2

/-! ## Art. 103 n.º 4 — comparticipação mantida -/

/-- Source: DL 176/2006 [decreto] art. 103 n.º 4 (vigor 2013-02-15). A comparticipated medicine not introduced as a generic but which went through the art. 31 n.º 3 procedure keeps its comparticipação automatically if the new price (approved in general terms) is notified at least 30 days beforehand; "salvo disposição em contrário". -/
def keepsComparticipation (comparticipated introducedAsGeneric wentThroughArt31n3 : Bool)
    (notifiedOn newPriceFrom : Date) (otherProvision : Bool) : Prop :=
  comparticipated = true ∧ introducedAsGeneric = false ∧ wentThroughArt31n3 = true ∧
  notifiedOn.addDays 30 ≤ newPriceFrom ∧ otherProvision = false

/-! ## Art. 108 — suspensão da autorização -/

/-- Source: DL 176/2006 [decreto] art. 108 n.º 1 (vigor 1900-01-01). The correction period INFARMED fixes must not exceed 45 days. -/
def correctionDeadlineValid (fixedDays : Nat) : Prop := fixedDays ≤ 45

/-- Source: DL 176/2006 [decreto] art. 108 n.º 2 (vigor 1900-01-01). If the holder does not correct within the deadline the AIM is suspended until labelling and leaflet comply. -/
def aimSuspended (notified : Date) (fixedDays : Nat) (correctedBy : Option Date) (asOf : Date) : Prop :=
  actEnd notified fixedDays < asOf ∧
  (match correctedBy with
   | none => True
   | some c => actEnd notified fixedDays < c ∧ asOf < c)

/-- Source: DL 176/2006 [decreto] art. 108 n.º 3 (vigor 1900-01-01). Suspension implies withdrawal from the market within the period fixed in the decision (or in an INFARMED regulation). -/
def withdrawalDue (suspensionDecision : Date) (fixedDays : Nat) : Date :=
  actEnd suspensionDecision fixedDays

/-- A holder who corrects exactly on the last day is never suspended. -/
theorem corrected_on_deadline_not_suspended (n : Date) (k : Nat) (c asOf : Date)
    (h : c ≤ actEnd n k) : ¬ aimSuspended n k (some c) asOf := by
  intro ⟨_, h2, _⟩
  have h' : c.key ≤ (actEnd n k).key := h
  have h2' : (actEnd n k).key < c.key := h2
  omega

/-! ## Art. 113 — classificação -/

/-- Classification of a medicinal product for dispensing. -/
structure Classification where
  prescriptionOnly : Bool
  renewable : Bool
  special : Bool
  restricted : Bool

/-- Source: DL 176/2006 [decreto] art. 113 n.os 1 and 2 (vigor 1900-01-01). Products are either prescription-only or not; only prescription-only products may further be renewable, special or restricted (the sub-classes are not exclusive of each other). -/
def classificationValid (c : Classification) : Prop :=
  c.prescriptionOnly = false → c.renewable = false ∧ c.special = false ∧ c.restricted = false

/-- Source: DL 176/2006 [decreto] art. 113 n.º 5 (vigor 1900-01-01). Homeopathic and traditional herbal medicines are non-prescription unless any art. 114 requirement is met. -/
def homeopathicOrHerbalClass (art114Requirement : Bool) : Bool := art114Requirement

/-- Source: DL 176/2006 [decreto] art. 113 n.º 6 (vigor 1900-01-01). After a reclassification based on significant pre-clinical or clinical trials, INFARMED may not use their results for another applicant's reclassification request for one year after the first change. -/
def mayRefToResults (basedOnSignificantTrials : Bool) (firstChange asOf : Date) : Prop :=
  basedOnSignificantTrials = false ∨ addMonths firstChange 12 < asOf

instance (b : Bool) (c a : Date) : Decidable (mayRefToResults b c a) := by
  unfold mayRefToResults; infer_instance

/-- First change on 10 March 2025: the year still runs on 10 March 2026. -/
example : ¬ mayRefToResults true ⟨2025, 3, 10⟩ ⟨2026, 3, 10⟩ ∧
    mayRefToResults true ⟨2025, 3, 10⟩ ⟨2026, 3, 11⟩ := by
  decide +kernel

/-! ## Art. 130 — rotulagem de radiofármacos -/

/-- Source: DL 176/2006 [decreto] art. 130 n.º 3 (vigor 1900-01-01). The container label must show the AIM number with radionuclide name or symbol, batch and expiry, the radioactivity symbol, manufacturer's name and address, and radioactivity per dose. -/
def containerLabelComplete (aimNumberAndRadionuclide batchAndExpiry radioactivitySymbol manufacturer activityPerDose : Bool) : Prop :=
  aimNumberAndRadionuclide = true ∧ batchAndExpiry = true ∧ radioactivitySymbol = true ∧
  manufacturer = true ∧ activityPerDose = true

/-- Source: DL 176/2006 [decreto] art. 130 n.º 2 (vigor 1900-01-01). The shielding label has the art. 106 items and an explanation of the container codes and, when applicable, the activity at a stated hour and date and the number of capsules or ml. -/
def shieldLabelComplete (art106Items codesExplained activityDataApplies activityDataGiven : Bool) : Prop :=
  art106Items = true ∧ codesExplained = true ∧ (activityDataApplies = true → activityDataGiven = true)

end Law.Acts.DL_176_2006.P001
