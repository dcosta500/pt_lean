import Law.Prazos.Auxiliares

/-!
# DL 61/2013 (administrative cooperation in tax matters, DAC): spontaneous exchange, presence of officials, simultaneous
# controls, joint audits, feedback, use of information, data protection, exchange deadlines, annex II due diligence
(arts. 7, 8, 9, 9-A, 11, 12, 16, 20; annex II arts. 6 and 7)

## Articles formalized
* art. 7 (spontaneous exchange: the five circumstances, one month to transmit, 7 days to acknowledge receipt)
* art. 8 n.os 2, 3 (60 days to accept / reject with reasons a request for presence of foreign officials; copies of documents)
* art. 9 n.º 3 (60 days to accept / refuse with reasons a proposal for a simultaneous control)
* art. 9-A n.os 2, 11 (60 days to answer a joint-audit request, rejection only for justified reasons; 60 days to notify the
  audited person of the result)
* art. 11 n.os 3, 4 (feedback: 3 months after the result is known; yearly results of automatic exchange)
* art. 12 (permitted uses of received information, authorisation, lists, art. 215 TFEU, third-State sharing and the 15-day
  objection, country-by-country report limits)
* art. 16 n.os 3, 5, 7, 8, 9 (data-subject information and exemptions; retention minimum of 5 years, AT maximum of 12 years)
* art. 20 (entry into force and coverage of the periods, reporting and exchange deadlines)
* annex II art. 6 (lower-value accounts: current address, inactive accounts, electronic search indicia, treatment as resident,
  undocumented accounts, exceptions) and art. 7 (31 December 2017)

## Modelling choices and readings
* A period of `n` days from a trigger ends on `trigger + n` days; a period of `k` months ends on the
  corresponding day of the target month, or on its last one (one month from 31 January 2025 ends on
  28 February 2025). The decree says "dias úteis" when it wants them (art. 5 n.º 7), so these
  periods are continuous (Código Civil art. 279; Lei Geral Tributária art. 57 n.º 3). A deadline is
  met when the act is done on or before the end.
* Periods of the authority towards another State or towards the audited person (arts. 7, 8, 9, 9-A,
  11, 12 and the exchanges of art. 20): an end on a Sunday or holiday passes to the next working day
  (Código Civil art. 279 e), `Law.Prazos.passaFim`), and a Saturday does not move it. The other
  reading, for the periods between States of Directive 2011/16/EU, is that of Regulation (EEC,
  Euratom) No 1182/71, which passes the end from a Saturday too; the decree does not refer to it.
  For the notification of art. 9-A n.º 11, the Código de Procedimento e de Processo Tributário
  art. 20 n.º 1 would also pass it from a Saturday.
* Reports to the Autoridade Tributária e Aduaneira (AT) by financial institutions (art. 20 n.º 3 a)
  and platform operators (n.º 8): the end also passes from a Saturday, when the services are closed
  (Código de Procedimento e de Processo Tributário art. 20 n.º 1, `Law.Prazos.passaFimDiaUtil`).
* Art. 12 n.º 11: the 15 days are counted as 15 days. Código Civil art. 279 d) would read "quinze
  dias" as two weeks.
* Annex II art. 7: the end of the review (31 December 2017, a Sunday) does not pass: it is internal
  work that must be ready on that date, and not an act towards another. The other reading passes it
  to the next working day. The retention periods of art. 16 are durations and do not pass either.
* Art. 7 n.º 1: obligation = (information is "previsivelmente relevante" for the other State's legislation on the taxes of
  art. 2 [Bool inputs]) and at least one of the circumstances a) to e). Without any circumstance there is no obligation
  (n.º 2 only allows it). Art. 7 n.º 4 "se possível por via eletrónica" does not condition the 7-day deadline.
* Art. 8 n.º 2, 9 n.º 3, 9-A n.º 2: the answer is valid if given within 60 days and is either an acceptance or a rejection
  with reasons (Bool input `reasoned`; art. 9-A: "motivos justificados").
* Art. 12: the purposes of n.os 2 to 4 are always allowed; the country-by-country purposes of n.º 15 apply only to such
  information (n.º 15 a is allowed; n.º 15 b "se adequado" is a Bool input). Any other purpose needs, "nas situações previstas no
  direito nacional" (Bool input), the authorisation of the sending State (n.º 5), unless the purpose is on the list the sending
  State communicated (n.º 8) or is an art. 215 TFEU purpose and the user is the AT (n.º 9). Third-State sharing (n.os 10, 11) is
  modelled as: prior notice given and no objection within 15 days of receipt of the notice; the statute does not say whether the
  sharing may happen before those 15 days have run.
* Art. 16 n.º 7, 9: "nunca inferior a cinco anos" from the end of the year / from receipt: the earliest date on which the data
  may be deleted is the day after the end of that 5-year period. Art. 16 n.º 8: the maximum starts when the AT receives or
  transmits the data (the statute names no start; the caller supplies it); the suspension under art. 46 LGT is an input in days.
* Art. 16 n.º 5: "ou" between a) and b) is read as an alternative.
* Art. 20 n.º 3 a): periods starting in 2016 report by 31 July 2017; periods starting 2017 to 2021
  by 31 July of the next year; later periods by 31 May of the next year (`institutionReportingDate`,
  before any passing). Periods before 2016 have no deadline in that paragraph. Art. 20 n.os 4, 5:
  "último dia do exercício fiscal" plus 15 (first report: 18) months. Art. 20 n.º 11, 13: the
  filing deadline of the top-up tax information return (art. 46 RIMG) is not in this batch and is an
  input, given as the last day already passed; n.º 13 is modelled as a window with a lower and an
  upper bound.
* Art. 20 n.os 4 to 7, 9 and 10 are periods of the AT towards the other States, as art. 6 n.os 17,
  22 and 27 show: the AT sends on what the group, the platform operators and the crypto-asset
  service providers report to it.
* Annex II art. 6 n.º 7 d) "exceto para uma conta de depósito" is read as the type of the account
  under review (n.º 11 a): "contas financeiras que não são contas de depósito"). The other reading
  is the account that receives the order.
