import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 76-A/2006: transitional rules (art. 43, 63) and the administrative dissolution and liquidation
  procedure of Anexo III (arts. 4, 5, 8, 9, 11, 12, 15, 17, 18, 19, 20, 22, 25, 29)

## Articles formalized
* Decree: 63 (default board structure, general-meeting rules, retroactive effects, end of the transitional
  provisions).
* Anexo III, dissolution: 4 (grounds and who may apply), 5 (grounds for the conservador to act on his own),
  8, 9 (notices, deadlines of 10 and 30 days, extension to 90), 11 (decision), 12 (court challenge).
* Anexo III, liquidation: 15 (start, officious grounds), 17 (when a notice is needed), 18 (liquidators,
  who pays, term of at most one year, one extension), 19, 20, 22 (removal), 25 (closing decision), 29
  (immediate decision and registration).

## Modelling choices and readings
* Days are calendar days added to a `Date` (`Date.addDays`); no CPA or CC counting rule is applied, because
  the statute does not state one and the text says only "dias", except in the challenges of anexo
  III, arts. 12 n.º 1 and 25 n.º 3 (next point). A period "a contar da notificação" ends
  on the notification date plus its length, and an act is on time when done on or before that date.
* Anexo III art. 12 n.º 1 (and 25 n.º 3): the challenge is filed at the serviço de registo (art. 12
  n.º 2), so the end passes from a Saturday, a Sunday or a holiday, as in the registo comercial
  (Código do Registo Predial, art. 155 n.º 3, through Código do Registo Comercial, art. 115). The
  other reading: it is an act in court, and the judicial holidays also move the end.
* "Um ano" and "três meses" are calendar years and months (`addYears`, `addMonths`, day clamped to the end of
  the month). "Período superior a um ano" in art. 4 n.º 1 a) is taken as a number of days above 365 and
  "dois anos consecutivos" as a number of whole years.
* Facts the text leaves to judgment ("de facto impossível", "actividade não compreendida no objecto",
  "reduzida temporária ou ocasional", "justa causa" beyond art. 22 n.º 3, "justificando a causa") are `Bool` inputs.
* Art. 63 n.º 1: a company "que não proceda ... à alteração dos estatutos" within a year of entry into force is
  one for which no alteration dated within [entry, entry + 1 year] exists.
* Art. 63 n.º 2: "imediatamente, por sua opção" is read as applying from the entry into force if the company opts,
  and in any case from 2007-06-30.
* Art. 18 n.º 7-8 and art. 22 n.º 3 are modelled with the term in months so the one-extension rule can be
  compared with the removal rule.

## Observations (not claimed as errors)
* `destituicao22_vs_prorrogacao18`: read literally, art. 22 n.º 3 gives just cause as soon as the term ends
  without a request for extension, while art. 18 n.º 8 lets the liquidators still request it during the 10 days
  after the term. On those days the two readings differ (whether "não tiverem requerido" means "by the end of
  the term" or "by the end of the 10 days"). The second reading is the harmonious one, so it is not
  reported as a defect.
* `prazo_total_liquidacao_max_24_meses`: with the single extension of the same length, the total term is at most
  two years.

## Findings
None.

## Left out
* Art. 43: expired on 2006-12-31 (triage).
* Contents of notices that only list documents (art. 8 n.º 2 a), art. 9 n.º 1 a), c), d), n.º 6), publication
  mechanics (art. 8 n.º 4-5), the persons to be notified, and the references to the CSC and CPC (art. 8 n.º 8
  beyond the 10 days, art. 19 n.º 1, 4, art. 20 n.º 2, 5, 6, art. 12 n.º 2-4, art. 18 n.º 3 as to who the
  expert is).
-/

open Law
open Law.Prazos (passaFimNoRegisto)

namespace Law.Acts.DL_76_A_2006.P001

/-! ## Calendar helpers -/

/-- Add `n` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `n` calendar years. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- A period of `len` days that starts on the notification `notif` has not yet ended on `today`. -/
def onTime (notif today : Date) (len : Nat) : Prop := today ≤ notif.addDays len

instance (notif today : Date) (len : Nat) : Decidable (onTime notif today len) :=
  inferInstanceAs (Decidable (today ≤ notif.addDays len))

/-! ## Decree-Law art. 63 -/

/-- Board structure of a company incorporated before the decree-law entered into force. -/
inductive Structure where
  | conselhoAdminEConselhoFiscal
  | direccaoConselhoGeralROC
  | other
  deriving DecidableEq, Repr

/-- The modality of art. 278 n.º 1 of the CSC. -/
inductive Modality278 where
  | a
  | c
  deriving DecidableEq, Repr

