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
* Days are day indices on the calendar `C`. Year periods (27 n.º 2, 31-D n.º 1) use
  `Law.Prazos.addMonths`.
* General rule, art. 46 (vigor 2018-01-01): «Os prazos previstos no presente decreto-lei contam-se
  nos termos previstos no CPA.» By DL 4/2015 [anexo] art. 87, the day of the event is not counted
  (b)), the period is suspended on Saturdays, Sundays and holidays (c)), and an end on a day on
  which the service is closed moves to the next working day (f)). The periods in days of arts. 26,
  30, 31-C, 31-E and 33 are counted by `cpaEnd C false`.
* The rest is not counted that way. 27 n.º 2 and 31-D n.º 1 have more than six months, so Saturdays,
  Sundays and holidays are included (87 d)); neither is a period for an act before a service (one is
  the date from which the audit is held, the other a term of validity), so the end is not
  transferred and may be a Sunday or a holiday. 34 n.º 2 only caps the period granted to another
  State, in months.
* 26 n.º 7: tacit approval needs the condition of n.º 5 ("Caso a decisão ... possa condicionar ..."), an input.
* 27 n.º 2 "outra três anos após o início da entrada em exploração": read as an audit dated on or after the third
  anniversary (exact date "nos termos a definir pela autoridade de AIA"). The text gives no last day
  for it: `art27Compliant` asks for it from the day after the anniversary. The other reading: it is
  late only after the date that the authority sets. The first audit is asked for once the
  construction has ended.
* 31-C n.º 7: the 2 days run «a contar do prazo estabelecido no número anterior», read as two
  periods in sequence, each with its own end (`art31CElementsRequestBy`). The consultation of n.º 8
  is counted as a period in days as well.
* 31-C: submission (13) and receipt (9, 11) are separate inputs with `submitted ≤ received`.
* 31-E: the period of extension is not stated; it is an input. No suspension of the 40 days is stated (none read).
* 31-E n.os 6 and 7: when the elements are not delivered in time «o pedido de prorrogação é
  indeferido», so there is no tacit approval if their period ends by the last of the 40 days. The
  other reading: n.º 7 looks only at the notification of a decision, and the request is granted all
  the same (`art31ETacit` with `none` for the elements).
* 33 n.º 4 "Na situação prevista no número anterior" is read as a declaration made within the 30 days.
* 39 n.os 2 d) and 3 d): the database text (vigor 2018-01-01) makes the breach of the measures of
  art. 21 n.º 5 muito grave («O não cumprimento das medidas fixadas na decisão sobre a conformidade
  ambiental do projeto de execução nos termos do n.º 5 do artigo 21.º»), and `art39Class` follows
  it. The republication of DL 11/2023 (anexo XII), the latest official text, has that conduct in n.º
  3 d), grave, and in n.º 2 d) the execution of a project whose conformity decision «tenha caducado»
  (`art39ClassRepublished`, `art39LapsedConformityRepublished`). Not a finding: the consolidation
  differs from the official text.
* 39: the frame is `Law.Coimas.Ambiente.t15` (art. 22 of Lei 50/2006, not redefined); the "coima abstrata" of
  n.º 6 is the unmodified table maximum. 39 n.º 6 "previstas nos n.os 1 e 2": n.º 1 creates no offence, so only the
  muito graves of n.º 2 qualify.

## Findings
* `art31C_tacit_literal_before_notification_end`, `art31C_n9_end_before_notification_end`: art. 31-C
  n.º 13 gives tacit approval when the decision «não seja notificada no prazo referido no n.º 9,
  contado desde a data da submissão do pedido». N.º 9 has no period for a notification: its 80 days
  (65 with AAE, n.º 12) are for the pronouncements of the entities. The decision «é notificada pela
  APA, I. P., ao proponente no prazo máximo de 100 dias» (n.º 11). Only the wrong reference is
  claimed. The same text is in the DL 11/2023 republication (`anexo12` art. 31-C). That approval is
  tacit after 80 days is not claimed: the period for the notification is that of n.º 11, and before
  its end the decision is not late.