* Annex II art. 6 is modelled per Member State for the indicia of n.º 7 (the account holder is treated as resident of each State
  for which an indicium is found). In n.º 11 the exemption applies when every indicium present is covered by its own exception
  (a: all of address, phone, standing order, with self-certification AND documents; b: power of attorney, with self-certification OR
  documents); indicium a) of n.º 7 has no exception. Art. 6 n.º 4 "alguma das seguintes condições" is read literally (any one
  suffices) in `isInactiveAny`; the conjunctive reading is `isInactiveAll`.

## Findings
* `Annex2.inactive_conflict_with_n6` (depends on the reading): annex II art. 6 n.º 4 makes an
  account inactive when it meets "alguma das seguintes condições". An account on which the holder
  made a transaction yesterday, but never communicated with the institution in six years, meets b),
  although n.º 6 a) says that an account ceases to be inactive when the holder initiates a
  transaction. The conflict needs n.º 4 b) to apply again at once. It disappears if n.º 6 is the
  rule on how inactivity ends and prevails (`Annex2.no_conflict_if_n6_prevails`), or if a
  transaction counts as a communication under b) (n.º 6 lists them separately). The conjunctive
  reading (`isInactiveAll`) also avoids it, but goes against "alguma".
* Condition noted (not a finding): art. 20 n.º 13 (`Art20.first_window_empty_before`): "o mais
  tardar até seis meses após o decurso do prazo ... mas não antes de 1 de dezembro de 2026": for any
  filing deadline before 1 June 2026 the upper bound is before the lower bound, so no date satisfies
  both. Which filing deadline applies is art. 46 RIMG, outside this batch, so whether this occurs
  depends on that article; it is therefore not claimed as a defect.

## Left out
Art. 8 n.os 1, 4, 5, 6 (powers and status of officials); art. 9 n.os 1, 2, 4; art. 9-A n.os 1, 3 to 10 (coordination, rights,
evidence, final report); art. 11 n.os 1, 2; art. 12 n.os 1, 7, 12, 13, 14, 17; art. 16 n.os 1, 2, 4, 6; art. 20 n.º 1 and the
facts that trigger the reporting duties themselves (art. 6, outside this batch); annex II art. 6 n.os 2 a)-e) are encoded as
Bool evidence fields, not as free-text definitions.
-/

namespace Law.Acts.DL_61_2013.P004

open Law
open Law.Prazos (addMonths passaFim passaFimDiaUtil)

/-- `act` is on or before the end of a `n`-day period counted from `trigger`; an end on a Sunday or
holiday passes to the next working day. -/
def withinDays (trigger act : Date) (n : Nat) : Bool :=
  decide (act ≤ passaFim (trigger.addDays n))

/-- The same for a `k`-month period. -/
def withinMonths (trigger act : Date) (k : Nat) : Bool :=
  decide (act ≤ passaFim (addMonths trigger k))

/-! ## Art. 7: spontaneous exchange -/

namespace Art7

/-- The facts of art. 7 n.º 1. -/
structure Facts where
  /-- "previsivelmente relevantes para a aplicação e execução da legislação dos Estados-Membros" -/
  relevantForOtherState : Bool
  /-- the taxes are those "referidos no artigo 2.º" -/
  coveredTax : Bool
  /-- a) razões para suspeitar de perda de receita fiscal no outro Estado-Membro -/
  taxLossSuspected : Bool
  /-- b) redução ou isenção em Portugal que pode implicar agravamento ou sujeição a imposto no outro Estado -/
  reliefHereBurdenThere : Bool
  /-- c) operações entre sujeitos passivos residentes em Portugal e noutro Estado-Membro com interposição de entidades de outros países -/
  conduitTransactions : Bool
  /-- d) razões para presumir diminuição do imposto por transferências fictícias de lucros num grupo -/
  fictitiousProfitShifting : Bool
  /-- e) na sequência de informação do outro Estado-Membro, são obtidas informações úteis à determinação do imposto desse Estado -/
  followUpOnReceivedInformation : Bool

/-- One of the circumstances a) to e) of n.º 1 holds. -/
def anyCircumstance (f : Facts) : Bool :=
  f.taxLossSuspected || f.reliefHereBurdenThere || f.conduitTransactions || f.fictitiousProfitShifting ||
    f.followUpOnReceivedInformation

/-- Source: DL 61/2013 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The national authority must transmit, without request, relevant information when one of the circumstances a)-e) holds. -/
def mustTransmit (f : Facts) : Bool := f.relevantForOtherState && f.coveredTax && anyCircumstance f

/-- Source: DL 61/2013 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Any other useful information may be sent spontaneously (permission, never an obligation). -/
def maySendOther (usefulToOtherAuthority : Bool) : Bool := usefulToOtherAuthority

/-- Source: DL 61/2013 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The information must be transmitted within one month of the date it was obtained. -/
def transmissionOnTime (obtained sent : Date) : Bool := withinMonths obtained sent 1

/-- Source: DL 61/2013 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Acknowledgement of receipt must be sent within seven days of receipt. -/
def acknowledgementOnTime (received acknowledged : Date) : Bool := withinDays received acknowledged 7

/-- The obligation of n.º 1 needs at least one circumstance. -/
theorem mustTransmit_needs_circumstance (f : Facts) (h : mustTransmit f = true) :
    anyCircumstance f = true := by
  unfold mustTransmit at h
  simp at h
  simp [h]

/-- With no circumstance a)-e), there is no obligation, whatever the relevance. -/
theorem no_circumstance_no_obligation (f : Facts) (h : anyCircumstance f = false) :
    mustTransmit f = false := by
  unfold mustTransmit; simp [h]

/-- Month clamping: information obtained on 31 January 2025 must be sent by 28 February 2025. -/
example : transmissionOnTime ⟨2025, 1, 31⟩ ⟨2025, 2, 28⟩ = true := by decide +kernel
example : transmissionOnTime ⟨2025, 1, 31⟩ ⟨2025, 3, 1⟩ = false := by decide +kernel