/-- Date on which the 1-year period of art. 63 n.º 1 ends. -/
def art63n1Deadline (entry : Date) : Date := addYears entry 1

/-- Source: DL 76-A/2006 [decreto] art. 63 n.º 1 (vigor 1900-01-01). The company counts as not having altered its
statutes when no alteration is dated within one year from the entry into force. -/
def alteredInTime (entry : Date) (alteration : Option Date) : Bool :=
  match alteration with
  | none => false
  | some a => decide (entry ≤ a) && decide (a ≤ art63n1Deadline entry)

/-- Source: DL 76-A/2006 [decreto] art. 63 n.º 1 a) b) (vigor 1900-01-01). Modality imposed on a company that did
not alter its statutes in a year: a) for board + audit board, c) for direcção + conselho geral + ROC. -/
def imposedModality (entry : Date) (s : Structure) (alteration : Option Date) : Option Modality278 :=
  if alteredInTime entry alteration then none
  else match s with
    | .conselhoAdminEConselhoFiscal => some .a
    | .direccaoConselhoGeralROC => some .c
    | .other => none

/-- 2007-06-30, the date from which the general-meeting rules apply compulsorily. -/
def agMandatoryFrom : Date := ⟨2007, 6, 30⟩

/-- Source: DL 76-A/2006 [decreto] art. 63 n.º 2 (vigor 1900-01-01). The new rules on notice, running of the general
meeting, information and voting (which the statutes may exclude) apply to those companies at once if they opt,
and compulsorily from 2007-06-30. -/
def agRulesApply (entry today : Date) (opted : Bool) : Prop :=
  (opted = true ∧ entry ≤ today) ∨ agMandatoryFrom ≤ today

instance (entry today : Date) (opted : Bool) : Decidable (agRulesApply entry today opted) := by
  unfold agRulesApply; infer_instance

/-- 2005-10-31, the date from which the provisions listed in art. 63 n.º 3 take effect. -/
def retroEffectsFrom : Date := ⟨2005, 10, 31⟩

/-- Source: DL 76-A/2006 [decreto] art. 63 n.º 3 (vigor 1900-01-01). The listed amendments to the Commercial
Registry Code and fee regulation produce effects from 2005-10-31. -/
def art63n3InEffect (today : Date) : Prop := retroEffectsFrom ≤ today

instance (today : Date) : Decidable (art63n3InEffect today) := inferInstanceAs (Decidable (_ ≤ _))

/-- 2006-01-01, the date from which the amendment of art. 72 n.º 2 of the Commercial Registry Code counts. -/
def art72Amendment : Date := ⟨2006, 1, 1⟩

/-- Source: DL 76-A/2006 [decreto] art. 63 n.º 4 (vigor 1900-01-01). The amendment of art. 72 n.º 2 of the Commercial
Registry Code applies to registrations requested from 2006-01-01. -/
def art72AppliesToRequest (requestDate : Date) : Prop := art72Amendment ≤ requestDate

instance (d : Date) : Decidable (art72AppliesToRequest d) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DL 76-A/2006 [decreto] art. 63 n.º 5 (vigor 1900-01-01). The transitional provisions of articles forty-three to fifty-two
stop having effect when the rules of art. 64 n.º 2 (any registry office is competent) enter into force
(`art64n2Entry`). -/
def transitionalProvisionsInForce (today art64n2Entry : Date) : Prop := today < art64n2Entry

instance (t e : Date) : Decidable (transitionalProvisionsInForce t e) := inferInstanceAs (Decidable (_ < _))

/-! ## Anexo III, art. 4: start of the dissolution procedure on request -/

/-- Who applies. -/
inductive Applicant where
  | entidadeComercial
  | membro
  | sucessor
  | credorEntidade
  | credorSocioIlimitado
  | other
  deriving DecidableEq, Repr

/-- Facts for the grounds of art. 4 n.º 1 a) to h). Durations are counted by the caller. -/
structure Grounds4 where
  /-- days with fewer partners than the legal minimum -/
  diasSociosAbaixoMinimo : Nat := 0
  /-- one partner is a public legal person or equated -/
  socioPessoaColectivaPublica : Bool := false
  objetoImpossivel : Bool := false
  /-- whole consecutive years without any activity -/
  anosSemActividade : Nat := 0
  actividadeForaDoObjeto : Bool := false
  singularSocioDeVariasUnipessoais : Bool := false
  unipessoalComSocioUnipessoal : Bool := false
  cooperativaObjetoImpossivelOuDivergente : Bool := false
  /-- days with fewer members than the legal minimum (cooperative) -/
  diasCooperativaAbaixoMinimo : Nat := 0
  reducaoCooperativaTemporariaOuOcasional : Bool := false

