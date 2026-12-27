import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Decreto-Lei n.º 129/98 (Registo Nacional de Pessoas Colectivas, RNPC), batch 007

## Articles formalized
* Decreto art. 4 and 5 (transition of GEPMJ staff to the RNPC conservador / oficial posts: eligibility, the 90-day
  deadline for the first concurso, placement at escalão 1 without seniority, art. 5 n.º 1 a) index matching).
* Decreto art. 13 (entry into force: the 1st of the month after 30 days from publication on 1998-05-13).
* Anexo art. 11 (automatic vs. self-promoted FCPC inscription; deadline = certificate validity or one month from the
  triggering fact; who may request; notaries' duty).
* Anexo art. 27 (retention of personal data: one year after the listed events).
* Anexo art. 28 n.º 3 (other documents may be destroyed one year after their date unless they contain a decision of
  permanent effect); n.os 1-2 (electronic keeping) encoded as a Bool rule.
* Anexo art. 32 (truth principle: n.os 1-4 as judgment inputs; n.º 5 one-year deadline to change a name carrying a
  departed member's name, unless written consent).
* Anexo art. 49 (5 working days to join documents; archiving without refund of the emolumento).
* Anexo art. 53 (three-month validity of the certificate; conditional certificate valid only for a legitimated user).
* Anexo art. 55 (nullity of acts; cure within three months only for the missing-certificate case).
* Anexo art. 61 (loss of the right to a name: one year after the inscription deadline + one month after notification;
  two consecutive years without activity).
* Anexo art. 64, 65, 69, 70, 71, 73-B (deadlines of the recurso hierárquico, impugnação judicial and arbitration).
* Anexo art. 74, 75, 76 (coima frames; negligence under art. 74 n.º 2 via RGCO art. 17 n.º 4).

## Modelling choices and readings
* Month / year periods use `Law.Civil.GeralObrigacoes.addMonths` (CC art. 279 c)). The day period of
  art. 64 is computed by a counting function `count start n` left as a parameter (art. 66 sends the
  recurso hierárquico to the CPA, so `count` is then `cpaEnd`). Art. 49's "cinco dias úteis" uses
  `Law.Prazos.addC` over a business-day predicate.
* Art. 69: art. 92 applies the Código do Registo Comercial to what the act does not settle, and its
  art. 115 leads to the Código do Registo Predial, art. 155 n.º 3: an end on a Saturday, a Sunday or
  a holiday passes to the next working day. The impugnação is presented at the RNPC (art. 70 n.º 1),
  so the judicial holidays do not count. The other reading: it is an act in court, and they also
  move the end.
* Art. 13 "decurso de 30 dias sobre a data da sua publicação" = publication day + 30 calendar days; entry into force is
  the 1st of the following month.
* Art. 4: "mais de oito / três anos" of legal support is more than 96 / 36 months from one day
  on. The input has the whole months and the days beyond them, and the caller adds up the periods.
* Art. 55 n.º 1 a) is read on the act date: the act is null if, on that date, the certificate is outside its
  three-month window or (n.º 3) a conditional certificate is used by a non-legitimated person.
* Coima amounts in cents. Art. 74 does not distinguish dolo and negligence in its maxima, so RGCO art. 17 n.º 4 (read
  from the DB) halves the maximum for negligence; the minimum is kept.

## Findings
* `art55_expired_cert_worse_than_none`: depends on the reading. Art. 55 n.º 2 makes curable only «A
  nulidade prevista na alínea b) do número anterior», that of the act «Sem a emissão do certificado
  de admissibilidade de firma ou denominação». N.º 1 a) is about the act «Com inobservância do
  disposto nos n.os 1 e 3 do artigo 53.º», whose n.º 1 fixes the three months of validity.
  - an expired certificate was issued, so only n.º 1 a) applies: the act stays null even if a valid
    certificate is presented the next day, whereas the same act with no certificate ever issued is
    cured by that presentation;
  - an expired certificate is the same as none, so n.º 1 b) applies and the nullity can be cured. No
    defect.