/-- One month from 15 February 2026 ends on Sunday, 15 March, so Monday the 16th is in time; seven
days from 1 March end on Sunday the 8th. -/
example : [16, 17].map (fun d => transmissionOnTime ⟨2026, 2, 15⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [9, 10].map (fun d => acknowledgementOnTime ⟨2026, 3, 1⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

end Art7

/-! ## Arts. 8, 9, 9-A: requests answered within 60 days -/

namespace Cooperation

/-- The answer of the national authority to a request or proposal of another Member State. -/
structure Answer where
  accepted : Bool
  /-- a rejection "devidamente fundamentada" / "motivos justificados" -/
  reasoned : Bool
  date : Date

/-- An answer is valid if it is an acceptance or a reasoned rejection given within 60 days of receipt. -/
def validAnswer (received : Date) (a : Answer) : Bool :=
  withinDays received a.date 60 && (a.accepted || a.reasoned)

/-- Source: DL 61/2013 [decreto] art. 8 n.º 2 (vigor 2023-07-27). Answer within 60 days of receipt to a request for the presence of foreign officials: acceptance or reasoned rejection. -/
def presenceRequestAnswer (received : Date) (a : Answer) : Bool := validAnswer received a

/-- Source: DL 61/2013 [decreto] art. 8 n.º 3 (vigor 2023-07-27). Copies of the documents must be given to the requesting officials when the requested information is in documentation accessible to the national officials. -/
def mustGiveCopies (infoInAccessibleDocuments : Bool) : Bool := infoInAccessibleDocuments

/-- Source: DL 61/2013 [decreto] art. 9 n.º 3 (vigor 2023-07-27). Confirmation of acceptance or reasoned refusal of a proposal for a simultaneous control within 60 days. -/
def simultaneousControlAnswer (received : Date) (a : Answer) : Bool := validAnswer received a

/-- Source: DL 61/2013 [decreto] art. 9-A n.º 2 (vigor 2023-07-27). Answer to a joint-audit request within 60 days of receipt; rejection only for justified reasons. -/
def jointAuditAnswer (received : Date) (a : Answer) : Bool := validAnswer received a

/-- Source: DL 61/2013 [decreto] art. 9-A n.º 11 (vigor 2023-07-27). The audited persons must be notified of the result, with the final report, within 60 days of the date the report is issued. -/
def auditResultNotificationOnTime (reportIssued notified : Date) : Bool := withinDays reportIssued notified 60

/-- A silent authority never answers validly: an unreasoned rejection is invalid even on day 1. -/
theorem unreasoned_rejection_invalid (received d : Date) :
    validAnswer received ⟨false, false, d⟩ = false := by
  simp [validAnswer]

/-- The last day for an answer to a request received on 2024-01-01 is 2024-03-01 (leap year, 60 days). -/
example : withinDays ⟨2024, 1, 1⟩ ⟨2024, 3, 1⟩ 60 = true := by decide +kernel
example : withinDays ⟨2024, 1, 1⟩ ⟨2024, 3, 2⟩ 60 = false := by decide +kernel

/-- Sixty days from 14 January 2026 end on Sunday, 15 March, and pass to Monday the 16th. -/
example : [16, 17].map (fun d => validAnswer ⟨2026, 1, 14⟩ ⟨true, false, ⟨2026, 3, d⟩⟩) =
      [true, false] ∧
    [16, 17].map (fun d => auditResultNotificationOnTime ⟨2026, 1, 14⟩ ⟨2026, 3, d⟩) =
      [true, false] := by
  decide +kernel

end Cooperation

/-! ## Art. 11: feedback -/

namespace Art11

/-- Source: DL 61/2013 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Feedback must be sent within three months after the result of using the received information is known (and as fast as possible). -/
def feedbackOnTime (resultKnown sent : Date) : Bool := withinMonths resultKnown sent 3

/-- Source: DL 61/2013 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Results of use of automatically exchanged information must be sent once a year: in each calendar year there is a dispatch (read as calendar year). -/
def yearlyResultsSent (dispatches : List Date) (year : Nat) : Bool := dispatches.any (fun d => d.y == year)

/-- Without any dispatch, the yearly duty is never met. -/
theorem no_dispatch_not_met (year : Nat) : yearlyResultsSent [] year = false := rfl

/-- Three months from 15 December 2025 end on Sunday, 15 March 2026. -/
example : [16, 17].map (fun d => feedbackOnTime ⟨2025, 12, 15⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

end Art11

/-! ## Art. 12: use and sharing of information -/

namespace Art12

/-- The purposes of use of received information. -/
inductive Purpose
  /-- n.º 2: taxes of art. 2, VAT, other indirect taxes, customs duties, anti-money-laundering and terrorism financing -/
  | taxLegislation
  /-- n.º 3: other taxes of art. 3 of DL 263/2012 and compulsory social-security contributions -/
  | recoveryOrSocialSecurity
  /-- n.º 4: judicial and administrative proceedings that may lead to sanctions for tax infringements -/
  | sanctionProceedings
  /-- n.º 15 a): high-risk transfer-pricing and BEPS risk assessment (country-by-country information) -/
  | cbcRiskAssessment
  /-- n.º 15 b): economic and statistical analysis (country-by-country information), "se adequado" -/
  | cbcAnalysis
  /-- any other purpose (n.º 5) -/
  | other

/-- The circumstances of a use. -/
structure Use where
  purpose : Purpose
  /-- the information was exchanged under mandatory automatic exchange of the country-by-country report -/
  informationIsCbC : Bool
  /-- "se adequado" (n.º 15 b) -/
  analysisAppropriate : Bool
  /-- n.º 8: the purpose is on the list communicated by the sending State -/
  onSendingStateList : Bool
  /-- n.º 9: the purpose is covered by an act based on art. 215 TFEU and the user is the AT -/
  art215PurposeByAT : Bool
  /-- n.º 5: "nas situações previstas no direito nacional" the other use is possible for similar purposes -/
  nationalLawAllowsOtherUse : Bool

/-- Source: DL 61/2013 [decreto] art. 12 n.os 2-4, 8, 9, 15 (vigor 2026-06-08). The use needs no authorisation: purposes of n.os 2-4, country-by-country purposes of n.º 15, the sending State's list (n.º 8) or an art. 215 TFEU purpose of the AT (n.º 9). -/
def permittedWithoutAuthorisation (u : Use) : Bool :=
  (match u.purpose with
    | .taxLegislation => true
    | .recoveryOrSocialSecurity => true
    | .sanctionProceedings => true
    | .cbcRiskAssessment => u.informationIsCbC
    | .cbcAnalysis => u.informationIsCbC && u.analysisAppropriate
    | .other => false)
  || u.onSendingStateList || u.art215PurposeByAT

/-- Source: DL 61/2013 [decreto] art. 12 n.º 5 (vigor 2026-06-08). Any use not covered above is possible only where national law allows it and with the authorisation of the sending State. -/
def mayUse (u : Use) (authorisedBySender : Bool) : Bool :=
  permittedWithoutAuthorisation u || (u.nationalLawAllowsOtherUse && authorisedBySender)

/-- Source: DL 61/2013 [decreto] art. 12 n.º 6 (vigor 2026-06-08). On request, the national authority must authorise another State to use information for other purposes whenever it could be used for similar purposes under national law. -/
def mustAuthoriseOtherState (requested similarPurposeUnderNationalLaw : Bool) : Bool :=
  requested && similarPurposeUnderNationalLaw

/-- Source: DL 61/2013 [decreto] art. 12 n.os 10, 11 (vigor 2026-06-08). Sharing with a third Member State: the origin State is notified beforehand and has 15 days from receipt of the notice to object; sharing is allowed if notified and no objection within 15 days. -/
def mayShareWithThirdState (usefulForThird notified : Bool) (noticeReceived : Date) (objection : Option Date) : Bool :=
  usefulForThird && notified &&
    (match objection with
      | none => true
      | some o => !(withinDays noticeReceived o 15))

/-- Source: DL 61/2013 [decreto] art. 12 n.os 15, 16 (vigor 2026-06-08). A transfer-pricing adjustment may not be based on country-by-country information obtained by automatic exchange. -/
def transferPricingAdjustmentAllowed (basedOnCbCInformation : Bool) : Bool := !basedOnCbCInformation

/-- Another purpose, not on the list and not art. 215, is impossible without national-law basis, even if authorised. -/
theorem other_needs_national_law (u : Use) (h : u.purpose = .other) (h1 : u.onSendingStateList = false)
    (h2 : u.art215PurposeByAT = false) (h3 : u.nationalLawAllowsOtherUse = false) (auth : Bool) :
    mayUse u auth = false := by
  simp [mayUse, permittedWithoutAuthorisation, h, h1, h2, h3]

/-- Authorisation is irrelevant for a purpose of n.os 2-4. -/
theorem core_purpose_no_authorisation (u : Use) (h : u.purpose = .taxLegislation ∨ u.purpose = .recoveryOrSocialSecurity
    ∨ u.purpose = .sanctionProceedings) : mayUse u false = true := by
  rcases h with h | h | h <;> simp [mayUse, permittedWithoutAuthorisation, h]

/-- The country-by-country purposes of n.º 15 do not extend to other information. -/
theorem cbc_purposes_need_cbc (u : Use) (h : u.purpose = .cbcRiskAssessment) (hn : u.informationIsCbC = false)
    (h1 : u.onSendingStateList = false) (h2 : u.art215PurposeByAT = false) :
    permittedWithoutAuthorisation u = false := by
  simp [permittedWithoutAuthorisation, h, hn, h1, h2]

/-- An objection filed after the end of the 15 days, passed from a Sunday or holiday, does not block
the sharing. -/
theorem late_objection_ineffective (r o : Date) (h : passaFim (r.addDays 15) < o) :
    mayShareWithThirdState true true r (some o) = true := by
  have : ¬ (o ≤ passaFim (r.addDays 15)) :=
    fun hle => absurd (Nat.lt_of_lt_of_le h hle) (Nat.lt_irrefl _)
  simp [mayShareWithThirdState, withinDays, this]

/-- Fifteen days from 28 February 2026 end on Sunday, 15 March: an objection of the 16th blocks the
sharing, and one of the 17th does not. -/
example : [16, 17].map (fun d =>
    mayShareWithThirdState true true ⟨2026, 2, 28⟩ (some ⟨2026, 3, d⟩)) = [false, true] := by
  decide +kernel

end Art12

/-! ## Art. 16: data protection -/

namespace Art16

/-- Source: DL 61/2013 [decreto] art. 16 n.os 3, 5 (vigor 2026-06-08). The reporting entity must inform each natural person before the information is sent, unless it is a financial institution and (a) prior consent was obtained under another reporting obligation of the same nature for the same account, or (b) the information was given before the first report and the account has not changed since. -/
def mustInformDataSubject (isFinancialInstitution priorConsentUnderOtherObligation alreadyInformedAndUnchanged : Bool) : Bool :=
  !(isFinancialInstitution && (priorConsentUnderOtherObligation || alreadyInformedAndUnchanged))

/-- Source: DL 61/2013 [decreto] art. 16 n.º 7 (vigor 2026-06-08). Financial institutions must keep the records at least five years from the end of the year in which the procedures were performed; this is the last day of that minimum period. -/
def institutionMinimumRetentionEnd (procedureYear : Nat) : Date := ⟨procedureYear + 5, 12, 31⟩

/-- Deletion by a financial institution is allowed only after the minimum period. -/
def institutionMayDelete (procedureYear : Nat) (today : Date) : Bool := decide (institutionMinimumRetentionEnd procedureYear < today)

/-- Source: DL 61/2013 [decreto] art. 16 n.º 8 (vigor 2026-06-08). The AT may keep exchanged data no longer than 12 years (counted from `start`, the date the statute does not name), the period being suspended in the situations of art. 46 LGT (`suspendedDays`, input). -/
def atMaximumRetentionEnd (start : Date) (suspendedDays : Nat) : Date := (addMonths start 144).addDays suspendedDays

/-- The AT's retention is within the maximum. -/
def atRetentionWithinMaximum (start : Date) (suspendedDays : Nat) (keptUntil : Date) : Bool :=
  decide (keptUntil ≤ atMaximumRetentionEnd start suspendedDays)

/-- Source: DL 61/2013 [decreto] art. 16 n.º 9 (vigor 2026-06-08). The AT keeps the records of information received by automatic exchange at least five years from receipt: the last day of the minimum period. -/
def atMinimumRetentionEnd (received : Date) : Date := addMonths received 60

/-- The minimum (n.º 9) and the maximum (n.º 8, before any suspension) are compatible: for any date
the 5-year minimum ends before the 12-year maximum, so a lawful retention window exists. -/
theorem atMinimum_before_maximum (d : Date) :
    atMinimumRetentionEnd d < addMonths d 144 :=
  Law.Prazos.addMonths_lt d (by decide)

end Art16

/-! ## Art. 20: coverage periods and deadlines -/

namespace Art20

/-- The three coverage rules of n.º 2. -/
inductive Coverage
  /-- a): residents of other Member States and of non-EU jurisdictions bound to report under the Common Reporting Standard from the same date -/
  | residentsOfMemberStatesOrCommittedJurisdictions
  /-- b): the other participating jurisdictions -/
  | otherParticipatingJurisdictions
  /-- c): the information in art. 6 n.º 3 e) to h) -/
  | art6n3e_h