/-- Source: DL 76-A/2006 [anexo3] art. 4 n.º 1 a) b) c) d) e) f) g) h) (vigor 1900-01-01). Some ground a) to h) holds
(`a`: over one year, taken as more than 365 days, unless a partner is a public legal person; `c`: two consecutive
years; `h`: more than 90 days and not temporary or occasional). -/
def hasGround (g : Grounds4) : Prop :=
  (365 < g.diasSociosAbaixoMinimo ∧ g.socioPessoaColectivaPublica = false)
  ∨ g.objetoImpossivel = true
  ∨ 2 ≤ g.anosSemActividade
  ∨ g.actividadeForaDoObjeto = true
  ∨ g.singularSocioDeVariasUnipessoais = true
  ∨ g.unipessoalComSocioUnipessoal = true
  ∨ g.cooperativaObjetoImpossivelOuDivergente = true
  ∨ (90 < g.diasCooperativaAbaixoMinimo ∧ g.reducaoCooperativaTemporariaOuOcasional = false)

instance (g : Grounds4) : Decidable (hasGround g) := by unfold hasGround; infer_instance

/-- Source: DL 76-A/2006 [anexo3] art. 4 n.º 1 (vigor 1900-01-01). The listed persons may start the procedure by
a request when the law allows it (`lawPermits`) or when some ground of a) to h) holds. -/
def mayStartDissolution (a : Applicant) (lawPermits : Bool) (g : Grounds4) : Prop :=
  a ≠ .other ∧ (lawPermits = true ∨ hasGround g)

instance (a : Applicant) (l : Bool) (g : Grounds4) : Decidable (mayStartDissolution a l g) := by
  unfold mayStartDissolution; infer_instance

/-- Source: DL 76-A/2006 [anexo3] art. 4 n.º 3 n.º 4 (vigor 1900-01-01). Liquidation is administrative when the request
comes from someone other than the entity, and, when it comes from the entity, only if the entity chose it. -/
def liquidationIsAdministrative (a : Applicant) (entityChoseAdministrative : Bool) : Bool :=
  if a = .entidadeComercial then entityChoseAdministrative else true

/-- Source: DL 76-A/2006 [anexo3] art. 4 n.º 5 (vigor 1900-01-01). The request is rejected when the charges of the
procedure are not paid with it. -/
def requestRejected (chargesPaid : Bool) : Bool := !chargesPaid

/-! ## Anexo III, art. 5: officious start -/

/-- Facts for art. 5 a) to j). -/
structure Grounds5 where
  lawProvides : Bool := false
  /-- whole consecutive years without registering the accounts -/
  anosSemPrestacaoContas : Nat := 0
  tributariaAusenciaActividade : Bool := false
  tributariaCessacaoOficiosa : Bool := false
  semAumentoCapital533 : Bool := false
  /-- years without any mandatory commercial registry act -/
  anosSemActosRegisto : Nat := 0
  cooperativaOmissaoDeclaracao2Anos : Bool := false
  cooperativaAusenciaActividade : Bool := false
  cooperativaCessacaoOficiosa : Bool := false
  cooperativaSemRegistoCapital : Bool := false
  zonaFrancaMadeiraLicencaCaducada : Bool := false

/-- Source: DL 76-A/2006 [anexo3] art. 5 a) b) c) d) e) f) g) h) i) j) (vigor 2012-12-03). The conservador starts the
procedure by an `auto` when the law so provides or one of grounds a) to j) holds (`a`: two consecutive years;
`e`: more than 20 years). -/
def officiousGround (g : Grounds5) : Prop :=
  g.lawProvides = true
  ∨ 2 ≤ g.anosSemPrestacaoContas
  ∨ g.tributariaAusenciaActividade = true
  ∨ g.tributariaCessacaoOficiosa = true
  ∨ g.semAumentoCapital533 = true
  ∨ 20 < g.anosSemActosRegisto
  ∨ g.cooperativaOmissaoDeclaracao2Anos = true
  ∨ g.cooperativaAusenciaActividade = true
  ∨ g.cooperativaCessacaoOficiosa = true
  ∨ g.cooperativaSemRegistoCapital = true
  ∨ g.zonaFrancaMadeiraLicencaCaducada = true

instance (g : Grounds5) : Decidable (officiousGround g) := by unfold officiousGround; infer_instance

/-! ## Anexo III, arts. 8 and 9: notices and deadlines -/

