import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei 307/2009 (regime jurídico da reabilitação urbana), batch 001

## Articles formalized
* art. 15 (lapse of an ARU delimitation not accompanied by an operation within three years; carve-out for holders
  of art. 14 tax benefits).
* art. 17 n.ºs 1, 3, 4, 5 (who approves an operation, IHRU opinion in 15 days, simultaneous public discussion,
  publicity).
* art. 20 (maximum duration of 15 years, extension, new operation afterwards).
* art. 20-A (annual monitoring report, five-yearly evaluation, publication).
* art. 49 n.ºs 1, 2 (exemption from prior control; notice 20 days before starting).
* art. 53-C n.ºs 1, 2 (comunicação prévia: forwarding and 5 working days to notify the interested party).
* art. 59 n.º 1 (forced lease after 20 working days without repayment).
* art. 62 n.ºs 1 to 13 (venda forçada).
* art. 64 n.ºs 1 to 3 (restructuring of property: 12-month periods, suspension, prior proposals).
* art. 77-A, 77-B (scope of the simplified regime of Part III; heritage opinion in 10 working days).
* art. 77-C (coima frames), art. 77-D (accessory sanctions, communications).
* art. 78 n.ºs 4 to 7 (conversion of áreas críticas within two years), art. 79 (SRUs of DL 104/2004), art. 84
  (entry into force, which feeds the deadlines of arts. 78 and 79).

## Modelling choices and readings
* The act has no rule on how its periods are counted. Art. 45 n.º 1 sends to the RJUE (DL
  555/1999), whose art. 122 sends to the Código do Procedimento Administrativo (CPA, DL 4/2015
  [anexo]); art. 98 n.º 1 of the Código das Expropriações (Lei 168/1999 [anexo]) sends to it for
  the period of art. 62 n.º 5. So the periods in days for a step of a procedure (arts. 17 n.º 3,
  59 n.º 1 and 62 n.ºs 5 and 6 b)) are in working days (CPA art. 87 c), `fimDiasUteis`), like
  those that say "dias úteis" (arts. 53-C n.º 2 and 77-B n.º 2). The other reading counts
  consecutive days.
* A period in months or years ends on the corresponding day (`Law.Prazos.addMonths`), and an end
  on a Saturday, Sunday or holiday passes to the next working day (CPA art. 87 f),
  `passaFimDiaUtil`). An act on the last day is in time. The dates of arts. 78 n.º 4 (22-12-2011)
  and 79 n.º 6 (22-12-2014) fall on working days. The maximum duration of art. 20 does not pass.
* Art. 15 n.º 1: the three years are read as a period to approve the operation, so their end
  passes. On the other reading they are the validity of the delimitation, and it lapses after the
  nominal day.
* What the end of a period produced is not undone by a late act: a late opinion (art. 77-B n.º 3), a
  late rehabilitation (art. 62 n.º 13), a late use of the land (art. 64 n.º 1) or a late payment
  (art. 59 n.º 1). A fact dated after `today` does not exist yet.
* Art. 49 n.º 2, "até 20 dias antes", is an advance notice: consecutive days, and it does not pass.
  The other reading counts the 20 days back in working days (CPA art. 87 c)).
* Art. 62 n.ºs 1 and 13: the "prazo inicialmente estabelecido" is the one the managing entity fixed
  for the works (art. 55 n.º 1). It is taken here as a number of consecutive days, the end of which
  passes; a period fixed in months or by a date has to be converted by the caller.
* Art. 84: "60 dias após a data da sua publicação" is read as publication date plus 60 calendar days (the publication
  date, 2009-10-23, is the one shown by the DB header: Diário da República n.º 206/2009, Série I).
* Art. 62 has two paragraphs numbered 7 in the DB text. The first, "A entidade gestora pode
  decidir iniciar o procedimento […] quando: a) […]; ou b) Aceite, total ou parcialmente, a
  contraproposta", is not in the republication annexed to Lei 32/2012, whose only n.º 7 is the
  second, "Caso o proprietário tenha apresentado contraproposta […] com um valor superior". It
  looks like a leftover of the earlier wording. Both are encoded, as the DB has them
  (`mayStartAuction` and `art62_n7_second_baseValue`). The base value of art. 63 n.ºs 2 to 5 and
  the period of art. 11 n.º 5 of the Código das Expropriações are not in this batch and are
  parameters.
* Art. 62 n.º 7 a) sends to art. 11 n.º 6 of the Código das Expropriações: "A recusa ou a falta de
  resposta […] ou de interesse na contraproposta". So a rejected counterproposal does not stop the
  sale. If it was above the appraisal, art. 63 n.º 6 lets the sale start only once the value is
  fixed; on the other reading alínea a) opens it at once.
* Art. 62 n.º 12: the six months run from the arrematação (or, for the owner's alienation under n.º 5, from the
  acquisition); the completion deadline is the one stipulated, an input.
* Art. 64 n.º 2: suspension runs from the start of the licensing or comunicação prévia procedure;
  if the operation is refused or not admitted, the suspension ends and the days it lasted are
  added to the 12 months, and only then does the end pass; if it is admitted (or the procedure is
  pending) the text gives no end to the suspension, so the period never expires by itself.
* Art. 77-A: "insuficiência, degradação ou obsolescência" (n.º 1 b)) and the four cumulative requirements of n.º 2 are
  facts of judgment, named `Bool` inputs. "Individualmente classificados ou em vias de classificação" is a single flag.
* Art. 77-C: the alínea c) of n.º 1 is revoked but n.º 4 still states a frame for it; the frame is encoded
  (`legacyFrameC`) but `Offence` has no constructor for c). "Especialmente atenuada" (n.º 7) is defined outside this
  decree-law (general contraordenações regime), so the attenuation is a parameter.
* Art. 79 n.º 2: "maioria do capital social" is read as more than 50 % held by the municipality alone or by the State
  alone (`CapitalHolding`, in percent).

## Findings
* `art79_n8_literal_never_triggers`, `art79_n6_literal_narrower`: two cross-references of art. 79 do
  not match the numbering of the consolidated text. N.º 8 says that zones not decided "nos termos e
  prazo previstos no n.º 5" cease to follow the regime, but the five-year deadline is in n.º 6 (n.º
  5 states specificities and has no deadline and no "decisão"); n.º 6 sends to "as zonas de
  intervenção referidas no n.º 3", but the zones are those of n.º 4 (n.º 3 is the exemption from Lei
  50/2012). In the republication annexed to Lei 32/2012, which has one paragraph fewer, the same
  sentences cite n.º 3 (the zones) and n.º 5 (the deadline), and match. The two theorems only
  compare the literal reading of the citations with the one that follows the paragraphs holding the
  deadline and the zones; the effect they show holds only on the literal reading, not as a
  conclusion about the law.

## Left out
Art. 17 n.ºs 2, 6 (entrusting a body, simultaneity of procedures); art. 40 (triaged); art. 49 n.º 3 (compliance with
other legal rules, no decidable condition); art. 53-C n.º 3 (model approved by portaria); art. 59 n.ºs 3, 4 (references);
art. 62 n.ºs 9 a), b) detail of notifications (encoded as booleans), n.º 10 (reference); art. 64 n.º 1 a) has no period;
art. 77-D n.º 1 gravity/culpa (a boolean); art. 79 n.ºs 1, 4, 9 (organisational or equivalence rules).
-/

namespace Law.Acts.DL_307_2009.P001

open Law
open Law.Prazos (addMonths emFalta fimDiasSeguidos fimDiasUteis nada_em_falta_no_prazo
  passaFimDiaUtil)

/-! ## Date helpers (calendar months and years, clamped to the end of month) -/

/-- Add `n` calendar years. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- Subtract `k` calendar days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## Art. 84: entry into force -/

/-- Publication date of DL 307/2009 (Diário da República n.º 206/2009, Série I, 2009-10-23). -/
def publicationDate : Date := ⟨2009, 10, 23⟩