* `art70_art71_notification_conflict`: depends on the reading. Art. 70 n.º 6 and art. 71 n.º 1 both
  regulate the step «Após a distribuição, se não houver motivo para rejeição liminar». The first
  notifies the third parties «caso ainda não se tenham pronunciado»; the second notifies «o
  director-geral dos Registos e do Notariado e os terceiros interessados», with no such condition.
  - each article says by itself who is notified: a third party who already pronounced is notified
    under art. 71 n.º 1 and not under art. 70 n.º 6;
  - the two apply together: art. 70 n.º 6 limits the notification of the third parties and art. 71
    n.º 1 adds the director-geral. No defect.

## Notes (not findings)
* Art. 71 n.º 3 applies "os n.os 3 e 4 do artigo anterior" to the contra-alegações; art. 70 n.os 3-4 now regulate the
  parties to the impugnação and the director's 10-day despacho, so the reference is apparently stale; it adds no
  operative rule and is left out.
* Art. 11 n.º 2: when a certificate exists the inscription deadline is its expiry, which may precede the triggering
  fact (`art11_cert_deadline_may_precede_fact`); an act using such a certificate would anyway be null under art. 55
  n.º 1 a).
* Art. 74: the natural-person maximum equals the legal-person minimum (`art74_nat_max_eq_col_min`); arts. 74-76 share
  the legal-person maximum of 14 963,94 €.
* Decreto arts. 4, 5, 13 are spent transitional rules (1998) but are kept as rules.
* Art. 28 n.os 1-2 and art. 11 n.os 3-4 are encoded as plain Bool conditions; art. 73-B n.º 4 (portaria) is
  organisational and only mentioned.

## Left out
* Anexo art. 77 (competence to apply the coimas and their destination): organisational, triaged.
-/

namespace Law.Acts.DL_129_1998.P007
open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## Decreto art. 13 — entry into force -/

/-- Source: DL 129/1998 [decreto] art. 13 (vigor 1900-01-01). Publication date of the act (DR n.º 110/1998, Série
I-A de 1998-05-13), the start of the 30-day period. -/
def publication : Date := ⟨1998, 5, 13⟩