/-- Source: DL 76-A/2006 [anexo3] art. 8 n.º 1 (vigor 2007-09-27). Only those who are not applicants are notified. -/
def mustBeNotified (isApplicant : Bool) : Bool := !isApplicant

/-- Source: DL 76-A/2006 [anexo3] art. 8 n.º 2 (vigor 2007-09-27). The notice reports the start of the liquidation
procedure too, except when the entity itself applied and did not choose administrative liquidation. -/
def noticeAnnouncesLiquidation (appliedByEntity chosenAdministrative : Bool) : Bool :=
  !(appliedByEntity && !chosenAdministrative)

/-- Source: DL 76-A/2006 [anexo3] art. 8 n.º 2 b) n.º 2 c) n.º 8 b) (vigor 2007-09-27). The three periods of 10 days
counted from the notification: communicating assets and liabilities, saying what one has to say, and creditors
reporting claims; each ends on the notification date plus 10 days. -/
def art8Deadline (notification : Date) : Date := notification.addDays 10

/-- Source: DL 76-A/2006 [anexo3] art. 8 n.º 3 (vigor 2007-09-27). The notice must also contain the elements of
art. 9 n.º 1 when the cause is a fall in the legal number of members or one of art. 4 n.º 1 e), f). -/
def noticeNeedsArt9Elements (causeIsMemberDrop groundE groundF : Bool) : Bool :=
  causeIsMemberDrop || groundE || groundF

/-- Source: DL 76-A/2006 [anexo3] art. 8 n.º 7 (vigor 2007-09-27). In the case of art. 5 e) the letter of n.º 5 goes
only to the company; otherwise it also goes to the registered members. -/
def letterAlsoToMembers (officiousGroundIsE : Bool) : Bool := !officiousGroundIsE

/-- Source: DL 76-A/2006 [anexo3] art. 8 n.º 9 (vigor 2007-09-27). No fee is due for the publications of n.º 4 and 8. -/
def publicationFee : Nat := 0

/-- Source: DL 76-A/2006 [anexo3] art. 9 n.º 1 b) n.º 2 (vigor 2007-09-27). Period to regularise the situation after an
officious notification: 30 days, extendable on request to at most 90 days in total. -/
def regularizationPeriod (extendedTo : Option Nat) : Nat :=
  match extendedTo with
  | none => 30
  | some n => min 90 (max 30 n)

/-- Source: DL 76-A/2006 [anexo3] art. 9 n.º 8 (vigor 2007-09-27). Where art. 5 e) is the ground, the extension to 90
days is available when the company's tax situation is regularised. -/
def extensionAllowedForGroundE (taxRegularised : Bool) : Bool := taxRegularised

/-- Source: DL 76-A/2006 [anexo3] art. 9 n.º 3 n.º 7 (vigor 2007-09-27). Who is asked for information: in the case of
art. 5 e), only the tax authority and only if the company has a tax number; otherwise the labour inspectorate and social
security as well, about workers in the two years before the start. -/
def informationRequestedFromLabourAndSocialSecurity (groundE : Bool) : Bool := !groundE

/-- Source: DL 76-A/2006 [anexo3] art. 9 n.º 7 (vigor 2007-09-27). The tax authority is asked only in art. 5 e) cases and
only if the company has a collective-person tax number. -/
def taxInformationRequested (groundE hasNipc : Bool) : Bool := groundE && hasNipc

/-- Source: DL 76-A/2006 [anexo3] art. 9 n.º 4 n.º 5 n.º 7 (vigor 2007-09-27). Replies are due 10 days from the request;
without a reply the procedure may go on and be decided. -/
def mayProceedWithoutReply (request today : Date) : Prop := request.addDays 10 < today

instance (r t : Date) : Decidable (mayProceedWithoutReply r t) := inferInstanceAs (Decidable (_ < _))

/-! ## Anexo III, arts. 11 and 12: decision and challenge -/

/-- Source: DL 76-A/2006 [anexo3] art. 11 n.º 1 (vigor 2007-09-27). If the situation is regularised within the period,
the conservador declares the procedure ended. -/
def procedureEndedByRegularisation (regularisedDate periodEnd : Date) : Prop := regularisedDate ≤ periodEnd

instance (a b : Date) : Decidable (procedureEndedByRegularisation a b) := inferInstanceAs (Decidable (_ ≤ _))

/-- The latest of a non-empty list of dates. -/
def lastEnd : Date → List Date → Date
  | acc, [] => acc
  | acc, x :: xs => lastEnd (if acc ≤ x then x else acc) xs