/-- Source: DL 307/2009 [corpo] art. 84 (vigor 1900-01-01). Entry into force: 60 days after the publication date. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 60

/-! ## Art. 15: lapse of the delimitation of an ARU -/

/-- Source: DL 307/2009 [corpo] art. 15 n.º 1 (vigor 2023-10-07). The three-year period within which the operation
must be approved when the delimitation was not approved simultaneously with it; the end passes. -/
def delimitationLapseDeadline (delimitation : Date) : Date :=
  passaFimDiaUtil (addYears delimitation 3)

/-- Source: DL 307/2009 [corpo] art. 15 n.º 1 (vigor 2023-10-07). The delimitation lapses if it was not approved
together with the operation and no operation was approved within three years of the delimitation (judged at `today`). -/
def delimitationLapsed (simultaneous : Bool) (delimitation : Date) (operationApproved : Option Date)
    (today : Date) : Bool :=
  let deadline := delimitationLapseDeadline delimitation
  let inTime := match operationApproved with
    | some d => decide (d ≤ deadline)
    | none => false
  !simultaneous && !inTime && decide (deadline < today)

/-- Source: DL 307/2009 [corpo] art. 15 n.º 2 (vigor 2023-10-07). The lapse has no effect on owners and holders of
other rights over buildings or units who were granted tax benefits under art. 14. -/
def lapseAffectsHolder (hasArt14Benefit : Bool) : Bool := !hasArt14Benefit

theorem art15_simultaneous_never_lapses (d : Date) (op : Option Date) (t : Date) :
    delimitationLapsed true d op t = false := by
  simp [delimitationLapsed]

/-- Approving the operation on the anniversary day itself still saves the delimitation; the day after it is too late. -/
theorem art15_cliff :
    delimitationLapsed false ⟨2020, 5, 10⟩ (some ⟨2023, 5, 10⟩) ⟨2030, 1, 1⟩ = false ∧
    delimitationLapsed false ⟨2020, 5, 10⟩ (some ⟨2023, 5, 11⟩) ⟨2030, 1, 1⟩ = true := by
  decide +kernel

/-- A delimitation without any operation does not lapse during the three years, and lapses right after. -/
theorem art15_no_operation_cliff :
    delimitationLapsed false ⟨2020, 5, 10⟩ none ⟨2023, 5, 10⟩ = false ∧
    delimitationLapsed false ⟨2020, 5, 10⟩ none ⟨2023, 5, 11⟩ = true := by
  decide +kernel

/-- Three years from 8 March 2023 end on a Sunday: an operation approved on Monday still counts. -/
example : [9, 10].map (fun d =>
    delimitationLapsed false ⟨2023, 3, 8⟩ (some ⟨2026, 3, d⟩) ⟨2026, 4, 1⟩) = [false, true] := by
  decide +kernel

/-- A holder with art. 14 benefits is never affected by the lapse, whatever the dates. -/
theorem art15_benefit_holders_protected : lapseAffectsHolder true = false := rfl

/-! ## Art. 17: approval of an operation through its own instrument -/

/-- Municipal organs involved in art. 17. -/
inductive Organ where
  | assembleiaMunicipal
  | camaraMunicipal
  deriving DecidableEq, Repr

/-- Source: DL 307/2009 [corpo] art. 17 n.º 1 (vigor 1900-01-01). An approval is competent only if the assembleia
municipal approves on the proposal of the câmara municipal. -/
def approvalCompetent (approver proposer : Organ) : Bool :=
  decide (approver = Organ.assembleiaMunicipal) && decide (proposer = Organ.camaraMunicipal)

/-- Source: DL 307/2009 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The draft is sent electronically to the IHRU, whose
non-binding opinion is due within 15 days, read as working days; this is the last one. -/
def ihruOpinionDeadline (sent : Date) : Date := fimDiasUteis sent 15

/-- Source: DL 307/2009 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The IHRU opinion is not binding. -/
def ihruOpinionBinding : Bool := false

/-- Source: DL 307/2009 [corpo] art. 17 n.º 4 (vigor 1900-01-01). The public discussion is submitted at the same time
as the dispatch to the IHRU: it starts on the dispatch date. -/
def publicDiscussionStart (sentToIHRU : Date) : Date := sentToIHRU

/-- Source: DL 307/2009 [corpo] art. 17 n.º 5 (vigor 1900-01-01). The act of approval is published by aviso in the
Diário da República, 2.ª série, and also made available on the municipality's website (both required). -/
def approvalPublicityComplete (publishedInDR2 publishedOnSite : Bool) : Bool := publishedInDR2 && publishedOnSite

theorem art17_only_assembly_on_proposal (a p : Organ) :
    approvalCompetent a p = true ↔ a = Organ.assembleiaMunicipal ∧ p = Organ.camaraMunicipal := by
  cases a <;> cases p <;> simp [approvalCompetent]

/-- For a draft sent on Monday, 2 March 2026, the opinion is due by Monday the 23rd, and not by the
17th. The working days also skip Christmas and New Year's Day. -/
theorem art17_opinion_deadline_example :
    ihruOpinionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ ∧
    ihruOpinionDeadline ⟨2024, 12, 20⟩ = ⟨2025, 1, 14⟩ := by
  decide +kernel

/-! ## Art. 20: duration of an operation -/

/-- How the operation was approved. -/
inductive ApprovalKind where
  /-- Through its own instrument (art. 17); duration fixed in the ERU or PERU, extendable. -/
  | ownInstrument
  /-- Through a plano de pormenor de reabilitação urbana; duration is the execution period of the plan. -/
  | ppru
  deriving DecidableEq, Repr

/-- Source: DL 307/2009 [corpo] art. 20 n.ºs 1 e 3 (vigor 1900-01-01). Absolute ceiling, in years from approval. -/
def maxOperationYears : Nat := 15