/-- Source: DL 61/2013 [decreto] art. 20 n.º 2 (vigor 2026-06-08). A tax period is covered by the automatic exchange of art. 6 n.os 3-5 if it starts on or after 2016-01-01 (a), 2017-01-01 (b), 2026-01-01 (c). -/
def periodCovered (c : Coverage) (periodStart : Date) : Bool :=
  match c with
  | .residentsOfMemberStatesOrCommittedJurisdictions => decide ((⟨2016, 1, 1⟩ : Date) ≤ periodStart)
  | .otherParticipatingJurisdictions => decide ((⟨2017, 1, 1⟩ : Date) ≤ periodStart)
  | .art6n3e_h => decide ((⟨2026, 1, 1⟩ : Date) ≤ periodStart)

/-- Source: DL 61/2013 [decreto] art. 20 n.º 3 a) (vigor 2026-06-08). The date written for the
institutions' report, by the calendar year in which the tax period starts: 2016 gives 2017-07-31;
2017 to 2021 give 31 July of the next year; later periods give 31 May. No date before 2016. -/
def institutionReportingDate (periodStartYear : Nat) : Option Date :=
  if periodStartYear < 2016 then none
  else if periodStartYear = 2016 then some ⟨2017, 7, 31⟩
  else if periodStartYear ≤ 2021 then some ⟨periodStartYear + 1, 7, 31⟩
  else some ⟨periodStartYear + 1, 5, 31⟩

