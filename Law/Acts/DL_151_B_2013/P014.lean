import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Counting

/-!
# DL 151-B/2013 (regime jurídico da AIA), batch 014

## Articles formalized
26 (pós-avaliação: 30-day pronouncement of the AIA authority when the decision may condition the project, 10 days
for consulted entities, tacit approval; the proponent's duties), 27 (audits: one during construction, one three
years after the start of exploitation, by qualified verifiers), 30 (documents to publish within 5 days, who
publishes, which are also available at CCDR / câmaras), 31-C (EAAC corridor procedure: 3 / 15 / 2 / 3 days,
consultation of 30 or 15 days, pronouncements in 80 days minus 15 with AAE, notification in 100 days, tacit
approval), 31-D (4-year binding effect; AIA within validity), 31-E (extension: 40 days, single request for elements,
refusal on default, tacit approval), 33 (30 days for the affected State; no tacit approval when it participates),
34 (consultation period of at most three months; documents to send), 39 (classification of the offences, frames
from Lei 50/2006 art. 22, publicity above half the maximum).

## Modelling choices and readings
* Day counts are abstract day indices; the statute writes "dias" and no counting rule is applied. Year periods
  (27 n.º 2, 31-D n.º 1) use `Law.Prazos.addMonths` (CC 279 c)).
* 26 n.º 7: tacit approval needs the condition of n.º 5 ("Caso a decisão ... possa condicionar ..."), an input.
* 27 n.º 2 "outra três anos após o início da entrada em exploração": read as an audit dated on or after the third
  anniversary (exact date "nos termos a definir pela autoridade de AIA").
* 31-C: submission (13) and receipt (9, 11) are separate inputs with `submitted ≤ received`.
* 31-E: the period of extension is not stated; it is an input. No suspension of the 40 days is stated (none read).
* 33 n.º 4 "Na situação prevista no número anterior" is read as a declaration made within the 30 days.
* 39: the frame is `Law.Coimas.Ambiente.t15` (art. 22 of Lei 50/2006, not redefined); the "coima abstrata" of
  n.º 6 is the unmodified table maximum. 39 n.º 6 "previstas nos n.os 1 e 2": n.º 1 creates no offence, so only the
  muito graves of n.º 2 qualify.

## Findings
* `art31C_tacit_inside_notification_window`, `art31C_tacit_when_pronouncements_due`: depends on the
  reading. Art. 31-C n.º 13 gives tacit approval when the decision «não seja notificada no prazo
  referido no n.º 9, contado desde a data da submissão do pedido». N.º 9 is the period of 80 days
  (65 with AAE, n.º 12) for the pronouncements of the entities; the decision «é notificada pela APA,
  I. P., ao proponente no prazo máximo de 100 dias» (n.º 11). Same text in the DL 11/2023
  republication (`anexo12` art. 31-C).
  - the period is the one of n.º 9, as written: tacit approval comes by the end of the period in
    which the entities pronounce, before APA can draft the proposal of n.º 10 and while it still has
    20 or 35 days to notify;
  - the reference is to the period for the notification, which is the one of n.º 11: tacit approval
    comes only after the 100 days. No defect but the wrong number.
* 39 n.º 3 e) «medidas adicionais impostas pela autoridade de AIA nos termos do n.º 6 do artigo
  26.º» and n.º 4 b) «dados do projeto solicitados nos termos do n.º 5 do artigo 26.º»: in art. 26
  in force, n.º 5 is the authority's own pronouncement («deve emitir pronúncia sobre os mesmos no
  prazo de 30 dias») and n.º 6 the entities' 10-day period; the data duty is in n.º 8 and the
  additional measures («medidas adicionais») in n.º 9. Both references name numbers that do not
  contain what the alínea describes. Art. 39 has the same text in `DL 11/2023 [anexo12]`, whose art.
  26 has the same n.os 5-9. `art26In2017` records the numbering of an earlier text (`DL 152-B/2017
  [anexo2]`), in which n.º 5 was the data/access duty and n.º 6 the additional measures. The literal
  effect that these offences designate nothing (`art39_3e_literal_empty`, `art39_4b_literal_empty`)
  is not taken: the alíneas describe the conduct.