/-- Source: DL 307/2009 [corpo] art. 20 n.ºs 1, 2 e 3 (vigor 1900-01-01). Years an operation is in force: the period
fixed (ERU/PERU or the plan's execution period), plus an extension only for an operation of its own instrument and
only if approved by the assembleia on the câmara's proposal, never above 15 years from approval. -/
def operationTermYears (kind : ApprovalKind) (fixedYears extensionYears : Nat) (extensionApprovedValidly : Bool) : Nat :=
  match kind with
  | .ownInstrument => min (fixedYears + (if extensionApprovedValidly then extensionYears else 0)) maxOperationYears
  | .ppru => min fixedYears maxOperationYears

/-- Source: DL 307/2009 [corpo] art. 20 n.ºs 1 e 3 (vigor 1900-01-01). Last day of validity of the operation. -/
def operationExpiry (approval : Date) (termYears : Nat) : Date := addYears approval termYears

/-- Source: DL 307/2009 [corpo] art. 20 n.º 4 (vigor 1900-01-01). A new operation covering the same area may be
approved once the period has ended. -/
def newOperationAllowed (approval : Date) (termYears : Nat) (today : Date) : Bool :=
  decide (operationExpiry approval termYears < today)

theorem art20_term_le_max (k : ApprovalKind) (f e : Nat) (ok : Bool) :
    operationTermYears k f e ok ≤ maxOperationYears := by
  cases k <;> simp only [operationTermYears] <;> omega

/-- An extension never shortens an operation. -/
theorem art20_extension_never_shortens (f e : Nat) (ok : Bool) :
    operationTermYears .ownInstrument f 0 false ≤ operationTermYears .ownInstrument f e ok := by
  cases ok <;> simp [operationTermYears, maxOperationYears] <;> omega

/-- A plano de pormenor operation has no extension (art. 20 n.º 3 mentions none). -/
theorem art20_ppru_no_extension (f : Nat) :
    operationTermYears .ppru f 0 false = min f maxOperationYears := rfl

/-- The 15-year ceiling binds the sum of the fixed period and the extension, not the extension alone. -/
theorem art20_cap_binds_sum (f e : Nat) (h : maxOperationYears < f + e) :
    operationTermYears .ownInstrument f e true = maxOperationYears := by
  simp only [operationTermYears, maxOperationYears, if_true] at *; omega

/-- A new operation is possible only the day after the last day of the old one. -/
theorem art20_n4_cliff :
    newOperationAllowed ⟨2010, 3, 1⟩ 15 ⟨2025, 3, 1⟩ = false ∧
    newOperationAllowed ⟨2010, 3, 1⟩ 15 ⟨2025, 3, 2⟩ = true := by decide

/-! ## Art. 20-A: monitoring and evaluation -/

/-- Source: DL 307/2009 [corpo] art. 20-A n.º 2 (vigor 1900-01-01). An evaluation report is due at every completed
fifth year of the operation. -/
def evaluationReportDue (completedYears : Nat) : Bool := decide (0 < completedYears) && decide (completedYears % 5 = 0)

/-- Source: DL 307/2009 [corpo] art. 20-A n.º 1 (vigor 1900-01-01). A monitoring report is due every year the
operation is in progress. -/
def monitoringReportDue (completedYears : Nat) : Bool := decide (0 < completedYears)

/-- Source: DL 307/2009 [corpo] art. 20-A n.ºs 1, 2 e 3 (vigor 1900-01-01). The yearly obligations are met if the
monitoring report (and, in a fifth year, the evaluation report) were submitted to the assembleia
municipal and, when there is a report due, it and the assembly's assessment are published on the
municipality's website. -/
def reportingObligationsMet (completedYears : Nat)
    (monitoringSubmitted evaluationSubmitted publishedOnSite : Bool) : Bool :=
  (!monitoringReportDue completedYears || (monitoringSubmitted && publishedOnSite)) &&
  (!evaluationReportDue completedYears || evaluationSubmitted)

/-- Before the first full year no report is due, and there is nothing to publish. -/
example : reportingObligationsMet 0 false false false = true ∧
    reportingObligationsMet 1 true false false = false ∧
    reportingObligationsMet 5 true true true = true := by
  decide

/-- Within the 15-year maximum of art. 20 there are exactly three evaluations, at years 5, 10 and 15, and each of
them falls in a year that also has a monitoring report. -/
theorem art20A_evaluations_within_max :
    (∀ y, y ≤ maxOperationYears → evaluationReportDue y = true → y = 5 ∨ y = 10 ∨ y = 15) ∧
    (∀ y, evaluationReportDue y = true → monitoringReportDue y = true) := by
  constructor
  · decide
  · intro y h
    simp only [evaluationReportDue, monitoringReportDue, Bool.and_eq_true, decide_eq_true_eq] at *
    exact h.1

/-! ## Art. 49: exemption from prior control -/

/-- Source: DL 307/2009 [corpo] art. 49 n.º 1 (vigor 1900-01-01). Urban operations promoted by the managing entity
that amount to carrying out the rehabilitation operation are exempt from prior control, whatever the type of the
operation. -/
def exemptFromPriorControl (promotedByManagingEntity amountsToExecutingOperation : Bool) : Bool :=
  promotedByManagingEntity && amountsToExecutingOperation

/-- Source: DL 307/2009 [corpo] art. 49 n.º 2 (vigor 1900-01-01). Latest date to inform the câmara: 20 days before the
start of the works. -/
def latestNoticeDate (start : Date) : Date := subDays start 20

/-- Source: DL 307/2009 [corpo] art. 49 n.º 2 (vigor 1900-01-01). A managing entity other than the municipality must
inform the câmara at least 20 days before the start; the municipality itself owes no such notice. -/
def noticeToCamaraInTime (managingEntityIsMunicipality : Bool) (notice start : Date) : Bool :=
  managingEntityIsMunicipality || decide (notice ≤ latestNoticeDate start)

theorem art49_municipality_no_notice (n s : Date) : noticeToCamaraInTime true n s = true := by
  simp [noticeToCamaraInTime]

/-- Notice 20 days before is in time, 19 days before is not. -/
theorem art49_notice_cliff :
    noticeToCamaraInTime false ⟨2025, 2, 10⟩ ⟨2025, 3, 2⟩ = true ∧
    noticeToCamaraInTime false ⟨2025, 2, 11⟩ ⟨2025, 3, 2⟩ = false := by decide

/-! ## Art. 53-C: comunicação prévia -/

/-- Source: DL 307/2009 [corpo] art. 53-C n.ºs 1 e 2 (vigor 2024-03-04). The comunicação carries
the elements of art. 35 n.º 4 RJUE; a municipality that is not the managing entity forwards it at
once to that entity and notifies the interested party within five working days of `received`. -/
def comunicacaoHandledCorrectly (municipalityIsManagingEntity : Bool)
    (hasRequiredElements forwardedImmediately : Bool) (received notified : Date) : Bool :=
  hasRequiredElements &&
  (municipalityIsManagingEntity ||
    (forwardedImmediately && decide (notified ≤ fimDiasUteis received 5)))

/-- Five working days from Monday, 2 March 2026, end on Monday the 9th. -/
example : [9, 10].map (fun d => comunicacaoHandledCorrectly false true true ⟨2026, 3, 2⟩
    ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 59: forced lease -/

/-- Source: DL 307/2009 [corpo] art. 59 n.º 1 (vigor 2019-06-20); DL 555/1999 [corpo] art. 108 n.º
2 (vigor 2019-06-20). Last of the 20 days, read as working days, to repay the works of art. 55 n.º
4 or to propose another way to extinguish the debt. The article does not name their start; art.
108 n.º 2 of the RJUE, which art. 55 n.º 4 applies, counts them from the notification to pay. -/
def limiteRessarcimento (notification : Date) : Date := fimDiasUteis notification 20

/-- Source: DL 307/2009 [corpo] art. 59 n.º 1 (vigor 2019-06-20). After the works, if the owner
neither repaid in full nor proposed an alternative (dação, consignação de rendimentos) by the last
day, the managing entity may choose forced lease instead of judicial collection. -/
def forcedLeaseOptionOpen (worksDone : Bool) (notification : Date)
    (repaid alternativeProposed : Option Date) (today : Date) : Bool :=
  worksDone && emFalta (limiteRessarcimento notification) today repaid &&
    emFalta (limiteRessarcimento notification) today alternativeProposed

/-- The option is never open within the 20 days, nor after a repayment or an alternative proposal
made by the last of them. -/
theorem art59_option_closed (w : Bool) (n today : Date) (r a : Option Date)
    (h : ¬ limiteRessarcimento n < today ∨
      (r.any fun d => decide (d ≤ limiteRessarcimento n)) = true ∨
      (a.any fun d => decide (d ≤ limiteRessarcimento n)) = true) :
    forcedLeaseOptionOpen w n r a today = false := by
  rcases h with h | h | h <;> simp [forcedLeaseOptionOpen, emFalta, h]

/-- Notified on Monday, 2 March 2026, the owner has until Monday the 30th. On the 23rd nothing is
open yet, and a payment on the 30th closes the option. -/
example : [23, 30, 31].map (fun d => forcedLeaseOptionOpen true ⟨2026, 3, 2⟩ none none
      ⟨2026, 3, d⟩) = [false, false, true] ∧
    forcedLeaseOptionOpen true ⟨2026, 3, 2⟩ (some ⟨2026, 3, 30⟩) none ⟨2026, 4, 10⟩ = false := by
  decide +kernel

/-! ## Art. 62: venda forçada -/

/-- Source: DL 307/2009 [corpo] art. 62 n.º 1 (vigor 2012-09-13). Forced sale at public auction is open, as an
alternative to expropriation, when the owners did not comply with the duty to rehabilitate (art. 55 n.º 1) or answered
the notification saying they cannot or will not do the works. -/
def forcedSaleAvailable (ownersDidNotComply ownersSaidCannotOrWillNot : Bool) : Bool :=
  ownersDidNotComply || ownersSaidCannotOrWillNot

/-- Source: DL 307/2009 [corpo] art. 62 n.º 1 (vigor 2012-09-13). The buyer must undertake to rehabilitate within the
period originally set, counted from the arrematação; this is the last day, passed from a day that is
not a working one. -/
def rehabilitationDeadline (arrematacao : Date) (originalPeriodDays : Nat) : Date :=
  fimDiasSeguidos arrematacao originalPeriodDays

/-- A unit of a building under horizontal property, for art. 62 n.º 2. -/
structure Unit where
  necessaryForRehabilitation : Bool
  deriving DecidableEq, Repr

/-- Source: DL 307/2009 [corpo] art. 62 n.º 2 (vigor 2012-09-13). In a building in horizontal property only the
autonomous units (or parts that can be made so) necessary to fulfil the duty to rehabilitate may be sold; the owner keeps
the others. -/
def forcedSaleUnits (units : List Unit) : List Unit := units.filter (·.necessaryForRehabilitation)

/-- Source: DL 307/2009 [corpo] art. 62 n.º 2 (vigor 2012-09-13). The units the owner keeps. -/
def ownerKeptUnits (units : List Unit) : List Unit := units.filter (fun u => !u.necessaryForRehabilitation)

/-- Source: DL 307/2009 [corpo] art. 62 n.º 3 (vigor 2012-09-13). Both the managing entity and the municipality hold a
right of first refusal at the auction; true for these two holders only. -/
def hasPreferenceAtAuction (isManagingEntity isMunicipality : Bool) : Bool := isManagingEntity || isMunicipality

/-- Source: DL 307/2009 [corpo] art. 62 n.º 4 (vigor 2012-09-13). The resolution to promote the forced sale must be
reasoned, notified as the Código das Expropriações requires for the resolution to expropriate, and always state the base
value resulting from an appraisal made under that code. -/
def saleResolutionValid (reasoned notifiedAsExpropriationResolution : Bool) (baseValue : Option Cents) : Bool :=
  reasoned && notifiedAsExpropriationResolution && baseValue.isSome

/-- Source: DL 307/2009 [corpo] art. 62 n.º 5 (vigor 2012-09-13). The owner may sell to a third party, and comment on or
counter-propose on the base value (with an expert's report), only within the period of art. 11 n.º 5 of the Código das
Expropriações (`periodDays`, an input: 20 days, or 30 after an edital), in working days. -/
def ownerMayActOnProposal (proposalReceived act : Date) (periodDays : Nat) : Bool :=
  decide (act ≤ fimDiasUteis proposalReceived periodDays)

/-- A proposal received on 2 March 2026 may be answered until the 30th. -/
example : [30, 31].map (fun d => ownerMayActOnProposal ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ 20) =
    [true, false] := by
  decide +kernel

/-- Source: DL 307/2009 [corpo] art. 62 n.º 6 b) (vigor 2012-09-13). The managing entity has five days from receiving the
identity of the intended buyer to notify him of the duty to rehabilitate and of the applicable
regime, read as working days. -/
def buyerNotificationInTime (ownerInformed notified : Date) : Bool :=
  decide (notified ≤ fimDiasUteis ownerInformed 5)

/-- Informed on Thursday, 5 March 2026, the entity has until Thursday the 12th. -/
example : [12, 13].map (fun d => buyerNotificationInTime ⟨2026, 3, 5⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 307/2009 [corpo] art. 62 n.º 6 a) e c) (vigor 2012-09-13). The owner's own sale may happen only after he
informed the managing entity of the intention and of the buyer, and the buyer was notified under b). -/
def ownerSaleAllowed (ownerInformedEntityOfBuyer buyerNotified : Bool) : Bool := ownerInformedEntityOfBuyer && buyerNotified