/-- Source: DL 61/2013 [decreto] art. 20 n.º 3 a) (vigor 2026-06-08). Source: DL 433/1999 [anexo]
art. 20 n.º 1 (vigor 2021-02-27). Last day for a financial institution to report to the AT: an end
on a Saturday, Sunday or holiday passes to the next working day. -/
def institutionReportingDeadline (periodStartYear : Nat) : Option Date :=
  (institutionReportingDate periodStartYear).map passaFimDiaUtil

/-- Source: DL 61/2013 [decreto] art. 20 n.º 3 b) (vigor 2026-06-08). The date written for the AT's
exchange: 2016 gives 2017-09-30; later periods give 30 September of the next year. -/
def atExchangeDate (periodStartYear : Nat) : Option Date :=
  if periodStartYear < 2016 then none
  else if periodStartYear = 2016 then some ⟨2017, 9, 30⟩
  else some ⟨periodStartYear + 1, 9, 30⟩

/-- Source: DL 61/2013 [decreto] art. 20 n.º 3 b) (vigor 2026-06-08). Last day for the AT to
exchange the information with the other States: a Sunday or holiday passes to the next working
day. -/
def atExchangeDeadline (periodStartYear : Nat) : Option Date :=
  (atExchangeDate periodStartYear).map passaFim

/-- Source: DL 61/2013 [decreto] art. 20 n.os 4, 5 (vigor 2026-06-08). Last day for the AT to send
the country-by-country report to the other States (art. 6 n.º 17): 15 months after the last day of
the group's fiscal year, 18 for the first report (fiscal year starting on or after 2016-01-01). -/
def cbcReportDeadline (fiscalYearLastDay : Date) (isFirstReport : Bool) : Date :=
  passaFim (addMonths fiscalYearLastDay (if isFirstReport then 18 else 15))

/-- Source: DL 61/2013 [decreto] art. 20 n.os 6, 7 (vigor 2026-06-08). Last day for the AT to send
the platform information to the other States (art. 6 n.os 22 to 24): two months after the end of
the reporting period, for periods starting on or after 2023-01-01. -/
def platformReportDeadline (periodEnd : Date) : Date := passaFim (addMonths periodEnd 2)

/-- First reporting period of the platform regime (n.º 7). -/
def platformPeriodCovered (periodStart : Date) : Bool := decide ((⟨2023, 1, 1⟩ : Date) ≤ periodStart)

/-- Source: DL 61/2013 [decreto] art. 20 n.º 8 (vigor 2026-06-08). Source: DL 433/1999 [anexo]
art. 20 n.º 1 (vigor 2021-02-27). Last day for a platform operator to report to the AT on a seller
identified in a calendar year: 31 January of the next one, passed from a Saturday, Sunday or
holiday. -/
def platformSellerInfoDeadline (identificationYear : Nat) : Date :=
  passaFimDiaUtil ⟨identificationYear + 1, 1, 31⟩

/-- Source: DL 61/2013 [decreto] art. 20 n.os 9, 10 (vigor 2026-06-08). Last day for the AT to send
the crypto-asset information to the other States (art. 6 n.º 27): nine months after the end of the
calendar year, the first being 2026. -/
def cryptoReportDeadline (year : Nat) : Date := passaFim (addMonths ⟨year, 12, 31⟩ 9)

/-- First calendar year of the crypto-asset regime (n.º 10). -/
def cryptoYearCovered (year : Nat) : Bool := decide (2026 ≤ year)

/-- Source: DL 61/2013 [decreto] art. 20 n.º 11 (vigor 2026-06-08). The AT communicates the top-up
tax information return three months after the filing deadline when the return was filed on time,
and three months after the filing date when it was filed late. -/
def topUpCommunicationDeadline (filingDeadline filed : Date) : Date :=
  passaFim (addMonths (if filed ≤ filingDeadline then filingDeadline else filed) 3)

/-- Source: DL 61/2013 [decreto] art. 20 n.º 12 (vigor 2026-06-08). The top-up tax rules (art. 6 n.os 33, 34) apply to reporting fiscal years starting after 2023-12-31. -/
def topUpApplies (fiscalYearStart : Date) : Bool := decide ((⟨2023, 12, 31⟩ : Date) < fiscalYearStart)