## Notes (not findings)
* DB artefact: the consolidated art. 39 (vigor 2018-01-01) has n.º 2 d) «não cumprimento das medidas ... n.º 5 do
  artigo 21.º» and n.º 3 d) «... n.º 3 do artigo 21.º», while both republications (DL 152-B/2017 anexo2, DL 11/2023
  anexo12) have n.º 2 d) = execution with a lapsed conformity decision and n.º 3 d) = n.º 5 of art. 21. The
  consolidated text is encoded (as `show` gives it) and the republished 2 d) is added as `execCaducatedConformity`.
* 31-C timeline: with the elements requested on day 17 (15 + 2) and a delivery period `d` fixed by APA, the
  consultation ends by the n.º 9 deadline in the worst case iff `d ≤ 30`, with or without AAE
  (`art31C_consult_fits_iff`). The statute does not bound `d` nor suspend the periods.
* 31-E: if APA fixes an elements period ending after day 40, tacit approval (n.º 7) arrives before the refusal of
  n.º 6 can (`art31E_tacit_precedes_default`); depends on APA's choice, so not claimed.
* 26 n.º 6: the entities' 10 days fit inside the authority's 30 only if APA asks by day 20 (`art26_entity_fits`).

## Left out
26 n.ºs 1, 2, 4, 9, 10 and 31-D n.ºs 2, 3, 5 (competence and qualitative duties), 30 n.ºs 3, 5 (availability with
no condition), 34 n.ºs 3–4 (transmission). Art. 44 is triaged (reference to Lei 50/2006 arts. 70 and 73).
-/

namespace Law.Acts.DL_151_B_2013.P014

open Law.Coimas.Ambiente

/-! ## Art. 26 — pós-avaliação -/

/-- Source: DL 151-B/2013 [decreto] art. 26 n.º 5 (vigor 2023-02-11). The AIA authority must pronounce within 30
days of the proponent's submission, when the decision may condition construction, exploitation or deactivation. -/
def art26Deadline (submitted : Nat) : Nat := submitted + 30

/-- Source: DL 151-B/2013 [decreto] art. 26 n.º 6 (vigor 2023-02-11). Consulted entities reply within at most 10
days after the authority's request. -/
def art26EntityDeadline (requested : Nat) : Nat := requested + 10

/-- Source: DL 151-B/2013 [decreto] art. 26 n.º 7 (vigor 2023-02-11). Tacit approval when, in the case of n.º 5,
the authority has not pronounced by the 30th day after submission (`pronounced`: day of the pronouncement). -/
def art26Tacit (mayCondition : Bool) (submitted today : Nat) (pronounced : Option Nat) : Bool :=
  mayCondition && decide (art26Deadline submitted < today) &&
    (match pronounced with
     | some p => decide (art26Deadline submitted < p)
     | none => true)

/-- Source: DL 151-B/2013 [decreto] art. 26 n.ºs 3 e 8 (vigor 2023-02-11). Duties of the proponent in
pós-avaliação: comply with the DIA / conformity conditions and monitor, send the reports, supply the data
requested and give access to the sites. -/
structure ProponentConduct where
  compliesConditions : Bool
  monitors : Bool
  sendsReports : Bool
  suppliesRequestedData : Bool
  givesAccess : Bool

def art26ProponentCompliant (c : ProponentConduct) : Bool :=
  c.compliesConditions && c.monitors && c.sendsReports && c.suppliesRequestedData && c.givesAccess

/-- The entities' reply fits inside the authority's 30 days exactly when the authority asks by day 20. -/
theorem art26_entity_fits (s r : Nat) (h : s ≤ r) :
    art26EntityDeadline r ≤ art26Deadline s ↔ r ≤ s + 20 := by
  unfold art26EntityDeadline art26Deadline; omega