/-- Reaction of the managing entity to a counterproposal. -/
inductive Acceptance where
  | totally
  | partially
  | rejected
  deriving DecidableEq, Repr

/-- The owner's answer to the proposed base value (n.ºs 5, 7, 8). -/
inductive OwnerResponse where
  | agrees
  /-- None by the end of the period of n.º 5; a refusal without a counterproposal too. -/
  | noCounterproposal
  /-- A reasoned counterproposal with its value and the entity's reaction. -/
  | counterproposal (value : Cents) (acceptance : Acceptance)

/-- Source: DL 307/2009 [corpo] art. 62 n.º 7 a) e b), n.º 8 (vigor 2012-09-13), art. 63 n.º 6
(vigor 2012-09-13); Lei 168/1999 [anexo] art. 11 n.º 6 (vigor 1900-01-01). The managing entity may
start the auction whatever the owner answered, except while the value is not yet fixed
(`valueFixed`) after it rejected a counterproposal above the appraisal. -/
def mayStartAuction (appraised : Cents) (valueFixed : Bool) (r : OwnerResponse) : Bool :=
  match r with
  | .counterproposal v .rejected => valueFixed || !decide (appraised < v)
  | _ => true

/-- Source: DL 307/2009 [corpo] art. 62 n.º 7 (segundo) (vigor 2012-09-13). If the counterproposal exceeds the appraised
base value, the base value of the auction becomes the value fixed under art. 63 n.ºs 2 to 5 (`art63Value`, an input);
otherwise it is the appraised value, revised (`revisedMinimum`) when a counterproposal was accepted (n.º 7 b)). -/
def art62_n7_second_baseValue (appraised : Cents) (r : OwnerResponse) (art63Value revisedMinimum : Cents) : Cents :=
  match r with
  | .counterproposal v acc =>
    if appraised < v then art63Value
    else if acc = Acceptance.rejected then appraised else revisedMinimum
  | _ => appraised

/-- Source: DL 307/2009 [corpo] art. 62 n.º 9 (vigor 2012-09-13). The decision to start the auction is both notified to
the interested party (as the declaration of public utility is) and published as for the sale of State property. -/
def startDecisionCommunicated (notifiedToInterested publicised : Bool) : Bool := notifiedToInterested && publicised

/-- Source: DL 307/2009 [corpo] art. 62 n.º 11 b) (vigor 2012-09-13). The registered encumbrance of non-alienation and
non-encumbrance can be cancelled only on a certificate from the managing entity attesting completion of the works. -/
def encumbranceCancellable (hasCertificateOfCompletion : Bool) : Bool := hasCertificateOfCompletion

/-- Source: DL 307/2009 [corpo] art. 62 n.º 12 (vigor 2012-09-13). On the day `today`, the buyer
is in default if rehabilitation did not begin within six months of the arrematação (or
acquisition), or, having begun, was not completed by the stipulated deadline
(`rehabilitationDeadline`). -/
def rehabilitationDefault (acquisition : Date) (started completed : Option Date)
    (completionDeadline today : Date) : Bool :=
  emFalta (passaFimDiaUtil (addMonths acquisition 6)) today started ||
    ((started.any fun s => decide (s ≤ today)) && emFalta completionDeadline today completed)

/-- Six months from 8 September 2025 end on Sunday, 8 March 2026: works begun on the 9th are in
time, and on the 10th they are not. -/
example : [9, 10].map (fun d => rehabilitationDefault ⟨2025, 9, 8⟩ (some ⟨2026, 3, d⟩) none
    ⟨2027, 3, 8⟩ ⟨2026, 4, 1⟩) = [false, true] := by
  decide +kernel

/-- Acquired on 10 January 2026, with the works planned for 1 August: on 1 May nobody is in default,
and on 13 July the buyer is, with or without a planned date. -/
example : [some ⟨2026, 8, 1⟩, none].map (fun s =>
      [(⟨2026, 5, 1⟩ : Date), ⟨2026, 7, 13⟩].map fun t =>
        rehabilitationDefault ⟨2026, 1, 10⟩ s none ⟨2027, 1, 11⟩ t) =
    [[false, true], [false, true]] := by
  decide +kernel