/-- Source: DL 61/2013 [decreto] art. 20 n.º 13 (vigor 2026-06-08). First exchange of the top-up
information: at the latest six months after the filing deadline, but not before 2026-12-01. -/
def firstTopUpExchangeOk (filingDeadline exchanged : Date) : Bool :=
  decide ((⟨2026, 12, 1⟩ : Date) ≤ exchanged) &&
    decide (exchanged ≤ passaFim (addMonths filingDeadline 6))

/-- The reports to the AT pass from a Saturday too: periods starting in 2021, 2025 and 2024. The
exchange of the 2017 periods passes from a Sunday, and that of 2022 stays on a Saturday. -/
example : [2021, 2025, 2024].map institutionReportingDeadline =
      [some ⟨2022, 8, 1⟩, some ⟨2026, 6, 1⟩, some ⟨2025, 6, 2⟩] ∧
    [2017, 2022].map atExchangeDeadline = [some ⟨2018, 10, 1⟩, some ⟨2023, 9, 30⟩] := by
  decide +kernel

/-- The other ends of art. 20 that fall on a Saturday or a Sunday. -/
example : cbcReportDeadline ⟨2022, 12, 31⟩ false = ⟨2024, 4, 1⟩ ∧
    platformReportDeadline ⟨2026, 12, 31⟩ = ⟨2027, 3, 1⟩ ∧
    [2026, 2025].map platformSellerInfoDeadline = [⟨2027, 2, 1⟩, ⟨2026, 2, 2⟩] ∧
    cryptoReportDeadline 2028 = ⟨2029, 10, 1⟩ ∧
    topUpCommunicationDeadline ⟨2026, 6, 30⟩ ⟨2026, 8, 15⟩ = ⟨2026, 11, 16⟩ ∧
    [1, 2].map (fun d => firstTopUpExchangeOk ⟨2026, 7, 31⟩ ⟨2027, 2, d⟩) = [true, false] := by
  decide +kernel

/-- The date written for the AT's exchange never precedes that of the institutions' report. -/
theorem exchange_date_after_reporting_date (y : Nat) (a b : Date) (hy : 2016 ≤ y)
    (ha : institutionReportingDate y = some a) (hb : atExchangeDate y = some b) : a ≤ b := by
  show Date.key a ≤ Date.key b
  unfold institutionReportingDate at ha
  unfold atExchangeDate at hb
  have h0 : ¬ y < 2016 := by omega
  by_cases h : y = 2016
  · simp [h] at ha hb
    subst ha; subst hb; decide
  · by_cases h2 : y ≤ 2021
    · simp [h0, h, h2] at ha hb
      subst ha; subst hb; simp [Date.key]
    · simp [h0, h, h2] at ha hb
      subst ha; subst hb; simp [Date.key]

/-- The passed deadlines keep that order for the periods starting from 2016 to 2035. -/
example : (List.range' 2016 20).all (fun y =>
    match institutionReportingDeadline y, atExchangeDeadline y with
    | some a, some b => decide (a ≤ b)
    | _, _ => false) = true := by
  decide +kernel

/-- The date written for the institutions falls in the year after the period starts. -/
theorem institution_date_year (y : Nat) (a : Date) (hy : 2016 ≤ y)
    (ha : institutionReportingDate y = some a) : a.y = y + 1 := by
  unfold institutionReportingDate at ha
  have h0 : ¬ y < 2016 := by omega
  by_cases h : y = 2016
  · simp [h] at ha; subst ha; simp [h]
  · by_cases h2 : y ≤ 2021
    · simp [h0, h, h2] at ha; subst ha; rfl
    · simp [h0, h, h2] at ha; subst ha; rfl

/-- From periods starting in 2022 the institutions' date is two months earlier than it was for 2021
(31 May vs 31 July). -/
example : institutionReportingDate 2021 = some ⟨2022, 7, 31⟩ := by decide
example : institutionReportingDate 2022 = some ⟨2023, 5, 31⟩ := by decide

/-- Every date from July to November 2026, passed, is still before 1 December. -/
theorem passaFim_before_december_2026 :
    ∀ m ∈ List.range' 7 5, ∀ d ∈ List.range (Date.daysInMonth 2026 m + 1),
      passaFim ⟨2026, m, d⟩ < ⟨2026, 12, 1⟩ := by
  decide +kernel

/-- n.º 13 has an empty window when the filing deadline is before 1 June 2026: the upper bound (six
months after it) is before the lower bound (1 December 2026). Whether such a deadline occurs depends
on art. 46 RIMG (not in this batch). -/
theorem first_window_empty_before (deadline exchanged : Date)
    (hd : deadline.y = 2026 ∧ deadline.m ≤ 5) :
    firstTopUpExchangeOk deadline exchanged = false := by
  obtain ⟨hy, hm⟩ := hd
  have hu : passaFim (addMonths deadline 6) < ⟨2026, 12, 1⟩ := by
    have h1 : (deadline.m - 1 + 6) / 12 = 0 := by omega
    have h2 : (deadline.m - 1 + 6) % 12 + 1 ∈ List.range' 7 5 := by
      rw [List.mem_range'_1]
      omega
    simp only [addMonths, h1, hy, Nat.add_zero]
    exact passaFim_before_december_2026 _ h2 _
      (List.mem_range.mpr (Nat.lt_succ_of_le (Nat.min_le_right _ _)))
  rw [Bool.eq_false_iff]
  intro h
  simp only [firstTopUpExchangeOk, Bool.and_eq_true, decide_eq_true_eq] at h
  have h3 : Date.key ⟨2026, 12, 1⟩ ≤ Date.key exchanged := h.1
  have h4 : Date.key exchanged ≤ Date.key (passaFim (addMonths deadline 6)) := h.2
  have h5 : Date.key (passaFim (addMonths deadline 6)) < Date.key ⟨2026, 12, 1⟩ := hu
  omega

end Art20

/-! ## Annex II art. 6: lower-value accounts -/

namespace Annex2

/-- A residence address on record for an individual account holder (n.º 2). -/
structure AddressRecord where
  /-- b): it is the most recent residence address recorded -/
  mostRecent : Bool
  /-- b): it was used for mailing and the mail was returned as undeliverable -/
  mailReturnedUndeliverable : Bool
  /-- b): the return was due to an error -/
  returnDueToError : Bool
  /-- a): the address is a post-office box (or the like) -/
  isPoBox : Bool
  /-- a): the box is part of an address accompanied by a street name, building/apartment number or rural road identifying the residence precisely -/
  poBoxPreciselyIdentifies : Bool
  /-- n.º 3, 4, 5, 6: the account is inactive -/
  accountInactive : Bool

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 2 a) (vigor 2017-08-25). A post-office box counts as residence address only if part of a precise address (street, building or apartment number, or rural road). -/
def acceptableAddressForm (a : AddressRecord) : Bool := !a.isPoBox || a.poBoxPreciselyIdentifies