/-- No tacit approval when the decision cannot condition the project. -/
theorem art26_no_tacit_without_condition (s t : Nat) (p : Option Nat) : art26Tacit false s t p = false := by
  simp [art26Tacit]

/-- Content of each number of art. 26 as in force (2023) and in the 2017 republication, by what it imposes. -/
inductive Art26Content
  | competence | scope | proponentReports | forwarding
  | authorityPronouncement | entityPeriod | tacitApproval
  | dataAndAccess | additionalMeasures | publicInput | none
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 26 n.ºs 1–10 (vigor 2023-02-11). What each number of art. 26 in force
contains (n.º 5 pronouncement in 30 days, n.º 6 entities' 10 days, n.º 8 data and access, n.º 9 additional
measures). -/
def art26Now : Nat → Art26Content
  | 1 => .competence | 2 => .scope | 3 => .proponentReports | 4 => .forwarding
  | 5 => .authorityPronouncement | 6 => .entityPeriod | 7 => .tacitApproval
  | 8 => .dataAndAccess | 9 => .additionalMeasures | 10 => .publicInput | _ => .none

/-- Source: DL 152-B/2017 [anexo2] art. 26 n.ºs 1–7 (vigor 2017-12-11). The 2017 republication: n.º 5 data and
access, n.º 6 additional measures. -/
def art26In2017 : Nat → Art26Content
  | 1 => .competence | 2 => .scope | 3 => .proponentReports | 4 => .forwarding
  | 5 => .dataAndAccess | 6 => .additionalMeasures | 7 => .publicInput | _ => .none

/-! ## Art. 27 — auditorias -/

/-- Source: DL 151-B/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The second audit is due three years after
the start of exploitation. -/
def art27SecondAuditFrom (startExploitation : Date) : Date := Law.Prazos.addMonths startExploitation 36

/-- An audit: its date and whether the verifier is qualified by APA (n.º 3). -/
structure Audit where
  date : Date
  qualifiedVerifier : Bool

/-- Source: DL 151-B/2013 [decreto] art. 27 n.ºs 1–3 (vigor 1900-01-01). When the authority requests audits, one
must be held during construction and another three years after the start of exploitation, both by verifiers
qualified by APA. -/
def art27Compliant (requested : Bool) (constrStart constrEnd startExpl : Date) (audits : List Audit) : Bool :=
  !requested ||
    (audits.any (fun a => a.qualifiedVerifier && decide (constrStart ≤ a.date) && decide (a.date ≤ constrEnd)) &&
     audits.any (fun a => a.qualifiedVerifier && decide (art27SecondAuditFrom startExpl ≤ a.date)))

/-! ## Art. 30 — divulgação -/

/-- The documents of art. 30 n.º 1 a)–n). -/
inductive Doc
  | a_screening | b_dispensa | c_pda | d_pdaDecision | e_eia | f_nonconformityEIA | g_consultReports
  | h_opinions | i_dia | j_recape | l_conformityDecision | m_licence | n_monitoring
  deriving DecidableEq, Repr

def allDocs : List Doc :=
  [.a_screening, .b_dispensa, .c_pda, .d_pdaDecision, .e_eia, .f_nonconformityEIA, .g_consultReports,
   .h_opinions, .i_dia, .j_recape, .l_conformityDecision, .m_licence, .n_monitoring]

/-- Source: DL 151-B/2013 [decreto] art. 30 n.º 1 (vigor 2018-01-01). Mandatory publication in the balcão único
within five days. The PDA (c) only when it was subject to public consultation. -/
def art30MustPublish (d : Doc) (pdaConsulted : Bool) : Bool :=
  match d with
  | .c_pda => pdaConsulted
  | _ => true

def art30Deadline (produced : Nat) : Nat := produced + 5

inductive Publisher | aiaAuthority | licensingEntity deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 30 n.º 2 (vigor 2018-01-01). The AIA authority publishes, except the
licensing / authorization decision (m), published by the licensing entity. -/
def art30Publisher : Doc → Publisher
  | .m_licence => .licensingEntity
  | _ => .aiaAuthority