/-- Source: DL 307/2009 [corpo] art. 62 n.º 12 b) (vigor 2012-09-13). A defaulting buyer cannot receive more than he
spent on the acquisition; this is what he receives out of `amount`. -/
def defaulterReceives (spent amount : Int) : Int := min spent amount

/-- Source: DL 307/2009 [corpo] art. 62 n.º 12 b) (vigor 2012-09-13). The excess over what he spent reverts to the
former owner. -/
def excessToFormerOwner (spent amount : Int) : Int := max 0 (amount - spent)

/-- Source: DL 307/2009 [corpo] art. 62 n.º 13 (vigor 2012-09-13). If nobody bids, the managing entity pays the appraised
price and must rehabilitate within the original period counted from the auction date, on pain of
reversion to the former owner. -/
def reversionToFormerOwner (auctionDate : Date) (originalPeriodDays : Nat)
    (rehabilitated : Option Date) (today : Date) : Bool :=
  emFalta (rehabilitationDeadline auctionDate originalPeriodDays) today rehabilitated

/-- Thirty days from 6 February 2026 end on Sunday, 8 March, and pass to the 9th. Works finished
later do not stop the reversion. -/
example : [9, 10].map (fun d => reversionToFormerOwner ⟨2026, 2, 6⟩ 30 none ⟨2026, 3, d⟩) =
      [false, true] ∧
    [(⟨2026, 3, 9⟩ : Date), ⟨2026, 3, 10⟩].map (fun c =>
      reversionToFormerOwner ⟨2026, 2, 6⟩ 30 (some c) ⟨2026, 12, 1⟩) = [false, true] := by
  decide +kernel

theorem art62_n2_partition (units : List Unit) :
    (forcedSaleUnits units).length + (ownerKeptUnits units).length = units.length := by
  induction units with
  | nil => rfl
  | cons u us ih =>
    cases h : u.necessaryForRehabilitation <;> simp [forcedSaleUnits, ownerKeptUnits, List.filter, h] at ih ⊢ <;> omega

theorem art62_n2_sold_all_necessary (units : List Unit) :
    ∀ u ∈ forcedSaleUnits units, u.necessaryForRehabilitation = true := by
  intro u hu
  simp [forcedSaleUnits, List.mem_filter] at hu
  exact hu.2

/-- What the defaulter receives and what reverts to the former owner always add up to the amount. -/
theorem art62_n12_split (spent amount : Int) :
    defaulterReceives spent amount + excessToFormerOwner spent amount = amount := by
  unfold defaulterReceives excessToFormerOwner
  omega

theorem art62_n12_defaulter_cap (spent amount : Cents) : defaulterReceives spent amount ≤ spent := by
  exact Int.min_le_left _ _

/-- The start waits in one case only: a rejected counterproposal above the appraisal, until the
value is fixed. -/
theorem art62_mayStart_iff (appraised : Cents) (fixed : Bool) (r : OwnerResponse) :
    mayStartAuction appraised fixed r = false ↔
      fixed = false ∧ ∃ v, r = .counterproposal v .rejected ∧ appraised < v := by
  cases r with
  | agrees => simp [mayStartAuction]
  | noCounterproposal => simp [mayStartAuction]
  | counterproposal v a => cases a <;> simp [mayStartAuction]

/-- The two paragraphs 7 overlap: a counterproposal above the appraisal, accepted in part, satisfies n.º 7 b) (revised
minimum) and the second n.º 7 (value of art. 63); the encoding gives the second the priority, as the more specific. -/
theorem art62_n7_overlap_resolved :
    art62_n7_second_baseValue 100 (.counterproposal 150 .partially) 140 120 = 140 := by decide

/-- A rejected counterproposal below the appraisal leaves the appraised base value. -/
theorem art62_n7_rejected_keeps_appraisal :
    art62_n7_second_baseValue 100 (.counterproposal 80 .rejected) 140 120 = 100 := by decide

/-! ## Art. 64: restructuring of property -/

/-- Source: DL 307/2009 [corpo] art. 64 n.º 1 b), c), d) (vigor 1900-01-01). The 12-month period after notification to the
owner, before suspension (n.º 2); the end passes. -/
def restructuringBasePeriodEnd (notification : Date) : Date :=
  passaFimDiaUtil (addMonths notification 12)

/-- How a licensing or comunicação prévia procedure turned out. -/
inductive ProcedureOutcome where
  | pending
  | refusedOn (date : Date)
  | admitted
  deriving Repr

/-- Source: DL 307/2009 [corpo] art. 64 n.º 2 (vigor 1900-01-01). Last day of the period of 12 months of n.º 1 b) to d):
suspended from the start of the licensing/comunicação prévia procedure; the suspension ends if the operation is refused or
not admitted (the days lost are added back to the nominal end, which then passes); if pending or
admitted, `none`: no end is fixed. -/
def restructuringPeriodEnd (notification : Date) (procedure : Option (Date × ProcedureOutcome)) :
    Option Date :=
  let nominal := addMonths notification 12
  let base := restructuringBasePeriodEnd notification
  match procedure with
  | none => some base
  | some (start, outcome) =>
    if base < start then some base
    else match outcome with
      | .refusedOn e =>
        let retoma := if nominal < start then start else nominal
        some (passaFimDiaUtil (retoma.addDays (e.toDays - start.toDays)))
      | _ => none

/-- Source: DL 307/2009 [corpo] art. 64 n.º 1 b), c), d) (vigor 1900-01-01). Grounds b) to d) are available when the
owner, notified, did not act within the period without legitimate reason. `complied` is the day on
which he used the land or did the works of the notification. -/
def restructuringGroundBCD (periodEnd : Option Date) (complied : Option Date) (today : Date)
    (legitimateReason : Bool) : Bool :=
  !legitimateReason && match periodEnd with
    | some e => emFalta e today complied
    | none => false

/-- Twelve months from 8 March 2025 end on a Sunday: the ground opens only after Monday the 9th. -/
example : [9, 10].map (fun d => restructuringGroundBCD (restructuringPeriodEnd ⟨2025, 3, 8⟩ none)
    none ⟨2026, 3, d⟩ false) = [false, true] := by
  decide +kernel

/-- Notified on 10 January 2024, the owner who built that year is not caught in 2026; the one who
built after the period is. -/
example : [some ⟨2024, 9, 1⟩, some ⟨2025, 6, 1⟩, none].map (fun c => restructuringGroundBCD
    (restructuringPeriodEnd ⟨2024, 1, 10⟩ none) c ⟨2026, 2, 2⟩ false) = [false, true, true] := by
  decide +kernel

/-- A procedure from 1 to 21 June 2024, refused, adds its 20 days: 10 January 2025 becomes the 30th.
One started on the day to which the end had passed leaves that day free again after the refusal. -/
example : restructuringPeriodEnd ⟨2024, 1, 10⟩ (some (⟨2024, 6, 1⟩, .refusedOn ⟨2024, 6, 21⟩)) =
      some ⟨2025, 1, 30⟩ ∧
    restructuringPeriodEnd ⟨2025, 3, 8⟩ (some (⟨2026, 3, 9⟩, .refusedOn ⟨2026, 3, 20⟩)) =
      some ⟨2026, 3, 20⟩ := by
  decide +kernel

/-- Source: DL 307/2009 [corpo] art. 64 n.º 3 (vigor 1900-01-01). When the restructuring covers more than one building or
plot, expropriation must be preceded by a proposal of agreement on co-ownership of the new buildings
and, only if some assets revert to the public domain, by a proposal to acquire them under private
law. -/
def expropriationMayProceed (buildingsOrPlots : Nat) (assetsToPublicDomain : Bool)
    (coOwnershipProposalMade privateLawProposalMade : Bool) : Bool :=
  decide (buildingsOrPlots ≤ 1) ||
    (coOwnershipProposalMade && (!assetsToPublicDomain || privateLawProposalMade))