* 39 n.º 3 e) «medidas adicionais impostas pela autoridade de AIA nos termos do n.º 6 do artigo
  26.º» and n.º 4 b) «dados do projeto solicitados nos termos do n.º 5 do artigo 26.º»: in art. 26
  in force, n.º 5 is the authority's own pronouncement («deve emitir pronúncia sobre os mesmos no
  prazo de 30 dias») and n.º 6 the entities' 10-day period; the data duty is in n.º 8 and the
  additional measures («medidas adicionais») in n.º 9. Both references name numbers that do not
  contain what the alínea describes. Art. 39 has the same text in `DL 11/2023 [anexo12]`, whose art.
  26 has the same n.os 5-9. `art26In2017` records the numbering of an earlier text (`DL 152-B/2017
  [anexo2]`), in which n.º 5 was the data/access duty and n.º 6 the additional measures; that act is
  no longer in the database, so its text could not be checked again. Only the change of number is
  claimed (`art39_3e_number_moved`, `art39_4b_number_moved`): the alíneas describe the conduct, so
  the offences are not empty.

## Notes (not findings)
* 31-C timeline: with the elements requested at the end of the 15 + 2 days and a delivery period of
  `d` working days fixed by APA, the consultation ends by the n.º 9 deadline in the worst case iff
  `d ≤ 30`, with or without AAE (`art31C_consult_fits_iff`, on a calendar without tolerância de
  ponto). The statute does not bound `d`, nor suspend the periods while the elements are awaited.
* 31-E: if APA fixes an elements period ending after the 40 days, tacit approval (n.º 7) arrives
  before the refusal of n.º 6 can (`art31E_tacit_precedes_default`); depends on APA's choice, so not
  claimed.
* 26 n.º 6: the entities' 10 days fit inside the authority's 30 if it asks by the 20th working day
  (`art26_entity_fits`), and not if it asks on the 21st or later (`art26_entity_does_not_fit`).

## Left out
26 n.ºs 1, 2, 4, 9, 10 and 31-D n.ºs 2, 3, 5 (competence and qualitative duties; 26 n.º 1 also has
the proponent tell the authority the dates of each phase, with no period), 30 n.ºs 3, 5
(availability with no condition), 31-C n.os 1 to 4 and 10 (who may submit the EAAC, its content and
channel, the draft decision), 33 n.os 2 and 5 (content and channel of the notices), 34 n.ºs 3–4
(transmission), 39 n.º 5 on attempts (punishable «nos termos da Lei n.º 50/2006», whose rule is not
in the batch). Art. 44 is triaged (reference to Lei 50/2006 arts. 70 and 73).
-/

namespace Law.Acts.DL_151_B_2013.P014

open Law.Coimas.Ambiente
open Law.Prazos (Cal cpaEnd roll addC addC_add addC_mono_k addC_mono_s addC_strict addC_lt
  firstFrom_mono roll_mono roll_self)

/-! ## Art. 46 — counting of periods -/

/-- `cpaEnd` for a period of up to six months: the days counted are working days, and the end moves
to a day on which the service is open. -/
theorem cpaEnd_false (C : Cal) (s n : Nat) :
    cpaEnd C false s n = roll C.opn (addC C.biz s n) := by
  simp [cpaEnd]

/-- A later start never brings the end forward. -/
theorem cpaEnd_mono_s (C : Cal) {s s' : Nat} (h : s ≤ s') (n : Nat) :
    cpaEnd C false s n ≤ cpaEnd C false s' n := by
  rw [cpaEnd_false, cpaEnd_false]
  exact roll_mono C.opn (addC_mono_s C.biz h n)

/-- A longer period never ends earlier. -/
theorem cpaEnd_mono_n (C : Cal) (s : Nat) {n n' : Nat} (h : n ≤ n') :
    cpaEnd C false s n ≤ cpaEnd C false s n' := by
  rw [cpaEnd_false, cpaEnd_false]
  exact roll_mono C.opn (addC_mono_k C.biz s h)

/-- Without tolerância de ponto the end always falls on a working day and is not transferred. -/
theorem cpaEnd_eq_addC (C : Cal) (hC : ∀ z, C.tol z = false) (hA : Law.Prazos.Adequate C.biz)
    (s : Nat) {n : Nat} (hn : 1 ≤ n) : cpaEnd C false s n = addC C.biz s n := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  exact Law.Prazos.cpa_transfer_idle C hC hA s m

/-! ## Art. 26 — pós-avaliação -/