/-- Source: DL 76-A/2006 [anexo3] art. 11 n.º 3 (vigor 2007-09-27). The decision is due 15 days after the end of the
last of the periods (to say what one has to say, to regularise), `ends` listing the ends of the periods that apply. -/
def decisionDeadline (ends : List Date) : Option Date :=
  match ends with
  | [] => none
  | e :: es => some ((lastEnd e es).addDays 15)

/-- Source: DL 76-A/2006 [anexo3] art. 11 n.º 4 (vigor 2007-09-27). If the file shows no asset or liability to
liquidate, dissolution and closing of the liquidation are declared together; otherwise only dissolution. -/
def declaresDissolutionAndClosing (hasAssetOrLiability : Bool) : Bool := !hasAssetOrLiability

/-- Source: DL 76-A/2006 [anexo3] art. 12 n.º 1 (vigor 1900-01-01). A court challenge of the conservador's decision,
with suspensive effect, is on time within 10 days of the notification. -/
def challengeOnTime (notified filed : Date) : Prop :=
  filed ≤ passaFimNoRegisto (notified.addDays 10)

instance (a b : Date) : Decidable (challengeOnTime a b) := by unfold challengeOnTime; infer_instance

/-- The ten days end on Saturday, 14 June 2025: the last day is Monday the 16th. -/
example : challengeOnTime ⟨2025, 6, 4⟩ ⟨2025, 6, 16⟩ ∧
    ¬ challengeOnTime ⟨2025, 6, 4⟩ ⟨2025, 6, 17⟩ := by decide +kernel

/-- Source: DL 76-A/2006 [anexo3] art. 12 n.º 1 (vigor 1900-01-01). The challenge suspends the decision. -/
def decisionTakesEffect (challenged : Bool) : Bool := !challenged

/-! ## Anexo III, arts. 15 and 17: start of the liquidation procedure -/

/-- Source: DL 76-A/2006 [anexo3] art. 15 n.º 3 (vigor 2012-12-03). Who designates the liquidators when the request
was made by someone other than the entity: the conservador, unless the entity indicated some. -/
def conservadorDesignatesLiquidators (appliedByEntity entityIndicated : Bool) : Bool :=
  if appliedByEntity then false else !entityIndicated

/-- Source: DL 76-A/2006 [anexo3] art. 15 n.º 4 (vigor 2012-12-03). Where dissolution was declared in the administrative
procedure, the liquidation request is deemed made in the dissolution request, unless the entity requested the
dissolution without choosing administrative liquidation then. -/
def liquidationRequestDeemed (dissolutionDeclaredAdministratively appliedByEntity chosenAdministrative : Bool) : Bool :=
  dissolutionDeclaredAdministratively && !(appliedByEntity && !chosenAdministrative)

/-- Facts for art. 15 n.º 5 a) to i). -/
structure Grounds15 where
  dissolucaoOficiosa : Bool := false
  prazoLiquidacaoCSC150Decorrido : Bool := false
  eirlAnosSemContas : Nat := 0
  eirlTributariaAusencia : Bool := false
  eirlTributariaCessacao : Bool := false
  eirlSemAumentoCapital : Bool := false
  eirlAnosSemActosRegisto : Nat := 0
  eirlObito : Bool := false
  insolvenciaEncerradaPorInsuficiencia : Bool := false

/-- Source: DL 76-A/2006 [anexo3] art. 15 n.º 5 a) b) c) d) e) f) g) h) i) (vigor 2012-12-03). The conservador starts the
liquidation procedure on his own by an `auto` naming liquidators when one of the nine grounds holds (`c`: two
consecutive years; `g`: more than 20 years). -/
def officiousLiquidation (g : Grounds15) : Prop :=
  g.dissolucaoOficiosa = true
  ∨ g.prazoLiquidacaoCSC150Decorrido = true
  ∨ 2 ≤ g.eirlAnosSemContas
  ∨ g.eirlTributariaAusencia = true
  ∨ g.eirlTributariaCessacao = true
  ∨ g.eirlSemAumentoCapital = true
  ∨ 20 < g.eirlAnosSemActosRegisto
  ∨ g.eirlObito = true
  ∨ g.insolvenciaEncerradaPorInsuficiencia = true

instance (g : Grounds15) : Decidable (officiousLiquidation g) := by unfold officiousLiquidation; infer_instance

/-- Source: DL 76-A/2006 [anexo3] art. 15 n.º 7 n.º 8 (vigor 2012-12-03). Competence: the registry office competent for
registering the liquidation; in the case of n.º 5 a), the one that registered the dissolution. -/
def competentOffice (groundA : Bool) (dissolutionOffice liquidationOffice : α) : α :=
  if groundA then dissolutionOffice else liquidationOffice