/-- Two buildings and the co-ownership proposal made: the second proposal is only missing if some
assets go to the public domain. -/
example : [false, true].map (fun p => expropriationMayProceed 2 p true false) = [true, false] := by
  decide

/-- An admitted operation suspends the period without end (the text gives none), so the owner can never be caught by
grounds b) to d) after the procedure started within the period. -/
theorem art64_admitted_never_expires (n s : Date) (c : Option Date) (t : Date) (l : Bool)
    (h : ¬ (restructuringBasePeriodEnd n < s)) :
    restructuringGroundBCD (restructuringPeriodEnd n (some (s, .admitted))) c t l = false := by
  have semFim : restructuringPeriodEnd n (some (s, .admitted)) = none := by
    unfold restructuringPeriodEnd
    exact if_neg h
  rw [semFim]
  simp [restructuringGroundBCD]

/-! ## Art. 77-A: scope of the simplified regime (Part III) -/

/-- Facts about the building for art. 77-A. -/
structure Building where
  /-- Completion date of the construction. -/
  completion : Date
  legallyExisting : Bool
  /-- n.º 1 b): insufficiency, degradation or obsolescence justify a rehabilitation (judgment). -/
  interventionJustified : Bool
  /-- n.º 3 a), n.º 4: individually classified or in the process of classification. -/
  individuallyClassifiedOrInProcess : Bool
  /-- n.º 3 b): in an area of illegal urban genesis. -/
  inIllegalGenesisArea : Bool
  /-- Located in an ARU. -/
  inARU : Bool
  /-- n.º 4: in a protection zone. -/
  inProtectionZone : Bool

/-- Facts about the operation for art. 77-A n.º 2 and n.º 4. -/
structure Operation where
  preservesMainFacades : Bool
  keepsHeritageElements : Bool
  keepsFloorsAndRoofShape : Bool
  doesNotReduceStructuralResistance : Bool
  /-- New openings in the facade or roof. -/
  newOpeningsInFacadeOrRoof : Bool

/-- Source: DL 307/2009 [corpo] art. 77-A n.º 2 (vigor 1900-01-01). The four cumulative requirements a) to d). -/
def meetsCumulativeRequirements (o : Operation) : Bool :=
  o.preservesMainFacades && o.keepsHeritageElements && o.keepsFloorsAndRoofShape && o.doesNotReduceStructuralResistance

/-- Source: DL 307/2009 [corpo] art. 77-A n.º 1 a) (vigor 1900-01-01). Construction legally existing and completed at
least 30 years before `today`. -/
def oldEnough (b : Building) (today : Date) : Bool := b.legallyExisting && decide (addYears b.completion 30 ≤ today)

/-- Source: DL 307/2009 [corpo] art. 77-A n.ºs 1 a 4 (vigor 1900-01-01). The regime of Part III applies to the operation
if the building is 30 years old and needs the intervention, the operation meets the four requirements, the building is
not classified or in process, is not in an illegal-genesis area unless in an ARU, and, if in a protection zone, the
operation brings no new openings in the facade or roof. -/
def partIIIApplies (b : Building) (o : Operation) (today : Date) : Bool :=
  oldEnough b today && b.interventionJustified && meetsCumulativeRequirements o &&
  !b.individuallyClassifiedOrInProcess &&
  !(b.inIllegalGenesisArea && !b.inARU) &&
  !(b.inProtectionZone && o.newOpeningsInFacadeOrRoof)

/-- Classified buildings are always outside the regime, whatever else holds. -/
theorem art77A_classified_excluded (b : Building) (o : Operation) (t : Date)
    (h : b.individuallyClassifiedOrInProcess = true) : partIIIApplies b o t = false := by
  simp [partIIIApplies, h]

/-- Protection zone: n.º 4 removes from the regime any operation with new openings, although n.º 2 a) and c) allow new
openings at the ground floor and in the roof space. -/
theorem art77A_protection_zone_new_openings (b : Building) (o : Operation) (t : Date)
    (hz : b.inProtectionZone = true) (ho : o.newOpeningsInFacadeOrRoof = true) :
    partIIIApplies b o t = false := by
  simp [partIIIApplies, hz, ho]

/-- The same operation on an otherwise identical building outside a protection zone is covered. -/
theorem art77A_same_operation_outside_zone :
    partIIIApplies ⟨⟨1980, 1, 1⟩, true, true, false, false, true, true⟩ ⟨true, true, true, true, true⟩ ⟨2025, 1, 1⟩ = false ∧
    partIIIApplies ⟨⟨1980, 1, 1⟩, true, true, false, false, true, false⟩ ⟨true, true, true, true, true⟩ ⟨2025, 1, 1⟩ = true := by
  decide

/-- Illegal-genesis areas are excluded unless in an ARU. -/
theorem art77A_illegal_genesis (b : Building) (o : Operation) (t : Date)
    (h1 : b.inIllegalGenesisArea = true) (h2 : b.inARU = false) : partIIIApplies b o t = false := by
  simp [partIIIApplies, h1, h2]

/-- A building completed exactly 30 years ago qualifies, one day short does not. -/
theorem art77A_age_cliff :
    oldEnough ⟨⟨1995, 6, 15⟩, true, true, false, false, false, false⟩ ⟨2025, 6, 15⟩ = true ∧
    oldEnough ⟨⟨1995, 6, 15⟩, true, true, false, false, false, false⟩ ⟨2025, 6, 14⟩ = false := by decide

/-! ## Art. 77-B: prior control in Part III -/

/-- Procedure applied to an operation of Part III. -/
inductive Procedure where
  | exempt
  | simplifiedPriorControl
  deriving DecidableEq, Repr

/-- Source: DL 307/2009 [corpo] art. 77-B n.º 1 (vigor 1900-01-01). The simplified prior-control procedure of arts. 53-A
to 53-G applies unless the operation is exempt under this decree-law or the RJUE. -/
def partIIIProcedure (exemptFromPriorControl : Bool) : Procedure :=
  if exemptFromPriorControl then .exempt else .simplifiedPriorControl

/-- Source: DL 307/2009 [corpo] art. 77-B n.º 2 (vigor 1900-01-01). In protection-zone cases (art. 77-A n.º 4) the
municipality must forward the comunicação at once to the heritage administration, which has 10 working days to give a
non-binding opinion; this says whether forwarding is owed. -/
def mustForwardToHeritage (protectionZoneCase : Bool) : Bool := protectionZoneCase

/-- Source: DL 307/2009 [corpo] art. 77-B n.ºs 2 e 3 (vigor 1900-01-01). If the 10 working days
after the comunicação was sent (`sent`) pass without the heritage administration pronouncing
itself, it is deemed not to oppose. An opinion given later does not undo it. -/
def heritageDeemedNotToOppose (protectionZoneCase : Bool) (sent : Date) (opinion : Option Date)
    (today : Date) : Bool :=
  protectionZoneCase && emFalta (fimDiasUteis sent 10) today opinion

theorem art77B_no_deemed_within_period (p : Bool) (sent today : Date) (opinion : Option Date)
    (h : ¬ fimDiasUteis sent 10 < today) :
    heritageDeemedNotToOppose p sent opinion today = false := by
  simp [heritageDeemedNotToOppose, nada_em_falta_no_prazo _ _ _ h]

/-- Sent on Monday, 2 March 2026: the ten working days end on the 16th. An opinion of that day stops
the presumption, and one of the 23rd, the 15th working day, does not. -/
example : [16, 17].map (fun d => heritageDeemedNotToOppose true ⟨2026, 3, 2⟩ none ⟨2026, 3, d⟩) =
      [false, true] ∧
    [16, 23].map (fun d => heritageDeemedNotToOppose true ⟨2026, 3, 2⟩ (some ⟨2026, 3, d⟩)
      ⟨2026, 4, 1⟩) = [false, true] := by
  decide +kernel