/-- Source: DL 151-B/2013 [decreto] art. 30 n.º 4 (vigor 2018-01-01). After the procedure, documents c) to e) and
g) to j) are also available at the CCDR and câmaras municipais. -/
def art30AtCCDR : Doc → Bool
  | .c_pda | .d_pdaDecision | .e_eia | .g_consultReports | .h_opinions | .i_dia | .j_recape => true
  | _ => false

/-- The decisions on screening, dispensa, EIA nonconformity, conformity, the licence and the monitoring reports
are never available at CCDR / câmaras. -/
theorem art30_not_at_ccdr :
    allDocs.filter (fun d => !art30AtCCDR d) =
      [.a_screening, .b_dispensa, .f_nonconformityEIA, .l_conformityDecision, .m_licence, .n_monitoring] := by
  decide

/-! ## Art. 31-C — análise ambiental de corredores (EAAC) -/

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 5 (vigor 2023-02-11). Conference constituted within 3 days of
receipt of the EAAC. -/
def art31CConference (received : Nat) : Nat := received + 3

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.ºs 6–7 (vigor 2023-02-11). Need for elements identified within 15
days; APA requests them, once, within 2 days of that period. -/
def art31CElementsRequestBy (received : Nat) : Nat := received + 15 + 2

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 8 (vigor 2023-02-11). Consultation promoted within 3 days of
receipt of the elements, for at most 30 days, or 15 days when there was AAE. -/
def art31CConsultMax (aae : Bool) : Nat := if aae then 15 else 30

def art31CConsultStartBy (elementsReceived : Nat) : Nat := elementsReceived + 3

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.ºs 9 e 12 (vigor 2023-02-11). Pronouncements of the conference
entities within at most 80 days of receipt, reduced by 15 days when there was AAE. -/
def art31CN9Period (aae : Bool) : Nat := if aae then 80 - 15 else 80

def art31CPronounceBy (received : Nat) (aae : Bool) : Nat := received + art31CN9Period aae

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 11 (vigor 2023-02-11). Decision notified within at most 100 days
of receipt of the EAAC. -/
def art31CNotifyBy (received : Nat) : Nat := received + 100

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 13 (vigor 2023-02-11). Literal reading: tacit approval when the
decision is not notified within the period of n.º 9, counted from the submission. -/
def art31CTacitLiteral (submitted : Nat) (aae : Bool) (notified : Option Nat) (today : Nat) : Bool :=
  let lim := submitted + art31CN9Period aae
  decide (lim < today) && (match notified with | some n => decide (lim < n) | none => true)

/-- Alternative reading of n.º 13: the period meant is the 100 days of n.º 11. -/
def art31CTacitN11 (submitted : Nat) (notified : Option Nat) (today : Nat) : Bool :=
  let lim := submitted + 100
  decide (lim < today) && (match notified with | some n => decide (lim < n) | none => true)

/-- Finding that depends on the reading: if the period of n.º 13 is the one of n.º 9, a notification
made on the last day allowed by n.º 11 comes after tacit approval has already occurred, with or
without AAE. If it is the one of n.º 11, a notification on day 100 is in time. -/
theorem art31C_tacit_inside_notification_window (s r : Nat) (aae : Bool) (h : s ≤ r) :
    art31CTacitLiteral s aae (some (art31CNotifyBy r)) (art31CNotifyBy r) = true ∧
    art31CTacitN11 s (some (s + 100)) (s + 100) = false := by
  cases aae <;> simp [art31CTacitLiteral, art31CTacitN11, art31CNotifyBy, art31CN9Period] <;> omega

/-- Finding that depends on the reading: if the period of n.º 13 is the one of n.º 9, the tacit
deadline never comes after the entities' own pronouncement deadline, so approval is deemed given
before APA has any time to prepare the proposal of n.º 10. No such effect if it is the one of
n.º 11. -/
theorem art31C_tacit_when_pronouncements_due (s r : Nat) (aae : Bool) (h : s ≤ r) :
    s + art31CN9Period aae ≤ art31CPronounceBy r aae ∧ art31CPronounceBy r aae < art31CNotifyBy r := by
  cases aae <;> simp [art31CPronounceBy, art31CNotifyBy, art31CN9Period] <;> omega