/-- Source: DL 151-B/2013 [decreto] art. 26 n.º 5 (vigor 2023-02-11) and art. 46 (vigor 2018-01-01).
The AIA authority must pronounce within 30 days of the proponent's submission, when the decision may
condition construction, exploitation or deactivation. -/
def art26Deadline (C : Cal) (submitted : Nat) : Nat := cpaEnd C false submitted 30

/-- Source: DL 151-B/2013 [decreto] art. 26 n.º 6 (vigor 2023-02-11) and art. 46 (vigor 2018-01-01).
Consulted entities reply within at most 10 days after the authority's request. -/
def art26EntityDeadline (C : Cal) (requested : Nat) : Nat := cpaEnd C false requested 10

/-- Source: DL 151-B/2013 [decreto] art. 26 n.º 7 (vigor 2023-02-11) and art. 46 (vigor 2018-01-01).
Tacit approval when, in the case of n.º 5, the authority has not pronounced by the end of the 30
days after submission (`pronounced`: day of the pronouncement). -/
def art26Tacit (C : Cal) (mayCondition : Bool) (submitted today : Nat)
    (pronounced : Option Nat) : Bool :=
  mayCondition && decide (art26Deadline C submitted < today) &&
    (match pronounced with
     | some p => decide (art26Deadline C submitted < p)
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

/-- Source: DL 151-B/2013 [decreto] art. 26 n.os 3 and 8 (vigor 2023-02-11). Whether the proponent
meets all those duties. -/
def art26ProponentCompliant (c : ProponentConduct) : Bool :=
  c.compliesConditions && c.monitors && c.sendsReports && c.suppliesRequestedData && c.givesAccess

/-- The entities' reply fits inside the authority's 30 days when the authority asks by the 20th
working day. -/
theorem art26_entity_fits (C : Cal) (s r : Nat) (h : r ≤ addC C.biz s 20) :
    art26EntityDeadline C r ≤ art26Deadline C s := by
  have h30 : addC C.biz s 30 = addC C.biz (addC C.biz s 20) 10 := addC_add C.biz s 20 10
  unfold art26EntityDeadline art26Deadline
  rw [cpaEnd_false, cpaEnd_false, h30]
  exact roll_mono C.opn (addC_mono_s C.biz h 10)

/-- It does not fit when the authority asks on the 21st working day or later (on a calendar without
tolerância de ponto, which can only delay both ends to the same day). -/
theorem art26_entity_does_not_fit (C : Cal) (hC : ∀ z, C.tol z = false)
    (hA : Law.Prazos.Adequate C.biz) (s r : Nat) (h : addC C.biz s 21 ≤ r) :
    art26Deadline C s < art26EntityDeadline C r := by
  unfold art26Deadline art26EntityDeadline
  rw [cpaEnd_eq_addC C hC hA s (by decide), cpaEnd_eq_addC C hC hA r (by decide)]
  have h31 : addC C.biz s 31 = addC C.biz (addC C.biz s 21) 10 := addC_add C.biz s 21 10
  have h1 := addC_mono_s C.biz h 10
  have h2 : addC C.biz s 30 < addC C.biz s 31 := addC_lt C.biz s 30
  omega

/-- No tacit approval when the decision cannot condition the project. -/
theorem art26_no_tacit_without_condition (C : Cal) (s t : Nat) (p : Option Nat) :
    art26Tacit C false s t p = false := by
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

/-- Source: DL 151-B/2013 [decreto] art. 27 n.os 2 and 3 (vigor 1900-01-01). The audit held during
the construction, by a verifier qualified by APA, once the construction has ended (`none`: it has
not). -/
def art27FirstAuditOk (constrStart : Date) (constrEnd : Option Date) (audits : List Audit)
    (today : Date) : Bool :=
  constrEnd.all fun fim =>
    decide (today ≤ fim) || audits.any fun audit =>
      audit.qualifiedVerifier && decide (constrStart ≤ audit.date) && decide (audit.date ≤ fim)

/-- Source: DL 151-B/2013 [decreto] art. 27 n.os 2 and 3 (vigor 1900-01-01). The audit held three
years after the start of exploitation, by a verifier qualified by APA, once those years have passed
(`none`: exploitation has not started). -/
def art27SecondAuditOk (startExpl : Option Date) (audits : List Audit) (today : Date) : Bool :=
  startExpl.all fun start =>
    decide (today ≤ art27SecondAuditFrom start) || audits.any fun audit =>
      audit.qualifiedVerifier && decide (art27SecondAuditFrom start ≤ audit.date) &&
        decide (audit.date ≤ today)

/-- Source: DL 151-B/2013 [decreto] art. 27 n.os 1 to 3 (vigor 1900-01-01). When the authority
requests audits, the proponent complies `today` if neither of the two is missing. -/
def art27Compliant (requested : Bool) (constrStart : Date) (constrEnd startExpl : Option Date)
    (audits : List Audit) (today : Date) : Bool :=
  !requested || (art27FirstAuditOk constrStart constrEnd audits today &&
    art27SecondAuditOk startExpl audits today)

/-- Construction audited and exploitation started on 5 January 2026: nothing is missing in December
2026, nor on 5 January 2029; the second audit is missing from the next day. -/
example :
    let audits : List Audit := [⟨⟨2025, 6, 2⟩, true⟩]
    [(⟨2026, 12, 15⟩ : Date), ⟨2029, 1, 5⟩, ⟨2029, 1, 6⟩].map
      (art27Compliant true ⟨2025, 1, 6⟩ (some ⟨2025, 12, 19⟩) (some ⟨2026, 1, 5⟩) audits) =
      [true, true, false] := by decide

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

/-- Source: DL 151-B/2013 [decreto] art. 30 n.º 1 and art. 46 (vigor 2018-01-01). Last day to
publish a document, from the day on which it exists (`produced`). -/
def art30Deadline (C : Cal) (produced : Nat) : Nat := cpaEnd C false produced 5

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

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 5 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Conference constituted within 3 days of receipt of the EAAC. -/
def art31CConference (C : Cal) (received : Nat) : Nat := cpaEnd C false received 3

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.ºs 6–7 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Need for elements identified within 15 days; APA requests them, once, within 2 days of
that period. -/
def art31CElementsRequestBy (C : Cal) (received : Nat) : Nat :=
  cpaEnd C false (cpaEnd C false received 15) 2

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 8 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Maximum length of the consultation, in days of the CPA: 30, or 15 when there was AAE.
-/
def art31CConsultMax (aae : Bool) : Nat := if aae then 15 else 30

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 8 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Consultation promoted within 3 days of receipt of the elements. -/
def art31CConsultStartBy (C : Cal) (elementsReceived : Nat) : Nat :=
  cpaEnd C false elementsReceived 3

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.ºs 9 e 12 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Period for the pronouncements of the conference entities, in days of the CPA: 80,
reduced by 15 when there was AAE. -/
def art31CN9Period (aae : Bool) : Nat := if aae then 80 - 15 else 80

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.ºs 9 e 12 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Last day for the pronouncements, from the receipt of the EAAC. -/
def art31CPronounceBy (C : Cal) (received : Nat) (aae : Bool) : Nat :=
  cpaEnd C false received (art31CN9Period aae)

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 11 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Decision notified within at most 100 days of receipt of the EAAC. -/
def art31CNotifyBy (C : Cal) (received : Nat) : Nat := cpaEnd C false received 100

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.º 13 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Literal reading: tacit approval when the decision is not notified within the period of
n.º 9, counted from the submission. -/
def art31CTacitLiteral (C : Cal) (submitted : Nat) (aae : Bool) (notified : Option Nat)
    (today : Nat) : Bool :=
  let lim := cpaEnd C false submitted (art31CN9Period aae)
  decide (lim < today) && (match notified with | some n => decide (lim < n) | none => true)

/-- Source: DL 151-B/2013 [decreto] art. 31-C n.os 11 and 13 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Alternative reading of n.º 13: the period meant is the 100 days of n.º 11. -/
def art31CTacitN11 (C : Cal) (submitted : Nat) (notified : Option Nat) (today : Nat) : Bool :=
  let lim := cpaEnd C false submitted 100
  decide (lim < today) && (match notified with | some n => decide (lim < n) | none => true)

/-- The end of 80 days comes before the end of 100, provided that a transfer of the first does not
reach the 100th working day (`hR`): only a tolerância de ponto of 20 working days in a row would. -/
theorem cpaEnd_80_lt_100 (C : Cal) (r : Nat)
    (hR : roll C.opn (addC C.biz r 80) < addC C.biz r 100) :
    cpaEnd C false r 80 < cpaEnd C false r 100 := by
  rw [cpaEnd_false, cpaEnd_false]
  exact Nat.lt_of_lt_of_le hR (Law.Prazos.roll_ge C.opn (addC C.biz r 100))

/-- Finding, in the reference only: with the period of n.º 9, as n.º 13 is written, a notification
on the last day allowed by n.º 11 comes after tacit approval, with or without AAE. With the period
of n.º 11, the one for the notification, it is in time. `hR`: the services are not closed for 20
working days in a row by tolerância de ponto. -/
theorem art31C_tacit_literal_before_notification_end (C : Cal) (s r : Nat) (aae : Bool) (h : s ≤ r)
    (hR : roll C.opn (addC C.biz r 80) < addC C.biz r 100) :
    art31CTacitLiteral C s aae (some (art31CNotifyBy C r)) (art31CNotifyBy C r) = true ∧
    art31CTacitN11 C s (some (cpaEnd C false s 100)) (cpaEnd C false s 100) = false := by
  have h1 : cpaEnd C false s (art31CN9Period aae) ≤ cpaEnd C false s 80 :=
    cpaEnd_mono_n C s (by cases aae <;> decide)
  have h2 := cpaEnd_mono_s C h 80
  have h3 := cpaEnd_80_lt_100 C r hR
  have h4 : cpaEnd C false s (art31CN9Period aae) < cpaEnd C false r 100 := by omega
  simp [art31CTacitLiteral, art31CTacitN11, art31CNotifyBy, h4]

/-- The period of n.º 9 ends no later than the pronouncements of the entities are due, and these are
due before the end of the period of n.º 11 for the notification. It shows that the reference of
n.º 13 to n.º 9 is wrong, not that approval is tacit at that date. -/
theorem art31C_n9_end_before_notification_end (C : Cal) (s r : Nat) (aae : Bool) (h : s ≤ r)
    (hR : roll C.opn (addC C.biz r 80) < addC C.biz r 100) :
    cpaEnd C false s (art31CN9Period aae) ≤ art31CPronounceBy C r aae ∧
      art31CPronounceBy C r aae < art31CNotifyBy C r := by
  have h1 : cpaEnd C false r (art31CN9Period aae) ≤ cpaEnd C false r 80 :=
    cpaEnd_mono_n C r (by cases aae <;> decide)
  exact ⟨cpaEnd_mono_s C h _, Nat.lt_of_le_of_lt h1 (cpaEnd_80_lt_100 C r hR)⟩

/-- Worst case: elements requested at the end of the 15 + 2 days, delivered at the end of the
`d`-day period fixed by APA, consultation opened 3 days later and run for its maximum length. On a
calendar without tolerância de ponto it ends by the n.º 9 deadline iff `d ≤ 30`, with or without
AAE. -/
theorem art31C_consult_fits_iff (C : Cal) (hC : ∀ z, C.tol z = false)
    (hA : Law.Prazos.Adequate C.biz) (r d : Nat) (aae : Bool) :
    cpaEnd C false (art31CConsultStartBy C (addC C.biz (art31CElementsRequestBy C r) d))
      (art31CConsultMax aae) ≤ art31CPronounceBy C r aae ↔ d ≤ 30 := by
  have hm : 1 ≤ art31CConsultMax aae := by cases aae <;> decide
  have hp : 1 ≤ art31CN9Period aae := by cases aae <;> decide
  unfold art31CConsultStartBy art31CElementsRequestBy art31CPronounceBy
  rw [cpaEnd_eq_addC C hC hA _ hm, cpaEnd_eq_addC C hC hA _ hp,
    cpaEnd_eq_addC C hC hA _ (by decide : 1 ≤ 3), cpaEnd_eq_addC C hC hA _ (by decide : 1 ≤ 2),
    cpaEnd_eq_addC C hC hA _ (by decide : 1 ≤ 15), ← addC_add, ← addC_add, ← addC_add, ← addC_add]
  have hsum : art31CN9Period aae = 50 + art31CConsultMax aae := by cases aae <;> decide
  rw [show 15 + (2 + (d + (3 + art31CConsultMax aae))) = 20 + d + art31CConsultMax aae by omega]
  constructor
  · intro h
    apply Nat.le_of_not_lt
    intro hd
    have := addC_strict C.biz r
      (show art31CN9Period aae < 20 + d + art31CConsultMax aae by omega)
    omega
  · intro hd
    exact addC_mono_k C.biz r (by omega)

/-! ## Art. 31-D / 31-E — validity and extension -/

/-- Source: DL 151-B/2013 [decreto] art. 31-D n.ºs 1 e 4 (vigor 2023-02-11). The decision binds for four years
from notification (plus any extension granted under 31-E, in months); an AIA of a project in an approved corridor
may be submitted at the execution-project stage during that validity. -/
def art31DValidUntil (notified : Date) (extensionMonths : Nat) : Date :=
  Law.Prazos.addMonths notified (48 + extensionMonths)

/-- Source: DL 151-B/2013 [decreto] art. 31-D n.º 4 (vigor 2023-02-11). Whether an AIA for the
approved corridor may be submitted on that day: within the validity, the last day included. -/
def art31DAiaAllowed (notified : Date) (extensionMonths : Nat) (submission : Date) : Bool :=
  decide (notified ≤ submission) && decide (submission ≤ art31DValidUntil notified extensionMonths)

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.ºs 2–3 (vigor 2023-02-11). The extension may be granted only if
the conditions are maintained and the request carries the justification and the demonstration. -/
def art31EMayGrant (conditionsMaintained justified demonstrated : Bool) : Bool :=
  conditionsMaintained && justified && demonstrated

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.º 4 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Decision within 40 days of the request. -/
def art31EDeadline (C : Cal) (requested : Nat) : Nat := cpaEnd C false requested 40

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.º 6 (vigor 2023-02-11). Refusal when the period for the
elements requested (once, n.º 5) ends without them and without a request for its extension. -/
def art31EDefaultRefusal (elemsDeadline today : Nat) (delivered extensionAsked : Bool) : Bool :=
  decide (elemsDeadline < today) && !delivered && !extensionAsked

/-- Source: DL 151-B/2013 [decreto] art. 31-E n.os 6 and 7 (vigor 2023-02-11) and art. 46 (vigor
2018-01-01). Tacit approval when APA's decision is not notified within the 40 days, unless the
request was refused before for lack of the elements. `elementsFailed`: last day of the period for
the elements, when it ended without them and without a request for more time. -/
def art31ETacit (C : Cal) (requested today : Nat) (notified elementsFailed : Option Nat) : Bool :=
  decide (art31EDeadline C requested < today) &&
    (match notified with | some n => decide (art31EDeadline C requested < n) | none => true) &&
    elementsFailed.all (fun last => decide (art31EDeadline C requested < last))

/-- When the period for the elements ends by the last of the 40 days, the request is refused and
never tacitly granted. -/
theorem art31E_refusal_excludes_tacit (C : Cal) (requested last today : Nat) (n : Option Nat)
    (h : last ≤ art31EDeadline C requested) :
    art31ETacit C requested today n (some last) = false := by
  simp [art31ETacit]
  omega

/-- If APA fixes an elements period ending after the 40 days and does not decide, tacit approval
occurs on a day on which the default refusal of n.º 6 is not yet available. -/
theorem art31E_tacit_precedes_default (C : Cal) (q e : Nat) (he : art31EDeadline C q < e) :
    art31ETacit C q (art31EDeadline C q + 1) none (some e) = true ∧
    art31EDefaultRefusal e (art31EDeadline C q + 1) false false = false := by
  simp [art31ETacit, art31EDefaultRefusal]
  omega

/-! ## Arts. 33–34 — transboundary impacts -/

/-- Source: DL 151-B/2013 [decreto] art. 33 n.º 1 (vigor 2023-10-11). The affected State is notified at the
latest by the publicity of the AIA procedure (art. 15). -/
def art33NotificationTimely (notified publicity : Nat) : Bool := decide (notified ≤ publicity)

/-- Source: DL 151-B/2013 [decreto] art. 33 n.ºs 3–4 (vigor 2023-10-11) and art. 46 (vigor
2018-01-01). The State may declare within 30 days of the notification that it wishes to participate;
then there is no tacit approval in the procedure. -/
def art33Participates (C : Cal) (notified : Nat) (declared : Option Nat) : Bool :=
  match declared with
  | some d => decide (notified ≤ d) && decide (d ≤ cpaEnd C false notified 30)
  | none => false

/-- Source: DL 151-B/2013 [decreto] art. 33 n.º 4 (vigor 2023-10-11). No tacit approval in the
procedure when the affected State declared in time that it wishes to participate. -/
def art33TacitAvailable (C : Cal) (notified : Nat) (declared : Option Nat) : Bool :=
  !art33Participates C notified declared

/-- Source: DL 151-B/2013 [decreto] art. 34 n.º 2 (vigor 2023-10-11). The period granted to the affected State to
consult its entities and public is at most three months. -/
def art34PeriodOk (grantedMonths : Nat) : Bool := decide (grantedMonths ≤ 3)

/-- Source: DL 151-B/2013 [decreto] art. 34 n.º 1 (vigor 2023-10-11). Alíneas of annex VI whose elements are sent
to the participating State (with the project, the EIA and the RNT). -/
def art34AnnexVIItems : List Char := ['a', 'b', 'd', 'f', 'h', 'i', 'j', 'l', 'm', 'n', 'o', 'p', 'r']

/-! ## Art. 39 — contraordenações -/

/-- The offences of art. 39 n.ºs 2–4, as the database text has them. -/
inductive Offence
  | execNoDIA | execNoConformity | execDIACaducated | breachConformity21_5
  | breachDispensa | breachDIAContent | breachDIAConditions | breachConformity21_3 | breachAdditional26_6
  | noAudit
  | noReports | noData26_5 | obstructAccess
  deriving DecidableEq, Repr

/-- Source: DL 151-B/2013 [decreto] art. 39 n.ºs 1–4 (vigor 2018-01-01). Class of each offence: n.º 2 muito
grave, n.º 3 grave, n.º 4 leve. -/
def art39Class : Offence → Grav
  | .execNoDIA | .execNoConformity | .execDIACaducated | .breachConformity21_5 => .mg
  | .breachDispensa | .breachDIAContent | .breachDIAConditions | .breachConformity21_3
  | .breachAdditional26_6 | .noAudit => .grave
  | .noReports | .noData26_5 | .obstructAccess => .leve

/-- Source: DL 11/2023 [anexo12] art. 39 n.os 2 to 4 (vigor 1900-01-01). Class of the same conducts
in the republication: the measures of art. 21 n.º 5 are in n.º 3 d), grave, and those «nos termos do
n.º 3 do artigo 21.º» are not there. -/
def art39ClassRepublished : Offence → Option Grav
  | .breachConformity21_5 => some .grave
  | .breachConformity21_3 => none
  | offence => some (art39Class offence)