/-- Source: DL 61/2013 [anexo2] art. 6 n.os 2 b), 3 (vigor 2017-08-25). The address is "current" if it is the most recent one, unless it was used for mail that was returned undeliverable (not by error); for an inactive account it is current during the inactivity. -/
def isCurrent (a : AddressRecord) : Bool :=
  a.accountInactive || (a.mostRecent && !(a.mailReturnedUndeliverable && !a.returnDueToError))

/-- Evidence for the address (n.º 2 c, d, e). -/
structure Evidence where
  /-- c): the address is in the official documents -/
  inOfficialDocuments : Bool
  /-- c) i): the official documents carry no address and the residence address matches the issuing jurisdiction -/
  officialDocsNoAddress : Bool
  matchesIssuingJurisdiction : Bool
  /-- c) ii): recent document of a public body or utility -/
  recentPublicOrUtilityDocument : Bool
  /-- c) iii): dated and signed declaration, institution having been required to obtain it -/
  sworn : Bool
  swornWasRequired : Bool
  /-- d): no documents analysed at registration because AML/KYC did not require it, and the address is in the same jurisdiction as (i) the latest documentation of the kind of c) ii)-iii) and (ii) the address reported under other tax reporting obligations -/
  noDocsBecauseNotRequired : Bool
  sameJurisdictionAsLatestDocs : Bool
  sameJurisdictionAsOtherReporting : Bool
  /-- e): cash-value insurance contract without such analysis, before a change of circumstances or the payment/maturity -/
  cashValueInsurance : Bool
  beforeChangeOfCircumstancesOrPayment : Bool

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 2 c), d), e) (vigor 2017-08-25). The address is based on supporting documents (c), or taken from the records in the cases of d) and e). -/
def basedOnDocuments (e : Evidence) : Bool :=
  e.inOfficialDocuments
  || (e.officialDocsNoAddress && (e.matchesIssuingJurisdiction || e.recentPublicOrUtilityDocument || (e.sworn && e.swornWasRequired)))
  || (e.noDocsBecauseNotRequired && e.sameJurisdictionAsLatestDocs && e.sameJurisdictionAsOtherReporting)
  || (e.cashValueInsurance && e.noDocsBecauseNotRequired && e.beforeChangeOfCircumstancesOrPayment)

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 1 (vigor 2017-08-25). When the institution holds a current residence address based on supporting documents it may treat the holder as resident of the State where it lies. -/
def mayTreatAsResidentOfAddressState (a : AddressRecord) (e : Evidence) : Bool :=
  acceptableAddressForm a && isCurrent a && basedOnDocuments e

/-- The account facts of n.º 4. -/
structure AccountActivity where
  /-- the account is an annuity contract ("contrato de renda"): never inactive under n.º 4 -/
  annuityContract : Bool
  /-- a): the holder has not initiated a transaction on this or any other account at the institution in the last three years -/
  noTransactionThreeYears : Bool
  /-- b): the holder has not communicated about this or any other account in the last six years -/
  noHolderCommunicationSixYears : Bool
  /-- c) (cash-value insurance only): the institution has not communicated with the holder about it in the last six years -/
  cashValueInsurance : Bool
  noInstitutionCommunicationSixYears : Bool

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 4 (vigor 2017-08-25). Literal reading ("alguma das seguintes condições"): the account is inactive if any one of a), b), c) holds and it is not an annuity contract. -/
def isInactiveAny (a : AccountActivity) : Bool :=
  !a.annuityContract &&
    (a.noTransactionThreeYears || a.noHolderCommunicationSixYears ||
      (a.cashValueInsurance && a.noInstitutionCommunicationSixYears))

/-- The conjunctive reading: all applicable conditions hold (c) applies only to cash-value insurance). Not the statute's text; defined to compare. -/
def isInactiveAll (a : AccountActivity) : Bool :=
  !a.annuityContract && a.noTransactionThreeYears && a.noHolderCommunicationSixYears &&
    (!a.cashValueInsurance || a.noInstitutionCommunicationSixYears)

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 6 (vigor 2017-08-25). The account ceases to be inactive when the holder initiates a transaction or communicates (or under the institution's own rules, c). -/
def inactivityEnds (holderTransacted holderCommunicated ceasesUnderInstitutionRules : Bool) : Bool :=
  holderTransacted || holderCommunicated || ceasesUnderInstitutionRules

/-- The conjunctive reading is strictly narrower than the literal one. -/
theorem inactiveAll_implies_any (a : AccountActivity) (h : isInactiveAll a = true) : isInactiveAny a = true := by
  simp [isInactiveAll, isInactiveAny] at h ⊢
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  simp [h1, h2]

/-- Finding (depends on the reading): on the literal reading, an account where the holder transacted
yesterday (so n.º 6 a) says it is no longer inactive) but never communicated for six years is
inactive by n.º 4 b); on the conjunctive reading it is not. -/
theorem inactive_conflict_with_n6 :
    ∃ a : AccountActivity, isInactiveAny a = true ∧ isInactiveAll a = false ∧
      inactivityEnds true false false = true :=
  ⟨⟨false, false, true, false, false⟩, by decide, by decide, by decide⟩

/-- Source: DL 61/2013 [anexo2] art. 6 n.os 4 e 6 (vigor 2017-08-25). The reading in which n.º 6
prevails: an account that meets n.º 4 is not inactive once a fact of n.º 6 has happened. `ended` has
no date: it stands for a fact that still counts, not for one that bars inactivity for ever. -/
def isInactiveUnlessEnded (a : AccountActivity) (ended : Bool) : Bool := isInactiveAny a && !ended