/-- Source: DL 76-A/2006 [anexo3] art. 17 n.º 1 (vigor 1900-01-01). A notice is given in the liquidation procedure only
when dissolution was not declared administratively, or was requested by the entity without choosing administrative
liquidation then. -/
def liquidationNoticeRequired (dissolutionDeclaredAdministratively appliedByEntity chosenAdministrative : Bool) : Bool :=
  !dissolutionDeclaredAdministratively || (appliedByEntity && !chosenAdministrative)

/-- Source: DL 76-A/2006 [anexo3] art. 17 n.º 2 b) n.º 3 (vigor 1900-01-01). The notice orders the assets and liabilities to
be communicated within 10 days of the notification; the other rules of art. 8 apply except n.º 2 and 3. -/
def art17CommunicationDeadline (notification : Date) : Date := art8Deadline notification

/-! ## Anexo III, art. 18: liquidators, payment, term -/

/-- Source: DL 76-A/2006 [anexo3] art. 18 n.º 1 (vigor 1900-01-01). The conservador appoints the liquidators indicated by
the entity only if their acceptance is proved. -/
def appointsIndicatedLiquidator (acceptanceProved : Bool) : Bool := acceptanceProved

/-- Who bears the cost of the liquidators and experts. -/
inductive Payer where
  | requerente
  | entidadeComercial
  | credoresQueComunicam
  deriving DecidableEq, Repr

/-- Source: DL 76-A/2006 [anexo3] art. 18 n.º 4 n.º 5 n.º 6 (vigor 1900-01-01). Who pays: for liquidators indicated by the
entity, only the entity; for officious liquidation, the entity or the creditors who report claims and assets; in
the others the applicant. The right of art. 4 n.º 6 to reimbursement is not modelled. -/
def liquidatorsPaidBy (indicatedByEntity officiousLiquidation : Bool) : Payer :=
  if indicatedByEntity then .entidadeComercial
  else if officiousLiquidation then .credoresQueComunicam
  else .requerente

/-- Source: DL 76-A/2006 [anexo3] art. 18 n.º 6 (vigor 1900-01-01). The remuneration of a liquidator indicated by the
entity may not exceed the one for judicially appointed liquidators (`judicialCap`). -/
def remunerationAllowed (remuneration judicialCap : Cents) : Prop := remuneration ≤ judicialCap

instance (a b : Cents) : Decidable (remunerationAllowed a b) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DL 76-A/2006 [anexo3] art. 18 n.º 7 (vigor 1900-01-01). The term for the liquidation fixed by the
conservador is a positive number of months, at most one year. -/
def termValid (months : Nat) : Prop := 0 < months ∧ months ≤ 12

instance (m : Nat) : Decidable (termValid m) := by unfold termValid; infer_instance

/-- Source: DL 76-A/2006 [anexo3] art. 18 n.º 8 (vigor 1900-01-01). The liquidators may request, once only, within 10 days
after the term has run out without the liquidation being concluded, an extension for an equal period; the
extension is granted only when the delay is justified. -/
def extensionRequestAdmissible (daysAfterTermEnd : Nat) (alreadyExtended concluded : Bool) : Prop :=
  concluded = false ∧ alreadyExtended = false ∧ daysAfterTermEnd ≤ 10

instance (d : Nat) (a c : Bool) : Decidable (extensionRequestAdmissible d a c) := by
  unfold extensionRequestAdmissible; infer_instance

/-- Source: DL 76-A/2006 [anexo3] art. 18 n.º 7 n.º 8 (vigor 1900-01-01). Total term in months: the fixed term, doubled
if the single extension was granted. -/
def totalTermMonths (fixed : Nat) (extended : Bool) : Nat := if extended then 2 * fixed else fixed

/-! ## Anexo III, arts. 19, 20, 22, 25, 29 -/

/-- Source: DL 76-A/2006 [anexo3] art. 19 n.º 2 (vigor 1900-01-01). The expert's opinion is due within 20 days of the
request; after that the procedure must go on. -/
def mustProceedWithoutOpinion (request today : Date) : Prop := request.addDays 20 < today

instance (r t : Date) : Decidable (mustProceedWithoutOpinion r t) := inferInstanceAs (Decidable (_ < _))

/-- Source: DL 76-A/2006 [anexo3] art. 20 n.º 1 (vigor 2007-09-27). After total liquidation the liquidators present the
accounts and the draft distribution within 30 days. -/
def accountsDue (liquidationDone : Date) : Date := liquidationDone.addDays 30