/-- Source: DL 11/2023 [anexo12] art. 39 n.º 2 d) (vigor 1900-01-01). Execution of a project whose
conformity decision has lapsed under art. 23: muito grave. The database text has no such offence. -/
def art39LapsedConformityRepublished : Grav := .mg

/-- The breach of the measures of art. 21 n.º 5, by a legal person with intent: at most 5 000 000 €
in the database text and 216 000 € in the republication. -/
theorem art39_21_5_max_by_text :
    (t15 (art39Class .breachConformity21_5) .col .dolo).hi = 500000000 ∧
      (art39ClassRepublished .breachConformity21_5).map (fun g => (t15 g .col .dolo).hi) =
        some 21600000 := by
  decide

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

/-- The number of art. 26 that each offence of n.os 3 e), 4 a) and 4 b) cites. -/
def art39Cites : Offence → Option Nat
  | .breachAdditional26_6 => some 6
  | .noData26_5 => some 5
  | .noReports => some 3
  | _ => none

/-- In the 2017 text n.º 6 of art. 26 imposed the additional measures; in force it is the entities'
10-day period and the measures are in n.º 9, so the number cited by 39 n.º 3 e) no longer holds
them. -/
theorem art39_3e_number_moved :
    art26In2017 6 = .additionalMeasures ∧ art26Now 6 = .entityPeriod ∧ art26Now 9 = .additionalMeasures := by
  decide

/-- In the 2017 text n.º 5 of art. 26 was the data duty; in force it is the authority's own
pronouncement and the duty is in n.º 8, so the number cited by 39 n.º 4 b) no longer holds it. -/
theorem art39_4b_number_moved :
    art26In2017 5 = .dataAndAccess ∧ art26Now 5 = .authorityPronouncement ∧ art26Now 8 = .dataAndAccess := by
  decide

end Law.Acts.DL_151_B_2013.P014