/-- In that reading the transaction of n.º 6 a) is enough, and there is no conflict. This holds by
construction of `isInactiveUnlessEnded`: it shows the reading and does not support it. -/
theorem no_conflict_if_n6_prevails (a : AccountActivity) (communicated ceasesUnderRules : Bool) :
    isInactiveUnlessEnded a (inactivityEnds true communicated ceasesUnderRules) = false := by
  simp [isInactiveUnlessEnded, inactivityEnds]

/-- Indicia of n.º 7, for one Member State. -/
structure Indicia where
  /-- a) holder identified as resident of that State -/
  residentOfState : Bool
  /-- b) current postal or residence address (including P.O. box) there -/
  addressInState : Bool
  /-- c) one or more phone numbers there and none in Portugal -/
  phoneInStateNoneNational : Bool
  /-- d) standing transfer orders, of an account that is not a deposit account, to an account held
  there -/
  standingOrderToState : Bool
  /-- e) valid power of attorney or signing authority granted to a person with an address there -/
  powerOfAttorneyInState : Bool
  /-- f) "posta restante" or "ao cuidado de" address there, with no other address on record -/
  holdMailOnly : Bool

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 7 (vigor 2017-08-25). Without a current documented address, the institution must search the electronic data for these indicia; the search is required exactly then. -/
def electronicSearchRequired (usesCurrentDocumentedAddress : Bool) : Bool := !usesCurrentDocumentedAddress

/-- Indicia a) to e). -/
def hasIndiciumAtoE (i : Indicia) : Bool :=
  i.residentOfState || i.addressInState || i.phoneInStateNoneNational || i.standingOrderToState || i.powerOfAttorneyInState

/-- Evidence the institution holds for the exceptions of n.º 11. -/
structure Exemption where
  /-- self-certification not naming that State -/
  selfCertificationExcludesState : Bool
  /-- documents proving the holder is not reportable -/
  documentsProveNotReportable : Bool

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 11 (vigor 2017-08-25). No duty to treat the holder as resident of the State when the indicia present are covered: address/phone/standing order need self-certification and documents (a), power of attorney needs self-certification or documents (b); indicium a) of n.º 7 has no exception. -/
def exemptByN11 (i : Indicia) (e : Exemption) : Bool :=
  !i.residentOfState &&
    (i.addressInState || i.phoneInStateNoneNational || i.standingOrderToState || i.powerOfAttorneyInState) &&
    (!(i.addressInState || i.phoneInStateNoneNational || i.standingOrderToState)
      || (e.selfCertificationExcludesState && e.documentsProveNotReportable)) &&
    (!i.powerOfAttorneyInState || e.selfCertificationExcludesState || e.documentsProveNotReportable)

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 8 b) (vigor 2017-08-25). Any of the indicia a)-e) for a State obliges treating the holder as resident of that State, unless the institution applies n.º 11 and the exception holds. -/
def mustTreatAsResident (i : Indicia) (appliesN11 : Bool) (e : Exemption) : Bool :=
  hasIndiciumAtoE i && !(appliesN11 && exemptByN11 i e)

/-- Source: DL 61/2013 [anexo2] art. 6 n.º 8 a) (vigor 2017-08-25). With no indicium found, no further action is required until a change of circumstances (or the account becoming high-value). -/
def noFurtherAction (i : Indicia) : Bool := !(hasIndiciumAtoE i || i.holdMailOnly)

/-- Outcome when only the "posta restante" indicium is found. -/
inductive HoldMailOutcome
  /-- n.º 9: do the paper search or ask for self-certification or documents -/
  | seekFurtherEvidence
  /-- n.º 10: report as undocumented account -/
  | undocumented
  /-- the search or request resolved the residence -/
  | resolved

/-- Source: DL 61/2013 [anexo2] art. 6 n.os 9, 10 (vigor 2017-08-25). With only indicium f), the
account is undocumented when the paper search was done and found no indicium and the attempt to
obtain a self-certification or documents failed: n.º 10 asks for both. -/
def holdMailOutcome
    (paperSearchDone paperSearchFoundIndicium selfCertOrDocsObtained requestFailed : Bool) :
    HoldMailOutcome :=
  if paperSearchFoundIndicium || selfCertOrDocsObtained then .resolved
  else if paperSearchDone && requestFailed then .undocumented
  else .seekFurtherEvidence

/-- A failed request alone does not make the account undocumented, and neither does a paper search
alone. -/
example : holdMailOutcome false false false true = .seekFurtherEvidence ∧
    holdMailOutcome true false false false = .seekFurtherEvidence ∧
    holdMailOutcome true false false true = .undocumented :=
  ⟨rfl, rfl, rfl⟩

/-- Source: DL 61/2013 [anexo2] art. 7 (vigor 2016-10-16). The review of pre-existing lower-value accounts of individuals must be concluded by 2017-12-31. -/
def reviewOnTime (concluded : Date) : Bool := decide (concluded ≤ (⟨2017, 12, 31⟩ : Date))

/-- A power of attorney alone is never exempt without at least one of the two proofs. -/
theorem poa_alone_needs_proof (e : Exemption) (h1 : e.selfCertificationExcludesState = false)
    (h2 : e.documentsProveNotReportable = false) :
    exemptByN11 ⟨false, false, false, false, true, false⟩ e = false := by
  simp [exemptByN11, h1, h2]

/-- Indicium a) of n.º 7 can never be exempted by n.º 11, whatever the evidence. -/
theorem residentIndicium_never_exempt (i : Indicia) (h : i.residentOfState = true) (e : Exemption) :
    exemptByN11 i e = false := by
  simp [exemptByN11, h]

/-- The exception for power of attorney (b) is easier than for an address (a): with only self-certification the first holds and the second does not. -/
theorem poa_exception_weaker_than_address :
    exemptByN11 ⟨false, false, false, false, true, false⟩ ⟨true, false⟩ = true ∧
    exemptByN11 ⟨false, true, false, false, false, false⟩ ⟨true, false⟩ = false := by decide

end Annex2

end Law.Acts.DL_61_2013.P004