/-! ## Art. 77-C: contraordenações -/

/-- The offences of art. 77-C n.º 1 that still exist (alínea c) is revoked). -/
inductive Offence where
  | a | b | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Natural or legal person. -/
inductive Person where
  | singular
  | coletiva
  deriving DecidableEq, Repr

/-- A coima frame, in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Euros to cents. -/
def euros (n : Int) : Cents := n * 100

/-- Source: DL 307/2009 [corpo] art. 77-C n.ºs 2, 3 e 5 (vigor 2024-03-04). Frame of the coima for each offence:
a) 500 to 200 000 € (natural) or 1500 to 450 000 € (legal person); b) 3000 to 200 000 € or 6000 to 450 000 €; d) to h)
3000 to 200 000 € for both. -/
def baseFrame (o : Offence) (p : Person) : Frame :=
  match o, p with
  | .a, .singular => ⟨euros 500, euros 200000⟩
  | .a, .coletiva => ⟨euros 1500, euros 450000⟩
  | .b, .singular => ⟨euros 3000, euros 200000⟩
  | .b, .coletiva => ⟨euros 6000, euros 450000⟩
  | _, _ => ⟨euros 3000, euros 200000⟩

/-- Source: DL 307/2009 [corpo] art. 77-C n.º 4 (vigor 2024-03-04). The frame still written for the revoked alínea c):
500 to 100 000 € (natural) or 1500 to 250 000 € (legal person). No offence can use it. -/
def legacyFrameC (p : Person) : Frame :=
  match p with
  | .singular => ⟨euros 500, euros 100000⟩
  | .coletiva => ⟨euros 1500, euros 250000⟩

/-- Source: DL 307/2009 [corpo] art. 77-C n.º 6 (vigor 2024-03-04). Negligence is punishable and halves both the minimum
and the maximum. -/
def frame (o : Offence) (p : Person) (negligent : Bool) : Frame :=
  let f := baseFrame o p
  if negligent then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: DL 307/2009 [corpo] art. 77-C n.º 7 (vigor 2024-03-04). An attempt is punished with the frame of the
consummated offence, specially attenuated (`attenuate`, defined by the general contraordenações
regime, an input). An attempt is intentional, so the frame is never the one of negligence. -/
def attemptFrame (attenuate : Frame → Frame) (o : Offence) (p : Person) : Frame :=
  attenuate (frame o p false)

theorem art77C_frames_well_formed (o : Offence) (p : Person) (n : Bool) :
    0 < (frame o p n).lo ∧ (frame o p n).lo ≤ (frame o p n).hi := by
  cases o <;> cases p <;> cases n <;> decide

theorem art77C_negligence_lowers (o : Offence) (p : Person) :
    (frame o p true).lo ≤ (frame o p false).lo ∧ (frame o p true).hi ≤ (frame o p false).hi := by
  cases o <;> cases p <;> decide

/-- For alíneas d) to h) the frame does not depend on the kind of person. -/
theorem art77C_dh_same_for_both (o : Offence) (h : o ≠ .a ∧ o ≠ .b) :
    baseFrame o .singular = baseFrame o .coletiva := by
  cases o <;> simp_all [baseFrame]

/-- A legal person never gets a lower frame than a natural person. -/
theorem art77C_coletiva_ge_singular (o : Offence) (n : Bool) :
    (frame o .singular n).lo ≤ (frame o .coletiva n).lo ∧ (frame o .singular n).hi ≤ (frame o .coletiva n).hi := by
  cases o <;> cases n <;> decide

/-- The frame of the revoked alínea c) is strictly below that of the sibling alínea a), and well formed. -/
theorem art77C_legacy_c_below_a (p : Person) :
    (legacyFrameC p).hi < (baseFrame .a p).hi ∧ (legacyFrameC p).lo = (baseFrame .a p).lo := by
  cases p <;> decide

/-! ## Art. 77-D: accessory sanctions -/

/-- The accessory sanctions of art. 77-D n.º 1. -/
inductive Accessory where
  | forfeiture
  | professionInterdiction
  | subsidyDeprivation
  deriving DecidableEq, Repr

/-- Source: DL 307/2009 [corpo] art. 77-D n.º 1 (vigor 1900-01-01). Accessory sanctions may be applied together with the
coima, depending on gravity and fault (a judgment, an input). -/
def accessoryMayBeImposed (coimaImposed gravityAndFaultWarrant : Bool) : Bool := coimaImposed && gravityAndFaultWarrant

/-- Source: DL 307/2009 [corpo] art. 77-D n.º 1 b) e c) (vigor 1900-01-01). The interdiction and the deprivation of
subsidy last at most four years (48 months); forfeiture has no duration. -/
def accessoryDurationValid (s : Accessory) (months : Nat) : Bool :=
  match s with
  | .forfeiture => true
  | _ => decide (months ≤ 48)

/-- Source: DL 307/2009 [corpo] art. 77-D n.º 2 (vigor 1900-01-01). Coimas and accessory sanctions applied to a sole trader
or company licensed for construction, or to its legal representative, are communicated to the ICI. -/
def communicateToICI (soleTraderCompanyOrRepresentative licensedForConstruction : Bool) : Bool :=
  soleTraderCompanyOrRepresentative && licensedForConstruction

/-- Offences of alíneas d) to h) (false statements and prohibited authorship). -/
def isDToH : Offence → Bool
  | .a | .b => false
  | _ => true

/-- Source: DL 307/2009 [corpo] art. 77-D n.º 3 (vigor 1900-01-01). Sanctions for offences d) to h) against authors,
coordinators, works directors or signatories of the termos de responsabilidade are communicated to their professional
order or association, when there is one. -/
def communicateToProfessionalBody (o : Offence) (bodyExists : Bool) : Bool := isDToH o && bodyExists

/-- Source: DL 307/2009 [corpo] art. 77-D n.º 4 (vigor 1900-01-01). An interdiction of activity applied to a legal person
extends to other legal persons formed by the same partners. -/
def interdictionExtendsToSamePartnersEntities (s : Accessory) (p : Person) : Bool :=
  decide (s = Accessory.professionInterdiction) && decide (p = Person.coletiva)

theorem art77D_forfeiture_no_limit (m : Nat) : accessoryDurationValid .forfeiture m = true := rfl

theorem art77D_four_year_cliff :
    accessoryDurationValid .professionInterdiction 48 = true ∧
    accessoryDurationValid .professionInterdiction 49 = false ∧
    accessoryDurationValid .subsidyDeprivation 49 = false := by decide

/-! ## Art. 78: áreas críticas de recuperação e reconversão urbanística -/

/-- Source: DL 307/2009 [corpo] art. 78 n.º 4 (vigor 1900-01-01). Conversion must occur within two years of the entry into
force of this decree-law (art. 84). -/
def conversionDeadline : Date := addYears (entryIntoForce publicationDate) 2

/-- Whether a conversion approved at `conv` was made in time and already happened by `today`. -/
def converted (conv : Option Date) (today : Date) : Bool :=
  match conv with
  | some d => decide (d ≤ conversionDeadline) && decide (d ≤ today)
  | none => false

/-- Source: DL 307/2009 [corpo] art. 78 n.º 5 (vigor 1900-01-01). The classification decrees under DL 794/76 lapse if the
conversion was not approved in time. -/
def classificationDecreeLapsed (conv : Option Date) (today : Date) : Bool :=
  let inTime := match conv with
    | some d => decide (d ≤ conversionDeadline)
    | none => false
  !inTime && decide (conversionDeadline < today)

/-- Source: DL 307/2009 [corpo] art. 78 n.º 7 (vigor 1900-01-01). Until the conversion or the lapse of the decrees, the
regime of DL 794/76 applies in the area. -/
def dl794Applies (conv : Option Date) (today : Date) : Bool :=
  !converted conv today && !classificationDecreeLapsed conv today