/-- First day of the month following date `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: DL 129/1998 [decreto] art. 13 (vigor 1900-01-01). "entra em vigor no dia 1 do mês seguinte ao decurso de
30 dias sobre a data da sua publicação". -/
def entryIntoForce (pub : Date) : Date := firstOfNextMonth (pub.addDays 30)

theorem entryIntoForce_1998 : entryIntoForce publication = ⟨1998, 7, 1⟩ := by decide +kernel

/-! ## Decreto arts. 4-5 — transition to the RNPC posts -/

/-- Source: DL 129/1998 [decreto] art. 4 n.º 1 (vigor 1900-01-01); DL 129/1998 [decreto] art. 5 n.º 1 (vigor
1900-01-01). The first concurso must be opened "no prazo de 90 dias a contar da entrada em vigor". -/
def firstConcursoDeadline : Date := (entryIntoForce publication).addDays 90

theorem firstConcursoDeadline_eq : firstConcursoDeadline = ⟨1998, 9, 29⟩ := by decide +kernel

/-- A GEPMJ candidate for the art. 4 concurso. -/
structure ConservadorCandidate where
  tecnicoSuperiorGEPMJ : Bool
  licenciadoDireito : Bool
  afectoDSRNPC : Bool          -- assigned to the Direcção de Serviços do RNPC
  classificacaoAtLeastBom : Bool
  monthsLegalSupportRNPC : Nat
  /-- days beyond the whole months -/
  daysLegalSupportRNPC : Nat
  deriving DecidableEq, Repr

inductive ConservadorClass | segunda | terceira
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Common conditions: técnico superior of the GEPMJ,
law degree, assigned to the DS RNPC, classification "não inferior à de Bom". -/
def art4Base (c : ConservadorCandidate) : Bool :=
  c.tecnicoSuperiorGEPMJ && c.licenciadoDireito && c.afectoDSRNPC && c.classificacaoAtLeastBom

/-- More than `limit` months, for a time given as whole months and the days beyond them. -/
def moreThanMonths (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-- Source: DL 129/1998 [decreto] art. 4 n.º 1 a)-b) (vigor 1900-01-01). 2.ª classe: "mais de oito
anos" of legal support to the RNPC; 3.ª classe: "mais de três anos"; regardless of current
category. -/
def art4Eligible (c : ConservadorCandidate) : ConservadorClass → Bool
  | .segunda =>
    art4Base c && moreThanMonths (8 * 12) c.monthsLegalSupportRNPC c.daysLegalSupportRNPC
  | .terceira =>
    art4Base c && moreThanMonths (3 * 12) c.monthsLegalSupportRNPC c.daysLegalSupportRNPC

/-- Eligibility for the 2.ª classe implies eligibility for the 3.ª classe. -/
theorem art4_segunda_implies_terceira (c : ConservadorCandidate) :
    art4Eligible c .segunda = true → art4Eligible c .terceira = true := by
  simp [art4Eligible, moreThanMonths]
  intro h1 h2
  exact ⟨h1, by omega⟩

/-- Exactly three years of support, to the day, gives no eligibility at all ("mais de"). -/
theorem art4_exactly_three_years_ineligible (c : ConservadorCandidate)
    (h : c.monthsLegalSupportRNPC = 36) (hd : c.daysLegalSupportRNPC = 0) :
    art4Eligible c .terceira = false ∧ art4Eligible c .segunda = false := by
  simp [art4Eligible, moreThanMonths, h, hd]

/-- Three years and twenty days already qualify for the 3.ª classe. -/
example : art4Eligible ⟨true, true, true, true, 36, 0⟩ .terceira = false ∧
    art4Eligible ⟨true, true, true, true, 36, 20⟩ .terceira = true := by
  decide +kernel

/-- Status on entry (art. 4 n.º 2 and art. 5 n.º 2). -/
structure Entry where
  escalao : Nat
  antiguidadeDays : Nat
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [decreto] art. 4 n.º 2 (vigor 1900-01-01); DL 129/1998 [decreto] art. 5 n.º 2 (vigor
1900-01-01). Staff appointed joins the quadro "ingressando no escalão 1 da categoria, sem antiguidade". -/
def transitionEntry : Entry := ⟨1, 0⟩

/-- A GEPMJ candidate for the art. 5 concurso. -/
structure OficialCandidate where
  quadroGEPMJ : Bool
  supportRNPC : Bool           -- "preste ou tenha prestado funções de apoio técnico-administrativo ao RNPC"
  classificacaoAtLeastBom : Bool
  currentIndex : Nat
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Admission conditions: GEPMJ staff with present or
past support functions to the RNPC, classification not below Bom. -/
def art5Admissible (c : OficialCandidate) : Bool :=
  c.quadroGEPMJ && c.supportRNPC && c.classificacaoAtLeastBom

/-- Source: DL 129/1998 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). The candidate competes for the category whose
escalão 1 index equals the current index "ou, não havendo coincidência, o superior mais aproximado": the least
escalão-1 index not below the current one (`none` if no category reaches it). -/
def art5TargetIndex (current : Nat) (escalao1Indices : List Nat) : Option Nat :=
  (escalao1Indices.filter (fun i => current ≤ i)).foldl
    (fun acc i => match acc with | none => some i | some j => some (min i j)) none

/-- Worked check: an exact match is chosen; otherwise the nearest higher index. -/
example : art5TargetIndex 200 [180, 200, 230] = some 200 := by decide
example : art5TargetIndex 205 [180, 200, 230, 260] = some 230 := by decide
example : art5TargetIndex 300 [180, 200, 230, 260] = none := by decide

/-! ## Anexo art. 53 — validity of the certificate -/

/-- Source: DL 129/1998 [anexo] art. 53 n.º 1 (vigor 2008-12-31). The certificate is valid "pelo período de três
meses, a contar da data da sua emissão". -/
def certValidityMonths : Nat := 3

/-- Source: DL 129/1998 [anexo] art. 53 n.º 1 (vigor 2008-12-31). Last day of validity. -/
def certExpiry (issued : Date) : Date := addMonths issued certValidityMonths

/-- Use of a certificate in an act. -/
structure CertUse where
  issued : Date
  usedOn : Date
  sameElements : Bool   -- same firma, sede, objecto, requerente and conditions as in the certificate
  conditional : Bool    -- n.º 3: conditioned on the participation of a person / registered IP holder
  legitimatedUser : Bool
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 53 n.os 1, 3 (vigor 2008-12-31). The certificate covers the act iff used within
three months of issue, for the elements stated in it, and, when conditional, by a legitimated person. -/
def certValid (u : CertUse) : Bool :=
  decide (u.issued ≤ u.usedOn) && decide (u.usedOn ≤ certExpiry u.issued) && u.sameElements &&
    (!u.conditional || u.legitimatedUser)

/-! ## Anexo art. 55 — nullity of the act -/

/-- How the act stands with respect to the certificate. -/
inductive CertStatus
  | notRequired
  | missing                -- required but never issued
  | present (u : CertUse)
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 55 n.º 1 (vigor 2008-12-31). Null: a) inobservância of art. 53 n.os 1 and 3;
b) no certificate when it is required. -/
def nullOnAct : CertStatus → Bool
  | .notRequired => false
  | .missing => true
  | .present u => !certValid u

/-- Source: DL 129/1998 [anexo] art. 55 n.º 2 (vigor 2008-12-31). The nullity of n.º 1 b) is cured by presenting the
missing certificate "no prazo de três meses a contar da data do acto". -/
def curedBy (s : CertStatus) (actDate : Date) (presented : Option Date) : Bool :=
  match s, presented with
  | .missing, some p => decide (actDate ≤ p) && decide (p ≤ addMonths actDate 3)
  | _, _ => false

/-- Final status: null iff null on the act date and not cured. -/
def nullFinal (s : CertStatus) (actDate : Date) (presented : Option Date) : Bool :=
  nullOnAct s && !curedBy s actDate presented

/-- Finding that depends on the reading: if an expired certificate counts as issued, the act stays
null although a valid certificate is presented the next day, while the same act with no certificate
at all is cured by that presentation. No defect if an expired certificate is the same as none
(art. 55 n.º 1 b)). -/
theorem art55_expired_cert_worse_than_none :
    let act : Date := ⟨2026, 6, 1⟩
    let expired : CertUse := ⟨⟨2026, 1, 1⟩, act, true, false, true⟩
    nullFinal (.present expired) act (some ⟨2026, 6, 2⟩) = true ∧
    nullFinal .missing act (some ⟨2026, 6, 2⟩) = false := by decide

/-- In general the cure of n.º 2 is never available to an act with an issued certificate. -/
theorem art55_present_never_cured (u : CertUse) (d : Date) (p : Option Date) :
    curedBy (.present u) d p = false := by cases p <;> rfl

/-! ## Anexo art. 11 — FCPC inscription -/

/-- Fact triggering the one-month period of art. 11 n.º 2. -/
inductive Trigger
  | constitutionFormalities   -- a) pessoas colectivas
  | creationDiplomaPublished  -- b) entities created by law
  | startOfActivity           -- c) other cases
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 11 n.º 1 (vigor 2008-12-31). Entities subject to (or that requested) commercial
registration are inscribed oficiosamente by SIRCOM; they need not promote inscription. -/
def inscribedOficiosamente (commercialRegistration : Bool) : Bool := commercialRegistration

/-- Source: DL 129/1998 [anexo] art. 11 n.º 2 (vigor 2008-12-31). Other entities must promote inscription within the
validity of the certificate "quando exista", otherwise within one month of the triggering fact (a)-c)). -/
def inscriptionDeadline (certIssued : Option Date) (_t : Trigger) (factDate : Date) : Date :=
  match certIssued with
  | some i => certExpiry i
  | none => addMonths factDate 1

/-- Source: DL 129/1998 [anexo] art. 11 n.º 3 (vigor 2008-12-31). Who may request (a constituent or the constituted
entity) and accepted channels (in person, website if available, post). -/
def validRequest (byConstituentOrEntity : Bool) (inPerson website websiteAvailable post : Bool) : Bool :=
  byConstituentOrEntity && (inPerson || (website && websiteAvailable) || post)

/-- Source: DL 129/1998 [anexo] art. 11 n.º 4 (vigor 2008-12-31). A notary intervening in the constitution or a later
statutory change of an n.º 2 entity complies by promoting the inscription or warning of the deadline. -/
def notaryComplies (intervened promoted warned : Bool) : Bool := !intervened || promoted || warned

/-- Note: with a certificate the deadline can fall before the triggering fact itself. -/
theorem art11_cert_deadline_may_precede_fact :
    inscriptionDeadline (some ⟨2026, 1, 10⟩) .constitutionFormalities ⟨2026, 5, 1⟩ < ⟨2026, 5, 1⟩ := by decide

/-! ## Anexo art. 61 — loss of the right to use the name -/

/-- Source: DL 129/1998 [anexo] art. 61 n.os 1 a), 2 (vigor 2008-12-31). For lack of inscription: one year elapsed from
the inscription deadline, and the interested parties notified at the declared seat did not regularise within one
month of the notification (checked on date `today`). -/
def lossForNoInscription (deadline : Date) (inscribed : Bool) (notifiedOn : Option Date) (regularised : Bool)
    (today : Date) : Bool :=
  !inscribed && decide (addYears deadline 1 < today) &&
    match notifiedOn with
    | some n => !regularised && decide (addMonths n 1 < today)
    | none => false

/-- Source: DL 129/1998 [anexo] art. 61 n.º 1 b) (vigor 2008-12-31). Non-exercise of activity "durante um período de
dois anos consecutivos" (longest inactive stretch in months). -/
def lossForInactivity (longestInactiveMonths : Nat) : Bool := decide (24 ≤ longestInactiveMonths)

/-- Without the n.º 2 notification there is no loss for lack of inscription, however long the default. -/
theorem art61_needs_notification (d t : Date) (r : Bool) :
    lossForNoInscription d false none r t = false := by simp [lossForNoInscription]

/-! ## Anexo art. 27, 28 — retention -/

/-- Event closing the art. 27 retention period. -/
inductive RetentionCase
  | cessation (inscribedOn : Date)             -- a) cessation of an empresário individual
  | certLapsed (expiry : Date)                 -- b) caducidade of the certificate
  | appealDecided (resJudicata : Date)         -- b) after recurso hierárquico / impugnação judicial
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 27 (vigor 1900-01-01). Personal data may be kept "até um ano após" the event. -/
def retentionEnd : RetentionCase → Date
  | .cessation d => addYears d 1
  | .certLapsed d => addYears d 1
  | .appealDecided d => addYears d 1

/-- Source: DL 129/1998 [anexo] art. 28 n.os 1-2 (vigor 1900-01-01). Requests are kept electronically; paper requests
are digitised and returned immediately when technically possible. -/
def returnPaperImmediately (onPaper technicallyPossible : Bool) : Bool := onPaper && technicallyPossible

/-- Source: DL 129/1998 [anexo] art. 28 n.º 3 (vigor 1900-01-01). Other documents without a decision of permanent effect
"podem ser destruídos decorrido um ano sobre a respectiva data". -/
def mayDestroy (permanentDecision : Bool) (docDate today : Date) : Bool :=
  !permanentDecision && decide (addYears docDate 1 ≤ today)

/-! ## Anexo art. 32 — truth principle -/

/-- Judgment facts of art. 32 n.os 1-2, 4. -/
structure NameAssessment where
  truthfulNotMisleading : Bool        -- n.º 1
  suggestsOtherActivity : Bool        -- n.º 2
  misleadingLegalNature : Bool        -- n.º 4 a)
  forbiddenOrOffensive : Bool         -- n.º 4 b)
  incompatibleWithFreedoms : Bool     -- n.º 4 c)
  misusesSymbols : Bool               -- n.º 4 d)
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 32 n.os 1-4 (vigor 2008-12-31). The name complies with the truth principle (the
legality of the objecto social is not controlled, n.º 3). -/
def truthCompliant (a : NameAssessment) : Bool :=
  a.truthfulNotMisleading && !a.suggestsOtherActivity && !a.misleadingLegalNature && !a.forbiddenOrOffensive &&
    !a.incompatibleWithFreedoms && !a.misusesSymbols

/-- Source: DL 129/1998 [anexo] art. 32 n.º 5 (vigor 2008-12-31). When a natural-person member named in the firma
leaves, the name must be changed within one year, unless the departing member or the heirs consent in writing. -/
def nameChangeDeadline (departure : Date) (writtenConsent : Bool) : Option Date :=
  if writtenConsent then none else some (addYears departure 1)

/-! ## Anexo art. 49 — joining documents -/

/-- Source: DL 129/1998 [anexo] art. 49 n.º 2 (vigor 2008-12-31). Documents must be joined "no prazo de cinco dias
úteis" from the request (day numbers; `biz` is the business-day predicate). -/
def joinDeadline (biz : Nat → Bool) (requestedDay : Nat) : Nat := Law.Prazos.addC biz requestedDay 5

inductive Art49Outcome | proceeds | archivedNoRefund
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 49 n.º 3 (vigor 2008-12-31). Failure to present within the deadline implies
archiving, "sem direito à restituição do correspondente emolumento". -/
def art49Outcome (biz : Nat → Bool) (requestedDay : Nat) (presentedDay : Option Nat) : Art49Outcome :=
  match presentedDay with
  | some p => if p ≤ joinDeadline biz requestedDay then .proceeds else .archivedNoRefund
  | none => .archivedNoRefund

/-- The five working days are at least five calendar days. -/
theorem joinDeadline_ge (biz : Nat → Bool) (s : Nat) : s + 5 ≤ joinDeadline biz s :=
  Law.Prazos.addC_ge biz s 5

/-! ## Anexo arts. 64-73-B — appeals -/

/-- Source: DL 129/1998 [anexo] art. 64 (vigor 2009-06-30); DL 129/1998 [anexo] art. 69 n.os 1-2 (vigor 2009-06-30).
Recurso hierárquico and impugnação judicial: 30 days. -/
def appealDays : Nat := 30

/-- Trigger of the appeal period (art. 64, art. 69 n.º 1). -/
inductive AppealTrigger
  | notification (received : Nat)       -- receipt of the ofício / notification
  | knowledge (on : Nat)                -- no ofício: knowledge by the appellant
  | publication (on : Nat)              -- publication of the constitution / alteration notice
  deriving DecidableEq, Repr

def AppealTrigger.day : AppealTrigger → Nat
  | .notification d => d | .knowledge d => d | .publication d => d

/-- Source: DL 129/1998 [anexo] art. 64 (vigor 2009-06-30). Last day of the recurso hierárquico. -/
def recursoDeadline (count : Nat → Nat → Nat) (t : AppealTrigger) : Nat := count t.day appealDays

/-- Source: DL 129/1998 [anexo] art. 69 n.os 1-2 (vigor 2009-06-30). Last day of the impugnação judicial: 30 days from
the trigger, or, after a recurso hierárquico, from notification of its decision. -/
def impugnacaoDeadline (t : AppealTrigger) (hierarchicalDecisionNotified : Option Nat) : Nat :=
  Law.Prazos.roll Law.Prazos.calendario.opn (hierarchicalDecisionNotified.getD t.day + appealDays)

/-- The 30 days end on Saturday, 5 July 2025: the last day is Monday the 7th. -/
example : impugnacaoDeadline (.notification (toDays ⟨2025, 6, 5⟩)) none =
    toDays ⟨2025, 7, 7⟩ := by decide +kernel

/-- Source: DL 129/1998 [anexo] art. 65 n.os 2-3 (vigor 2009-06-30); DL 129/1998 [anexo] art. 70 n.os 4-5 (vigor
2009-06-30). Director of the RNPC: 10 days to repair or sustain, then 5 days to remit the file. -/
def directorDays : Nat := 10
def remitDays : Nat := 5

/-- Course of the recurso hierárquico at the IRN. -/
structure HierarchicalCase where
  receivedIRN : Nat
  thirdPartiesAffected : Bool     -- n.º 5
  newFactsBrought : Bool          -- n.º 5: reply right of the appellant, same period
  infoRequestDays : Nat           -- n.º 6: suspension while documents are requested
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 65 n.os 4-6 (vigor 2009-06-30). Decision "no prazo máximo de 30 dias a contar da
sua recepção no IRN", suspended during the 30-day hearing of affected third parties, the equal reply period of the
appellant when new facts are brought, and any request for documents (day count, calendar arithmetic). -/
def hierarchicalDecisionDeadline (c : HierarchicalCase) : Nat :=
  c.receivedIRN + 30 + (if c.thirdPartiesAffected then 30 else 0) +
    (if c.thirdPartiesAffected && c.newFactsBrought then 30 else 0) + c.infoRequestDays

/-- Without document requests the IRN decision deadline is at most 90 days after receipt. -/
theorem hierarchical_max_90 (c : HierarchicalCase) (h : c.infoRequestDays = 0) :
    hierarchicalDecisionDeadline c ≤ c.receivedIRN + 90 := by
  unfold hierarchicalDecisionDeadline; cases c.thirdPartiesAffected <;> cases c.newFactsBrought <;> simp [h] <;> omega

/-- Source: DL 129/1998 [anexo] art. 70 n.os 4-5 (vigor 2009-06-30). When no recurso hierárquico preceded, the director
repairs or sustains within 10 days; if the decision stands (or was upheld on hierarchical appeal) the file is sent to
court within 5 days. Returns the day by which the file must reach the court. -/
def impugnacaoRemitDeadline (receivedDay : Nat) (hadHierarchical : Bool) : Nat :=
  if hadHierarchical then receivedDay + remitDays else receivedDay + directorDays + remitDays

/-- Source: DL 129/1998 [anexo] art. 70 n.º 6 (vigor 2009-06-30). After distribution, absent liminar rejection,
third parties are notified to contest "caso ainda não se tenham pronunciado". -/
def notifiedArt70 (liminarRejection isThirdParty alreadyPronounced isDirectorGeral : Bool) : Bool :=
  !liminarRejection && isThirdParty && !alreadyPronounced && !isDirectorGeral

/-- Source: DL 129/1998 [anexo] art. 71 n.º 1 (vigor 2009-06-30). After distribution, absent liminar rejection, the
director-geral dos Registos e do Notariado and the third parties are notified to contest. -/
def notifiedArt71 (liminarRejection isThirdParty _alreadyPronounced isDirectorGeral : Bool) : Bool :=
  !liminarRejection && (isThirdParty || isDirectorGeral)

/-- Finding that depends on the reading: if each article says by itself who is notified, a third
party that already pronounced, and the director-geral, are notified under art. 71 n.º 1 but not
under art. 70 n.º 6. No defect if the two apply together. -/
theorem art70_art71_notification_conflict :
    notifiedArt70 false true true false = false ∧ notifiedArt71 false true true false = true ∧
    notifiedArt70 false false false true = false ∧ notifiedArt71 false false false true = true := by decide

/-- Events that count as justo impedimento. -/
structure ImpedimentEvents where
  clarificationRequested : Bool   -- to the appellant or the RNPC
  documentsRequested : Bool
  diligenceOrdered : Bool         -- a diligence the judge considers pertinent
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 71 n.º 5 (vigor 2009-06-30). Justo impedimento is exactly one of the listed
events. -/
def justoImpedimento (e : ImpedimentEvents) : Bool :=
  e.clarificationRequested || e.documentsRequested || e.diligenceOrdered

/-- Source: DL 129/1998 [anexo] art. 71 n.os 3-4 (vigor 2009-06-30). After the contra-alegações period (the CPC
ordinary contestation period, a parameter), the decision is due within 30 days, unless justo impedimento (then no
deadline is fixed by the article: `none`). -/
def judicialDecisionDeadline (distributionNoticeDay contestationDays : Nat) (e : ImpedimentEvents) : Option Nat :=
  if justoImpedimento e then none else some (distributionNoticeDay + contestationDays + 30)

/-- Source: DL 129/1998 [anexo] art. 73-B n.os 2-3 (vigor 2009-06-30). A request for an arbitration agreement suspends
the contentious deadlines; the IRN president decides on it within 30 days of the request. Returns the remaining days
of the contentious period frozen at the request, and the president's deadline. -/
def arbitrationRequest (contentiousDeadline requestDay : Nat) : Nat × Nat :=
  (contentiousDeadline - requestDay, requestDay + 30)

/-- The suspension preserves exactly the days left at the time of the request. -/
theorem arbitration_preserves_remaining (dl r : Nat) (h : r ≤ dl) :
    r + (arbitrationRequest dl r).1 = dl := by simp [arbitrationRequest]; omega

/-! ## Anexo arts. 74-76 — coimas -/

inductive Who | singular | colectiva
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 129/1998 [anexo] art. 74 n.º 1 a)-b) (vigor 2002-01-01). Unauthorised transmission to third parties:
249,40 €–997,60 € (natural), 997,60 €–14 963,94 € (legal person). -/
def art74 : Who → Frame
  | .singular => ⟨24940, 99760⟩
  | .colectiva => ⟨99760, 1496394⟩

/-- Source: DL 129/1998 [anexo] art. 75 n.º 1 (vigor 2002-01-01). Falsification and the other conducts a)-e):
249,40 €–2 493,99 € (natural), 1 496,39 €–14 963,94 € (legal person). -/
def art75 : Who → Frame
  | .singular => ⟨24940, 249399⟩
  | .colectiva => ⟨149639, 1496394⟩

/-- Source: DL 129/1998 [anexo] art. 76 n.º 1 (vigor 2002-01-01). Other contra-ordenações a)-e): same frames as art. 75. -/
def art76 : Who → Frame
  | .singular => ⟨24940, 249399⟩
  | .colectiva => ⟨149639, 1496394⟩

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). If the law does not distinguish dolo from negligence
in the maximum, negligence "só pode ser sancionado até metade daquele montante" (exact half, in cents, floored). -/
def rgcoNegligenceMax (hi : Cents) : Cents := hi / 2

/-- Source: DL 129/1998 [anexo] art. 74 n.º 2 (vigor 2002-01-01). "A negligência é punível nos termos gerais": the
art. 74 frame with the maximum halved under RGCO art. 17 n.º 4. -/
def art74Negligent (w : Who) : Frame := ⟨(art74 w).lo, rgcoNegligenceMax (art74 w).hi⟩

/-- Every frame, including the negligent ones, is non-empty. -/
theorem frames_nonempty (w : Who) :
    (art74 w).lo ≤ (art74 w).hi ∧ (art75 w).lo ≤ (art75 w).hi ∧ (art76 w).lo ≤ (art76 w).hi ∧
    (art74Negligent w).lo ≤ (art74Negligent w).hi := by
  cases w <;> decide

/-- Note: the natural-person maximum of art. 74 equals the legal-person minimum. -/
theorem art74_nat_max_eq_col_min : (art74 .singular).hi = (art74 .colectiva).lo := rfl

/-- The legal-person maximum is common to arts. 74-76; the art. 74 natural frame lies inside the art. 75 one. -/
theorem shared_col_max_and_nesting :
    (art74 .colectiva).hi = (art75 .colectiva).hi ∧ (art75 .colectiva).hi = (art76 .colectiva).hi ∧
    (art75 .singular).lo ≤ (art74 .singular).lo ∧ (art74 .singular).hi ≤ (art75 .singular).hi := by decide

/-- For a negligent legal person the art. 74 frame is 997,60 €–7 481,97 €. -/
theorem art74_negligent_colectiva : art74Negligent .colectiva = ⟨99760, 748197⟩ := by decide

end Law.Acts.DL_129_1998.P007