/-- Worst case: elements requested on day 17, delivered at the end of the `d`-day period fixed by APA,
consultation opened 3 days later and run for its maximum length. It ends by the n.º 9 deadline iff `d ≤ 30`,
whether or not there was AAE. -/
theorem art31C_consult_fits_iff (r d : Nat) (aae : Bool) :
    art31CConsultStartBy (art31CElementsRequestBy r + d) + art31CConsultMax aae ≤ art31CPronounceBy r aae ↔
      d ≤ 30 := by
  cases aae <;> simp [art31CConsultStartBy, art31CElementsRequestBy, art31CConsultMax, art31CPronounceBy,
    art31CN9Period] <;> omega

/-! ## Art. 31-D / 31-E — validity and extension -/

/-- Source: DL 151-B/2013 [decreto] art. 31-D n.ºs 1 e 4 (vigor 2023-02-11). The decision binds for four years
from notification (plus any extension granted under 31-E, in months); an AIA of a project in an approved corridor
may be submitted at the execution-project stage during that validity. -/
def art31DValidUntil (notified : Date) (extensionMonths : Nat) : Date :=
  Law.Prazos.addMonths notified (48 + extensionMonths)

def art31DAiaAllowed (notified : Date) (extensionMonths : Nat) (submission : Date) : Bool :=
  decide (notified ≤ submission) && decide (submission ≤ art31DValidUntil notified extensionMonths)

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.ºs 2–3 (vigor 2023-02-11). The extension may be granted only if
the conditions are maintained and the request carries the justification and the demonstration. -/
def art31EMayGrant (conditionsMaintained justified demonstrated : Bool) : Bool :=
  conditionsMaintained && justified && demonstrated

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.º 4 (vigor 2023-02-11). Decision within 40 days of the request. -/
def art31EDeadline (requested : Nat) : Nat := requested + 40

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.º 6 (vigor 2023-02-11). Refusal when the period for the
elements requested (once, n.º 5) ends without them and without a request for its extension. -/
def art31EDefaultRefusal (elemsDeadline today : Nat) (delivered extensionAsked : Bool) : Bool :=
  decide (elemsDeadline < today) && !delivered && !extensionAsked

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.º 7 (vigor 2023-02-11). Tacit approval when APA's decision is not
notified within the 40 days. -/
def art31ETacit (requested today : Nat) (notified : Option Nat) : Bool :=
  decide (art31EDeadline requested < today) &&
    (match notified with | some n => decide (art31EDeadline requested < n) | none => true)

/-- If APA fixes an elements period ending after day 40 and does not decide, tacit approval occurs on a day on
which the default refusal of n.º 6 is not yet available. -/
theorem art31E_tacit_precedes_default (q e : Nat) (he : art31EDeadline q < e) :
    art31ETacit q (art31EDeadline q + 1) none = true ∧
    art31EDefaultRefusal e (art31EDeadline q + 1) false false = false := by
  simp [art31ETacit, art31EDefaultRefusal]; unfold art31EDeadline at *; omega

/-! ## Arts. 33–34 — transboundary impacts -/

/-- Source: DL 151-B/2013 [decreto] art. 33 n.º 1 (vigor 2023-10-11). The affected State is notified at the
latest by the publicity of the AIA procedure (art. 15). -/
def art33NotificationTimely (notified publicity : Nat) : Bool := decide (notified ≤ publicity)

/-- Source: DL 151-B/2013 [decreto] art. 33 n.ºs 3–4 (vigor 2023-10-11). The State may declare within 30 days of
the notification that it wishes to participate; then there is no tacit approval in the procedure. -/
def art33Participates (notified : Nat) (declared : Option Nat) : Bool :=
  match declared with
  | some d => decide (notified ≤ d) && decide (d ≤ notified + 30)
  | none => false

def art33TacitAvailable (notified : Nat) (declared : Option Nat) : Bool := !art33Participates notified declared