/-- Source: DL 307/2009 [corpo] art. 78 n.º 6 (vigor 1900-01-01). Rights to tax or other benefits already acquired are not
prejudiced by the lapse. -/
def acquiredBenefitsPrejudiced (_acquired : Bool) : Bool := false

/-- The deadline computed from art. 84 and art. 78 n.º 4. -/
theorem art78_deadline_value : conversionDeadline = ⟨2011, 12, 22⟩ := by decide

/-- After the deadline, DL 794/76 never applies any more: the area has been converted in time or the decree lapsed. -/
theorem art78_dl794_ends (conv : Option Date) (today : Date) (h : conversionDeadline < today) :
    dl794Applies conv today = false := by
  cases conv with
  | none => simp [dl794Applies, classificationDecreeLapsed, h]
  | some d =>
    by_cases hd : d ≤ conversionDeadline
    · have h1 : d.key ≤ conversionDeadline.key := hd
      have h2 : conversionDeadline.key < today.key := h
      have : d ≤ today := show d.key ≤ today.key by omega
      simp [dl794Applies, converted, hd, this]
    · simp [dl794Applies, classificationDecreeLapsed, hd, h]

/-! ## Art. 79: SRUs created under DL 104/2004 -/

/-- Corporate regime of an SRU (n.º 2). -/
inductive CorporateRegime where
  | local_
  | state
  deriving DecidableEq, Repr

/-- Source: DL 307/2009 [corpo] art. 79 n.º 2 (vigor 2017-07-28). Percent of the share capital held by the municipality and
by the State. -/
structure CapitalHolding where
  municipality : Nat
  state : Nat

/-- Source: DL 307/2009 [corpo] art. 79 n.º 2 (vigor 2017-07-28). The SRU follows the local business-sector regime if the
municipality holds the majority (more than 50 %) of the capital, the State's regime if the State does, and neither is
fixed otherwise. -/
def sruRegime (c : CapitalHolding) : Option CorporateRegime :=
  if 50 < c.municipality then some .local_
  else if 50 < c.state then some .state
  else none

/-- Source: DL 307/2009 [corpo] art. 79 n.º 3 (vigor 2017-07-28). Arts. 20 n.ºs 1 e 2 and 32 of Lei 50/2012 do not apply
to SRUs that keep their corporate object and join the local sector because of a change in public holdings. -/
def lei50ArticlesDisapplied (keepsCorporateObject joinsLocalSectorByChangeInHoldings : Bool) : Bool :=
  keepsCorporateObject && joinsLocalSectorByChangeInHoldings

/-- Source: DL 307/2009 [corpo] art. 79 n.º 5 b) (vigor 2017-07-28). Powers of art. 54 n.º 1 (a: obrigação de reabilitar e
obras coercivas, b: empreitada única, c: demolição, d: preferência, e: arrendamento forçado, f: servidões, g: expropriação,
h: venda forçada, i: reestruturação da propriedade) with which an SRU is deemed invested: a), c), d), e) over the whole
zone; b), f) to i) only in the units with approved strategic documents. -/
def sruInvestedPowers (unitHasApprovedStrategicDocuments : Bool) : List Char :=
  ['a', 'c', 'd', 'e'] ++ (if unitHasApprovedStrategicDocuments then ['b', 'f', 'g', 'h', 'i'] else [])

/-- Source: DL 307/2009 [corpo] art. 79 n.º 5 b) (vigor 2017-07-28). The SRU is also invested in the powers of art. 44
n.º 1 for the whole intervention zone, whatever the units. -/
def sruHasArt44Powers : Bool := true

/-- Source: DL 307/2009 [corpo] art. 79 n.º 6 (vigor 2017-07-28). Five years from the entry into force to approve the ERU
or PERU of the zones. -/
def sruZoneDeadline : Date := addYears (entryIntoForce publicationDate) 5

/-- Which paragraph of art. 79 fixes a deadline, and its last day: only n.º 6. -/
def art79DeadlineOfParagraph (n : Nat) : Option Date :=
  if n = 6 then some sruZoneDeadline else none

/-- How the cross-references of n.º 6 and n.º 8 are read. -/
inductive Reading where
  /-- As printed: n.º 6 to "zonas ... referidas no n.º 3"; n.º 8 to the prazo "do n.º 5". -/
  | literal
  /-- As the structure suggests: zones of n.º 4, deadline of n.º 6. -/
  | intended
  deriving DecidableEq, Repr

/-- Source: DL 307/2009 [corpo] art. 79 n.º 8 (vigor 2017-07-28). A zone not the object of the decision within the deadline
ceases to follow the regime. The deadline is taken from the paragraph n.º 8 cites (5 literally, 6 as intended). -/
def zoneLosesRegime (r : Reading) (decided : Option Date) (today : Date) : Bool :=
  let cited := match r with
    | .literal => 5
    | .intended => 6
  match art79DeadlineOfParagraph cited with
  | some limit => emFalta limit today decided
  | none => false

/-- Source: DL 307/2009 [corpo] art. 79 n.º 6 (vigor 2017-07-28). The duty to approve the strategy for the zones: owed for
the zones of n.º 4 (intended) or only for those SRUs of n.º 3 (literal, "referidas no n.º 3"). -/
def zoneUnderApprovalDuty (r : Reading) (zoneOfAnySru keepsObjectAndJoinedLocalSector : Bool) : Bool :=
  match r with
  | .literal => zoneOfAnySru && lei50ArticlesDisapplied keepsObjectAndJoinedLocalSector true
  | .intended => zoneOfAnySru

/-- Read literally, the deadline of n.º 5 does not exist, so n.º 8 makes no zone lose the regime in
this model, however late. This is the effect of the citation as printed, not a reading proposed. -/
theorem art79_n8_literal_never_triggers (decided : Option Date) (today : Date) :
    zoneLosesRegime .literal decided today = false := by
  simp [zoneLosesRegime, art79DeadlineOfParagraph]

/-- Read as intended, the zone loses the regime when it was not decided by 22 December 2014. A later
decision does not save it. -/
theorem art79_n8_intended :
    zoneLosesRegime .intended none ⟨2014, 12, 22⟩ = false ∧
    zoneLosesRegime .intended none ⟨2015, 1, 10⟩ = true ∧
    zoneLosesRegime .intended (some ⟨2014, 12, 22⟩) ⟨2017, 7, 1⟩ = false ∧
    zoneLosesRegime .intended (some ⟨2017, 6, 1⟩) ⟨2017, 7, 1⟩ = true := by
  decide

/-- Read literally, n.º 6 leaves out the zone of an SRU that does not meet the conditions of
n.º 3, which the intended reading covers. This is the effect of the citation as printed, not a
reading proposed. -/
theorem art79_n6_literal_narrower :
    zoneUnderApprovalDuty .literal true false = false ∧ zoneUnderApprovalDuty .intended true false = true := by decide

theorem art79_n5b_powers_cover_all_with_documents :
    (sruInvestedPowers true).length = 9 ∧ sruInvestedPowers false = ['a', 'c', 'd', 'e'] := by decide

/-- No power is listed twice. -/
theorem art79_n5b_no_duplicates : (sruInvestedPowers true).eraseDups = sruInvestedPowers true := by decide

/-- The deadline of n.º 6 computed from art. 84. -/
theorem art79_deadline_value : sruZoneDeadline = ⟨2014, 12, 22⟩ := by decide

/-- With neither the municipality nor the State above 50 %, no regime is fixed by n.º 2. -/
theorem art79_n2_gap_example : sruRegime ⟨30, 30⟩ = none := by decide

/-- The two majorities cannot both hold when the holdings are at most 100 %. -/
theorem art79_n2_exclusive (c : CapitalHolding) (h : c.municipality + c.state ≤ 100) :
    ¬ (50 < c.municipality ∧ 50 < c.state) := by omega

end Law.Acts.DL_307_2009.P001