/-- Source: DL 76-A/2006 [anexo3] art. 20 n.º 3 (vigor 2007-09-27). Members have 10 days from the notification of the
accounts and the draft to comment. -/
def commentDeadline (notification : Date) : Date := art8Deadline notification

/-- Source: DL 76-A/2006 [anexo3] art. 20 n.º 2 (vigor 2007-09-27). A member (or the sole owner) may ask the court to order
the accounts when the 30 days were not respected. -/
def mayAskCourtForAccounts (liquidationDone today : Date) (accountsPresented : Bool) : Prop :=
  accountsPresented = false ∧ accountsDue liquidationDone < today

instance (a b : Date) (p : Bool) : Decidable (mayAskCourtForAccounts a b p) := by
  unfold mayAskCourtForAccounts; infer_instance

/-- Source: DL 76-A/2006 [anexo3] art. 22 n.º 1 (vigor 1900-01-01). Liquidators may be removed on the conservador's own
initiative or on request, whenever there is just cause. -/
def mayRemoveLiquidator (justCause : Bool) : Bool := justCause

/-- Source: DL 76-A/2006 [anexo3] art. 22 n.º 3 (vigor 1900-01-01). Just cause exists when the term has ended without
the liquidation being concluded and the liquidators did not ask for the extension, or the reasons given for the delay
are not justified. Reading A: "não tiverem requerido" is judged when the term ends. -/
def justCauseAfterTermA (termEnded concluded requestedExtension reasonsJustified : Bool) : Bool :=
  termEnded && !concluded && (!requestedExtension || !reasonsJustified)

/-- Reading B of art. 22 n.º 3 (see `destituicao22_vs_prorrogacao18`): the failure to request is judged only once the
10 days of art. 18 n.º 8 have passed (`daysAfterTermEnd`). -/
def justCauseAfterTermB (daysAfterTermEnd : Nat) (concluded requestedExtension reasonsJustified : Bool) : Bool :=
  decide (0 < daysAfterTermEnd) && !concluded
    && ((decide (10 < daysAfterTermEnd) && !requestedExtension) || (requestedExtension && !reasonsJustified))

/-- Source: DL 76-A/2006 [anexo3] art. 22 n.º 2 (vigor 1900-01-01). The expert's opinion on just cause is due within 20 days. -/
def removalOpinionDeadline (request : Date) : Date := request.addDays 20

/-- Source: DL 76-A/2006 [anexo3] art. 25 n.º 1 (vigor 2007-09-27). The decision closing the liquidation is given within five
days after the liquidation and distribution acts are concluded. -/
def closingDecisionDeadline (concluded : Date) : Date := concluded.addDays 5

/-- Source: DL 76-A/2006 [anexo3] art. 25 n.º 3 (vigor 2007-09-27). The conservador registers the closing of the
liquidation on his own when the decision becomes final: no challenge was filed within 10 days of notification, or a
filed challenge has been decided with final effect. -/
def decisionFinal (notified today : Date) (challenged : Bool) (judgmentFinal : Bool) : Prop :=
  if challenged then judgmentFinal = true
  else passaFimNoRegisto (notified.addDays 10) < today

instance (n t : Date) (c j : Bool) : Decidable (decisionFinal n t c j) := by
  unfold decisionFinal; split <;> infer_instance

/-- With the ten days ending on Saturday, 14 June 2025, the decision is final on Tuesday the 17th.
-/
example : ¬ decisionFinal ⟨2025, 6, 4⟩ ⟨2025, 6, 16⟩ false false ∧
    decisionFinal ⟨2025, 6, 4⟩ ⟨2025, 6, 17⟩ false false := by decide +kernel

/-- Source: DL 76-A/2006 [anexo3] art. 29 n.º 1 n.º 2 (vigor 2012-10-01). On an immediate request the conservador (or an
officer with delegated powers) decides at once and registers dissolution and closing of the liquidation
simultaneously; the free permanent certificate issued is valid for three months from `issued`. -/
def certificateValidUntil (issued : Date) : Date := addMonths issued 3

/-! ## Theorems -/

/-- A company that never alters its statutes gets one of the two modalities when its structure is one of the two
named in art. 63 n.º 1. -/
theorem imposed_modality_total (entry : Date) (s : Structure) (h : s ≠ .other) :
    (imposedModality entry s none).isSome = true := by
  cases s <;> simp_all [imposedModality, alteredInTime]