/-- Source: DL 151-B/2013 [decreto] art. 34 n.º 2 (vigor 2023-10-11). The period granted to the affected State to
consult its entities and public is at most three months. -/
def art34PeriodOk (grantedMonths : Nat) : Bool := decide (grantedMonths ≤ 3)

/-- Source: DL 151-B/2013 [decreto] art. 34 n.º 1 (vigor 2023-10-11). Alíneas of annex VI whose elements are sent
to the participating State (with the project, the EIA and the RNT). -/
def art34AnnexVIItems : List Char := ['a', 'b', 'd', 'f', 'h', 'i', 'j', 'l', 'm', 'n', 'o', 'p', 'r']

/-! ## Art. 39 — contraordenações -/

/-- The offences of art. 39 n.ºs 2–4 (consolidated text; `execCaducatedConformity` is n.º 2 d) of the
republications). -/
inductive Offence
  | execNoDIA | execNoConformity | execDIACaducated | breachConformity21_5 | execCaducatedConformity
  | breachDispensa | breachDIAContent | breachDIAConditions | breachConformity21_3 | breachAdditional26_6
  | noAudit
  | noReports | noData26_5 | obstructAccess
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 39 n.ºs 1–4 (vigor 2018-01-01). Class of each offence: n.º 2 muito
grave, n.º 3 grave, n.º 4 leve. -/
def art39Class : Offence → Grav
  | .execNoDIA | .execNoConformity | .execDIACaducated | .breachConformity21_5 | .execCaducatedConformity => .mg
  | .breachDispensa | .breachDIAContent | .breachDIAConditions | .breachConformity21_3
  | .breachAdditional26_6 | .noAudit => .grave
  | .noReports | .noData26_5 | .obstructAccess => .leve

/-- Source: DL 151-B/2013 [decreto] art. 39 n.ºs 1 e 5 (vigor 2018-01-01). The coima frame is that of Lei 50/2006
art. 22 for the class; negligence is punishable (frame by culpa). -/
def art39Frame (o : Offence) (w : Who) (c : Cul) : Frame := t15 (art39Class o) w c

/-- Source: DL 151-B/2013 [decreto] art. 39 n.º 6 (vigor 2018-01-01). Publicity of the conviction is possible for
offences of n.º 2 when the concrete coima exceeds half the abstract maximum. -/
def art39PublicityAllowed (o : Offence) (w : Who) (c : Cul) (coima : Nat) : Bool :=
  art39Class o == .mg && decide ((art39Frame o w c).hi < 2 * coima)

/-- The publicity threshold lies strictly inside every muito grave frame: it is neither automatic nor
unreachable. -/
theorem art39_publicity_inside_frame :
    ∀ w ∈ allW, ∀ c ∈ allC, 2 * (t15 .mg w c).lo < (t15 .mg w c).hi := by decide

/-- The provision of art. 26 that each offence of n.ºs 3 e) and 4 b) designates. -/
def art39Cites : Offence → Option Nat
  | .breachAdditional26_6 => some 6
  | .noData26_5 => some 5
  | .noReports => some 3
  | _ => none

/-- In the 2017 text n.º 6 of art. 26 imposed the additional measures; in force it is the entities'
10-day period and the measures are in n.º 9, so the number cited by 39 n.º 3 e) no longer holds
them. -/
theorem art39_3e_literal_empty :
    art26In2017 6 = .additionalMeasures ∧ art26Now 6 = .entityPeriod ∧ art26Now 9 = .additionalMeasures := by
  decide

/-- In the 2017 text n.º 5 of art. 26 was the data duty; in force it is the authority's own
pronouncement and the duty is in n.º 8, so the number cited by 39 n.º 4 b) no longer holds it. -/
theorem art39_4b_literal_empty :
    art26In2017 5 = .dataAndAccess ∧ art26Now 5 = .authorityPronouncement ∧ art26Now 8 = .dataAndAccess := by
  decide

end Law.Acts.DL_151_B_2013.P014