/-- An alteration made late, or before the entry into force, does not shield the company. -/
theorem late_alteration_does_not_shield (entry a : Date) (h : ¬ (entry ≤ a ∧ a ≤ art63n1Deadline entry)) :
    alteredInTime entry (some a) = false := by
  simp only [alteredInTime, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  by_cases h1 : entry ≤ a
  · exact Or.inr (fun h2 => h ⟨h1, h2⟩)
  · exact Or.inl h1

/-- The compulsory date of art. 63 n.º 2 binds every such company, whether it opted or not. -/
theorem ag_rules_apply_from_mandatory (entry today : Date) (opted : Bool) (h : agMandatoryFrom ≤ today) :
    agRulesApply entry today opted := Or.inr h

/-- The extension of art. 9 n.º 2 never goes below 30 nor above 90 days, whatever is requested. -/
theorem regularization_period_bounds (e : Option Nat) :
    30 ≤ regularizationPeriod e ∧ regularizationPeriod e ≤ 90 := by
  cases e <;> simp [regularizationPeriod] <;> omega

private theorem dle_trans {a b c : Date} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c :=
  Nat.le_trans (show a.key ≤ b.key from h1) (show b.key ≤ c.key from h2)

private theorem dle_refl (a : Date) : a ≤ a := Nat.le_refl a.key

private theorem dle_of_not {a b : Date} (h : ¬ a ≤ b) : b ≤ a :=
  show b.key ≤ a.key from Nat.le_of_lt (Nat.lt_of_not_le (show ¬ a.key ≤ b.key from h))

private theorem lastEnd_ge (es : List Date) : ∀ (acc : Date),
    acc ≤ lastEnd acc es ∧ ∀ x ∈ es, x ≤ lastEnd acc es := by
  induction es with
  | nil => intro acc; exact ⟨dle_refl _, by simp⟩
  | cons h t ih =>
    intro acc
    have key : acc ≤ (if acc ≤ h then h else acc) ∧ h ≤ (if acc ≤ h then h else acc) := by
      split
      · rename_i c; exact ⟨c, dle_refl _⟩
      · rename_i c; exact ⟨dle_refl _, dle_of_not c⟩
    have ih' := ih (if acc ≤ h then h else acc)
    show _ ≤ lastEnd (if acc ≤ h then h else acc) t ∧ ∀ x ∈ h :: t, x ≤ lastEnd (if acc ≤ h then h else acc) t
    generalize (if acc ≤ h then h else acc) = m at key ih' ⊢
    refine ⟨dle_trans key.1 ih'.1, ?_⟩
    intro x hx
    rcases List.mem_cons.mp hx with rfl | hx
    · exact dle_trans key.2 ih'.1
    · exact ih'.2 x hx

/-- The reference date for the 15 days of art. 11 n.º 3 is not before the end of any listed period. -/
theorem last_period_end_is_upper_bound (e : Date) (es : List Date) :
    e ≤ lastEnd e es ∧ ∀ x ∈ es, x ≤ lastEnd e es := lastEnd_ge es e

/-- With a single extension of the same length the whole liquidation term is at most two years (art. 18 n.º 7-8). -/
theorem prazo_total_liquidacao_max_24_meses (m : Nat) (e : Bool) (h : termValid m) :
    totalTermMonths m e ≤ 24 := by
  unfold termValid at h
  unfold totalTermMonths
  split <;> omega

/-- The two readings of art. 22 n.º 3 differ on the days 1 to 10 after the term ended (no request, not concluded). -/
theorem destituicao22_vs_prorrogacao18 :
    justCauseAfterTermA true false false false = true ∧ justCauseAfterTermB 5 false false false = false
    ∧ extensionRequestAdmissible 5 false false := by
  refine ⟨rfl, rfl, ?_⟩
  unfold extensionRequestAdmissible; simp

/-- From the 11th day on both readings agree for liquidators who never asked for an extension. -/
theorem destituicao22_leituras_coincidem_apos_10_dias :
    justCauseAfterTermA true false false false = true ∧ justCauseAfterTermB 11 false false false = true := ⟨rfl, rfl⟩

/-- A challenge filed on the tenth day is on time, one on the eleventh is not (art. 12 n.º 1), e.g. for a
notification on 2010-03-01. -/
theorem challenge_cliff :
    challengeOnTime ⟨2010, 3, 1⟩ ⟨2010, 3, 11⟩ ∧ ¬ challengeOnTime ⟨2010, 3, 1⟩ ⟨2010, 3, 12⟩ := by
  decide +kernel

/-- Someone who is not the entity itself always gets administrative liquidation (art. 4 n.º 4). -/
theorem third_party_forces_administrative (a : Applicant) (h : a ≠ .entidadeComercial) (c : Bool) :
    liquidationIsAdministrative a c = true := by
  simp [liquidationIsAdministrative, h]

end Law.Acts.DL_76_A_2006.P001
