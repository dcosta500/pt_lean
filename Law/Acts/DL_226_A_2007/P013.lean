import Law.Common
import Law.Prazos.Counting

/-!
# DL 226-A/2007 (regime da utilização dos recursos hídricos), articles 2, 5, 11, 14, 15, 17, 18, 20–25, 27, 29,
# 31–37, 41, 44

## Articles formalized
* 2 (utilização abusiva): intimation with a deadline, restoration by the authority if the infractor
  has not complied by then, judicial collection (execução fiscal) of expenses unpaid 20 days after
  the notification.
* 5 (autocontrolo): installation duty only when the title requires it; accident report within 24 hours.
* 11 (informação prévia): decision within 30 days of receipt; binding if the title is requested within one year of
  notification (exceptionally extendable).
* 14 (requerimentos): 10-day completeness check (one request only, or an instructory conference instead); 60 days
  to supply the elements (exceptionally extendable), otherwise liminary rejection.
* 15 (consultas): the n.º 1 favourable opinions as a function of the use, the 5-day period to promote them, the
  certificate that opens the way to direct consultations (n.ºs 3–4), and tacit favourable opinion
  after 10 days except in c) with safety at stake.
* 17 (autorização): tacit approval after 45 days, except water for human consumption or severe/extreme drought.
* 18, 22 n.º 8 (emissão): 15 days to issue the title.
* 20 (licença): protocol route for non-profit associations, 10-year renewable term, 45-day decision.
* 21 (licenças sujeitas a concurso): which licences go to tender, the timelines of n.ºs 4–6, the preference right,
  the 2-year cap on the extension of the old title (n.º 9).
* 22, 25 n.ºs 4–8 (caução): when the caução is due, and the conditions for dispensing the environmental-recovery
  caução (the amounts of anexo I are an input).
* 23 (concessão): which uses require a concession (thresholds 10 years, 25 MW).
* 24 (atribuição de concessão): the allocation route, and the 5-year cap on the extension of the old title.
* 25 n.ºs 2–3, 35 n.ºs 2–4 (prazo da concessão): term ≤ 75 years, start at start of exploration, extension for
  unrecovered investment capped so the total never exceeds 75 years.
* 27 (transacção): free transfer conditions, one-month notice, preference/opposition up to 15 days before effect.
* 29 (revisão): 30-day decision from the last relevant event.
* 31 (renúncia): 45-day decision, one information request within 15 days suspending the period.
* 32 (revogação): grounds, warning-and-cure condition, straight-line compensation of n.º 3, 10 days to return title.
* 33 (caducidade), 34 (termo da licença: 15 days to return, automatic renewal, 30-year fishing-housing titles,
  1-year research licence), 36 (reversão: the third technician, 30-day measures), 37 (AIA ordering and the
  1-year/6-month concurso adaptations), 41 (100 m spacing, 60-day report), 44 (efficiency for > 50 ha).

## Modelling choices and readings
* The decree has no rule of its own on counting. The periods in days of a procedure follow the CPA,
  art. 87: working days, and an end on a day when the service is closed moves to the next working
  day (`Law.Prazos.cpaEnd`). Days are day numbers (`Date.toDays`), and the last day is still in
  time.
* The return of a revoked title (32 n.º 4) and of an expired one (34 n.º 1) comes after the
  procedure or the title has ended, so it follows the Código Civil, arts. 279 and 296
  (`Law.Prazos.ccEnd`): running days, 15 days are two weeks (d)), and an end on a Sunday or holiday
  moves (e)). The other reading counts them as periods of a procedure, in working days.
* The periods of one year for an act before the authority (11 n.º 4, 21 n.º 4 d), 37 n.º 2 a)) end
  on the corresponding day (`Law.Prazos.addMonths`), and an end on a day when the service is closed
  moves (CPA art. 87 f)). With CC art. 279 e) instead, an end on a Saturday would not move.
* 27 n.º 4, «até 15 dias antes da data»: a period of the authority in an open procedure, counted
  back in working days. The other reading counts back 15 running days: for a transfer with effect on
  1 June 2026 the last day is 11 May in working days and 17 May in running days.
* «Mais do que um semestre» (32 n.º 1 e)) and «superior a seis meses» (37 n.º 2 b)) are durations:
  they are exceeded after the corresponding day of the sixth month, which does not move.
* The deadlines fixed by the authority (2 n.º 1) and the end of the period to issue the certificate
  of 15 n.º 4, which the decree does not give, are inputs. Terms of titles are in whole years or
  months.
* Judgment facts ("investimentos avultados", "impacte significativo", "motivo justificado", "decisão fundamentada"
  for an extension) are `Bool` inputs. Thresholds are strict ("superior a").
* 29 n.º 5: the 30 days run from the latest of the listed events that occurred (request; consultations; vistoria
  when one was held).
* 32 n.º 3: unamortized value = investment × (planned − elapsed) / planned (quotas constantes), in cents, truncated.
* 35 n.º 3: the anexo II criterion for hydroelectric extensions is not in the batch; only the 75-year cap is encoded.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* 21 n.º 5 e): «Se durante o prazo referido na alínea b) forem apresentados pedidos idênticos». Only
  the wrong reference is claimed: alínea b) sets no period
  (`privateRequestOutcomeLiteral_eq_none_in_30_days`). That a competing request made in the 30 days
  has no rule is not claimed: the only period in which other interested parties may apply is that of
  alínea c) («durante o prazo de 30 dias, abrindo a faculdade de outros interessados poderem
  requerer para si a emissão do título»), and e) refers to it. With that reference d) and e) are
  exhaustive (`intended_reading_exhaustive`).

## Notes (not findings)
* 15 n.º 1 e) refers to "n.º 3 do artigo 15.º", which in this article is the certificate remedy and lists no cases;
  it may point to art. 15 of DL 309/93 (cited in the same alínea), not read here. Left as an input `caseE`.
* 21 n.º 7 refers to "o concurso previsto no n.º 3" (the joint concurso); 32 n.º 1 f)
  («pressupostos estabelecidos no artigo 21.º») and 34 n.º 4 («condições previstas no artigo
  21.º») are read as the association conditions of art. 20; 35 n.ºs 5–6 speak of associations'
  *concessions*, though art. 20 gives them licences. Drafting slips; encoded as written.
* 20 n.º 3 says association licences are renewed "a pedido das associações, nos termos do n.º 4 do artigo 34.º",
  while 34 n.º 4 c) renews them automatically unless the holder objects; encoded per 34 n.º 4.
* 23 n.º 2 cites "Lei n.º 58/2006"; elsewhere the act cites Lei 58/2005. 36 still names INAG and IPTM.
* 24 n.º 8 caps the extension at 5 years for concessions, 21 n.º 9 at 2 years for licences: different regimes, not
  a conflict.

## Left out
Content of requests (14 n.ºs 1–3, 5), conferência de serviços (15 n.ºs 6–7), protocol content
(20 n.º 2), the objections of 21 n.º 5 c), the removal of installations and the restoration of the
site (34 n.ºs 1–2), the reversion of the concession assets, the reimbursement as an alternative to
the extension and the compensation of associations (35 n.ºs 1, 2, 5, 6), the reversion inventory
(36 n.ºs 1–2, 4, 6), the recognition of public interest (37 n.º 3), technical requirements of 41
n.º 2 a)–c), 44 n.ºs 2–3 (soft rules), 27 n.º 8 (future market), and the anexo I/II amounts.
-/

namespace Law.Acts.DL_226_A_2007.P013

open Law Law.Prazos

/-! ## Counting -/

/-- Working days from `d` (included) to `e` (excluded).

Source: DL 4/2015 [anexo] art. 87 c) (vigor 1900-01-01). -/
def uteisAntes (C : Cal) (d e : Nat) : Nat :=
  ((List.range (e - d)).filter fun i => C.biz (d + i)).length

theorem uteisAntes_le (C : Cal) (d e : Nat) : uteisAntes C d e ≤ e - d := by
  simpa [uteisAntes] using List.length_filter_le (fun i => C.biz (d + i)) (List.range (e - d))

/-- Last day of a period of `k` months from `t` for an act before the authority.

Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 f) (vigor
1900-01-01). -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll C.opn (addMonths t k).toDays

/-- More than six months have passed on `today` since `inicio`.

Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def maisDeSeisMeses (inicio today : Date) : Bool := decide (addMonths inicio 6 < today)

/-- Since 8 April 2026: the six months end on 8 October, and ten days later they are exceeded. -/
example : maisDeSeisMeses ⟨2026, 4, 8⟩ ⟨2026, 10, 8⟩ = false ∧
    maisDeSeisMeses ⟨2026, 4, 8⟩ ⟨2026, 10, 18⟩ = true := by decide

/-! ## Article 2 -/

/-- What follows an abusive occupation of the domínio público hídrico. -/
inductive AbuseStep | awaitingDeadline | complied | authorityRestores | voluntaryPaymentWindow
  | execucaoFiscal | paid
  deriving DecidableEq, Repr

/-- Stage reached on day `today`. `vacated` is the day the infractor vacated the place or demolished
the works: only within the deadline fixed by the authority does it avoid the restoration at the
infractor's cost. `expenseNotice` is the day of the notification to pay the expenses.

Source: DL 226-A/2007 [decreto] art. 2 n.ºs 1–3 (vigor 1900-01-01), "no prazo de 20 dias a contar da
notificação para o efeito"; DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). -/
def abuseStep (C : Cal) (deadline today : Nat) (vacated expenseNotice : Option Nat)
    (paid : Bool) : AbuseStep :=
  if vacated.any fun d => decide (d ≤ today ∧ d ≤ deadline) then .complied
  else if today ≤ deadline then .awaitingDeadline
  else match expenseNotice.filter (· ≤ today) with
    | none => .authorityRestores
    | some n =>
        if paid then .paid
        else if today ≤ cpaEnd C false n 20 then .voluntaryPaymentWindow
        else .execucaoFiscal

/-- Whoever leaves within the deadline never reaches the restoration by the authority. -/
theorem complied_in_time (C : Cal) (deadline today d : Nat) (e : Option Nat) (p : Bool)
    (h1 : d ≤ today) (h2 : d ≤ deadline) :
    abuseStep C deadline today (some d) e p = .complied := by
  simp [abuseStep, h1, h2]

/-! ## Article 5 -/

/-- Source: DL 226-A/2007 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Self-monitoring must be installed only when
the title requires it. -/
def mustInstallSelfMonitoring (requiredByTitle : Bool) : Bool := requiredByTitle

/-- Source: DL 226-A/2007 [decreto] art. 5 n.º 6 (vigor 1900-01-01). A serious accident or anomaly must be reported
within 24 hours of its occurrence (times in hours). -/
def accidentReportTimely (occurredHour reportedHour : Nat) : Bool := reportedHour ≤ occurredHour + 24

/-! ## Article 11 -/

/-- Last day to decide a request for prior information.

Source: DL 226-A/2007 [decreto] art. 11 n.º 3 (vigor 2023-02-11); DL 4/2015 [anexo] art. 87 c), f)
(vigor 1900-01-01). -/
def priorInfoDecisionDeadline (C : Cal) (received : Nat) : Nat := cpaEnd C false received 30

/-- The prior information binds the authority if the title is requested in time: within the year or
the exceptional extension (`extendedUntil`). It stays subject to the tender rules and to later
binding opinions (`laterBindingObstacle`).

Source: DL 226-A/2007 [decreto] art. 11 n.º 4 (vigor 2023-02-11), "no prazo de um ano a contar da
data da sua notificação"; DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def priorInfoBinding (C : Cal) (notified request : Date) (extendedUntil : Option Date)
    (laterBindingObstacle : Bool) : Bool :=
  let fim := match extendedUntil with
    | none => fimMeses C notified 12
    | some e => roll C.opn e.toDays
  decide (request.toDays ≤ fim) && !laterBindingObstacle

/-- Notified on 8 November 2025: the year ends on a Sunday, and Monday the 9th is in time. -/
example : priorInfoBinding pt ⟨2025, 11, 8⟩ ⟨2026, 11, 9⟩ none false = true ∧
    priorInfoBinding pt ⟨2025, 11, 8⟩ ⟨2026, 11, 10⟩ none false = false := by decide +kernel

/-! ## Article 14 -/

/-- Last day for the completeness check, or to call an instructory conference instead. There is only
one request for elements.

Source: DL 226-A/2007 [decreto] art. 14 n.ºs 4, 6 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c),
f) (vigor 1900-01-01). -/
def completenessCheckDeadline (C : Cal) (submitted : Nat) : Nat := cpaEnd C false submitted 10

/-- Last day to supply the requested elements. `extraDays` is the exceptional extension of n.º 8.

Source: DL 226-A/2007 [decreto] art. 14 n.ºs 7–8 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c),
f) (vigor 1900-01-01). -/
def elementsDeadline (C : Cal) (notified extraDays : Nat) : Nat :=
  cpaEnd C false notified (60 + extraDays)

/-- The request is liminarily rejected on `today`: the period ended without the elements, or they
were supplied deficiently. `supplied` is the day of delivery.

Source: DL 226-A/2007 [decreto] art. 14 n.º 7 (vigor 1900-01-01). -/
def liminaryRejection (C : Cal) (notified today extraDays : Nat) (supplied : Option Nat)
    (deficient : Bool) : Bool :=
  match supplied.filter (· ≤ today) with
  | none => decide (elementsDeadline C notified extraDays < today)
  | some d => decide (elementsDeadline C notified extraDays < d) || deficient

/-- Elements supplied on the last day are in time, whatever the day on which one looks. -/
theorem last_day_in_time (C : Cal) (n x today : Nat) :
    liminaryRejection C n today x (some (elementsDeadline C n x)) false = false := by
  unfold liminaryRejection
  by_cases h : elementsDeadline C n x ≤ today
  · simp [Option.filter, h]
  · simp [Option.filter, h]
    omega

/-- One day later they are not. -/
theorem day_after_last_rejected (C : Cal) (n x today : Nat) (h : elementsDeadline C n x < today) :
    liminaryRejection C n today x (some (elementsDeadline C n x + 1)) false = true := by
  have h' : elementsDeadline C n x + 1 ≤ today := h
  simp [liminaryRejection, Option.filter, h']

/-- Notified on 2 March 2026: with nothing supplied, rejection only after 27 May. -/
example :
    Date.ofDays (elementsDeadline pt (Date.toDays ⟨2026, 3, 2⟩) 0) = ⟨2026, 5, 27⟩ := by
  decide +kernel

/-! ## Article 15 -/

/-- Entities whose opinion is required under art. 15 n.º 1. -/
inductive Consulted | dirRegAgricultura | adminRegSaude | dgPescas | dgrf | segurancaBarragens
  | navegacaoMaterialFlutuante | arh | autoridadeMaritima | adminPortuaria | dgeg
  deriving DecidableEq, Repr

/-- Features of the use relevant to art. 15 n.º 1. -/
structure UseFeatures where
  wastewaterOnPublicAgriForestSoil : Bool  -- a)
  aquacultureArt73_74 : Bool               -- b)
  freshwaterAquaculture : Bool             -- b): dulceaquícola (DGRF) vs salobra/salgada (DGPA)
  hydraulicInfrastructure : Bool           -- c)
  mooredVessels : Bool                     -- d)
  caseE : Bool                             -- e) "casos referidos no n.º 3 do artigo 15.º" (see header)
  affectsMaritimeAuthority : Bool          -- f)
  affectsPortSafety : Bool                 -- g)
  economicImpactOnPorts : Bool             -- h)
  portAuthorityIssues : Bool               -- g), h): the title is issued by the port authority itself
  powerKW : Nat                            -- i)

/-- Source: DL 226-A/2007 [decreto] art. 15 n.º 1 (vigor 2023-02-11). Opinions required before the title is issued
(beyond those of other legislation). i) only above 100 MW. -/
def requiredConsultations (u : UseFeatures) : List Consulted :=
  (if u.wastewaterOnPublicAgriForestSoil then [.dirRegAgricultura, .adminRegSaude] else []) ++
  (if u.aquacultureArt73_74 then [if u.freshwaterAquaculture then .dgrf else .dgPescas] else []) ++
  (if u.hydraulicInfrastructure then [.segurancaBarragens, .dgrf] else []) ++
  (if u.mooredVessels then [.navegacaoMaterialFlutuante] else []) ++
  (if u.caseE then [.arh] else []) ++
  (if u.affectsMaritimeAuthority then [.autoridadeMaritima] else []) ++
  (if (u.affectsPortSafety || u.economicImpactOnPorts) && !u.portAuthorityIssues then [.adminPortuaria] else []) ++
  (if 100000 < u.powerKW then [.dgeg] else [])

/-- Last day for the authority to promote the consultations.

Source: DL 226-A/2007 [decreto] art. 15 n.º 2 (vigor 2023-02-11), "no prazo de cinco dias a contar
da receção do pedido ou da receção dos elementos adicionais"; DL 4/2015 [anexo] art. 87 c), f)
(vigor 1900-01-01). -/
def consultationsDeadline (C : Cal) (receivedOrSupplemented : Nat) : Nat :=
  cpaEnd C false receivedOrSupplemented 5

/-- The certificate of art. 15 n.º 3 that the consultations were promoted. -/
structure ConsultationCertificate where
  requested : Nat
  /-- last day to issue it: «no respectivo prazo», which the decree does not fix -/
  due : Nat
  /-- day of issue, and whether it certifies that the consultations were promoted -/
  issued : Option (Nat × Bool)

/-- The applicant may promote the consultations directly or go to court: the certificate, requested
after the period of n.º 2, is negative or was not issued in its own period. To the letter, a
positive one issued late does not take that right away.

Source: DL 226-A/2007 [decreto] art. 15 n.ºs 3–4 (vigor 2023-02-11), "Se a certidão referida no
número anterior for negativa ou não for emitida no respectivo prazo". -/
def applicantMayActDirectly (C : Cal) (receivedOrSupplemented today : Nat)
    (certificate : Option ConsultationCertificate) : Bool :=
  certificate.any fun c =>
    decide (consultationsDeadline C receivedOrSupplemented < c.requested ∧ c.requested ≤ today) &&
    ((c.issued.any fun i => decide (i.1 ≤ today) && !i.2) ||
      (decide (c.due < today) && !(c.issued.any fun i => decide (i.1 ≤ c.due))))

/-- Without a certificate there is no direct action. -/
example (C : Cal) (r t : Nat) :
    applicantMayActDirectly C r t none = false := rfl

/-- Silence of the entity consulted counts as a favourable opinion, except for the opinions of n.º 1
c) when the safety of persons and goods is at stake. `opinion` is the day of the opinion: one given
after the period does not undo the effect of the silence.

Source: DL 226-A/2007 [decreto] art. 15 n.º 5 (vigor 2023-02-11), "no prazo de 10 dias contados a
partir da data de promoção das consultas"; DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). -/
def tacitFavourable (C : Cal) (promoted today : Nat) (opinion : Option Nat)
    (isAlineaC safetyAtStake : Bool) : Bool :=
  decide (cpaEnd C false promoted 10 < today) &&
  !(opinion.any fun d => decide (d ≤ cpaEnd C false promoted 10)) && !(isAlineaC && safetyAtStake)

/-- No silence, however long, yields a favourable dam-safety opinion when safety is at stake. -/
theorem no_tacit_dam_safety (C : Cal) (p t : Nat) (o : Option Nat) :
    tacitFavourable C p t o true true = false := by
  simp [tacitFavourable]

/-- DGEG is consulted above 100 MW, not at exactly 100 MW (all else absent). -/
theorem dgeg_threshold :
    let base : UseFeatures :=
      ⟨false, false, false, false, false, false, false, false, false, false, 100000⟩
    requiredConsultations base = [] ∧
      requiredConsultations { base with powerKW := 100001 } = [.dgeg] := by
  decide

/-! ## Articles 17, 18 -/

/-- An authorization request is tacitly granted when no express decision is notified in time.
`decisionNotified` is the day of the notification: one after the period does not undo the tacit
grant already formed.

Source: DL 226-A/2007 [decreto] art. 17 (vigor 2023-02-11), "na ausência de decisão expressa
notificada no prazo de 45 dias a contar da data da sua apresentação"; DL 4/2015 [anexo] art. 87 c),
f) (vigor 1900-01-01). -/
def authorizationTacitlyGranted (C : Cal) (submitted today : Nat) (decisionNotified : Option Nat)
    (humanConsumption severeDrought : Bool) : Bool :=
  decide (cpaEnd C false submitted 45 < today) &&
  !(decisionNotified.any fun d => decide (d ≤ cpaEnd C false submitted 45)) &&
  !humanConsumption && !severeDrought

/-- Submitted on 2 March 2026: the last day is 6 May, so a refusal notified on 20 April is in time.
-/
example :
    let d := Date.toDays
    Date.ofDays (cpaEnd pt false (d ⟨2026, 3, 2⟩) 45) = ⟨2026, 5, 6⟩ ∧
    authorizationTacitlyGranted pt (d ⟨2026, 3, 2⟩) (d ⟨2026, 5, 7⟩) none false false = true ∧
    authorizationTacitlyGranted pt (d ⟨2026, 3, 2⟩) (d ⟨2026, 5, 7⟩) (some (d ⟨2026, 4, 20⟩))
      false false = false := by
  decide +kernel

theorem no_tacit_for_human_consumption (C : Cal) (s t : Nat) (n : Option Nat) (d : Bool) :
    authorizationTacitlyGranted C s t n true d = false := by
  simp [authorizationTacitlyGranted]

/-- Last day to send the authorization title after the final decision.

Source: DL 226-A/2007 [decreto] art. 18 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c), f) (vigor
1900-01-01). -/
def authorizationTitleDeadline (C : Cal) (decision : Nat) : Nat := cpaEnd C false decision 15

/-! ## Article 20 -/

/-- Source: DL 226-A/2007 [decreto] art. 20 n.º 1 b)–c) (vigor 2023-02-11). A protocol with a non-profit
association that has been managing the domínio público hídrico (judgment input `hasManaged`, examples i)–v))
gives a right to the licence, which must then be issued. -/
def protocolGivesLicence (nonProfit hasManaged protocolSigned : Bool) : Bool :=
  nonProfit && hasManaged && protocolSigned

/-- Source: DL 226-A/2007 [decreto] art. 20 n.º 3 (vigor 2023-02-11). Term of an association licence: 10 years,
renewable for equal periods while the original conditions hold and there was no harmful management. Returns the
term in years of the next period, or `none` if not renewable. -/
def associationLicenceRenewal (conditionsHold harmfulManagement : Bool) : Option Nat :=
  if conditionsHold && !harmfulManagement then some 10 else none

/-- Last day to decide a licence request.

Source: DL 226-A/2007 [decreto] art. 20 n.º 4 (vigor 2023-02-11); DL 4/2015 [anexo] art. 87 c), f)
(vigor 1900-01-01). -/
def licenceDecisionDeadline (C : Cal) (submitted : Nat) : Nat := cpaEnd C false submitted 45

/-! ## Article 21 -/

/-- Kind of licensed use, for art. 21 n.º 1. -/
inductive LicensedUse
  | inertExtraction (m3 : Nat)
  | dphOccupation (wastewater recharge : Bool) (termMonths : Nat)
  | beachSupport
  | other
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 21 n.ºs 1–2 (vigor 2023-10-11). Licences attributed by tender: inert
extraction above 500 m³; occupation of the DPH, except wastewater discharge, artificial recharge/injection, or
uses of one year or less; beach supports. Association protocols (art. 20 n.º 1 b)) are excluded. -/
def requiresTender (u : LicensedUse) (associationProtocol : Bool) : Bool :=
  !associationProtocol &&
  match u with
  | .inertExtraction v => decide (500 < v)
  | .dphOccupation ww rc t => !ww && !rc && decide (12 < t)
  | .beachSupport => true
  | .other => false

theorem tender_500_cliff : requiresTender (.inertExtraction 500) false = false ∧
    requiresTender (.inertExtraction 501) false = true := by decide

/-- Last day for the proposals of a public-initiative tender, from its announcement.

Source: DL 226-A/2007 [decreto] art. 21 n.º 4 a) (vigor 2023-10-11); DL 4/2015 [anexo] art. 87 c),
f) (vigor 1900-01-01). -/
def proposalsDeadline (C : Cal) (announced : Nat) : Nat := cpaEnd C false announced 30

/-- Last day for the report of the jury, from the end of the period for proposals.

Source: DL 226-A/2007 [decreto] art. 21 n.º 4 c) (vigor 2023-10-11); DL 4/2015 [anexo] art. 87 c),
f) (vigor 1900-01-01). -/
def juryReportDeadline (C : Cal) (announced : Nat) : Nat :=
  cpaEnd C false (proposalsDeadline C announced) 30

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 4 b) (vigor 2023-10-11). A proposal is admitted only
if received in time and complete. -/
def proposalAdmitted (C : Cal) (announced received : Nat) (complete : Bool) : Bool :=
  decide (received ≤ proposalsDeadline C announced) && complete

/-- Last day for the selected candidate to start the licensing: one year from the ranking (n.º 4) or
from the end of the 30 days without a competing request (n.º 5), extendable once for as long.

Source: DL 226-A/2007 [decreto] art. 21 n.º 4 d), n.º 5 d) (vigor 2023-10-11), "no prazo máximo de
um ano, prorrogável por igual período e por uma única vez"; DL 4/2015 [anexo] art. 87 f) (vigor
1900-01-01). -/
def startLimit (C : Cal) (ranked : Date) (extended : Bool) : Nat :=
  fimMeses C ranked (if extended then 24 else 12)

/-- On `today` the period of `startLimit` is over, and the candidate did not start within it.
`started = none`: never started.

Source: DL 226-A/2007 [decreto] art. 21 n.º 4 d) (vigor 2023-10-11). -/
def startMissed (C : Cal) (ranked today : Date) (started : Option Date) (extended : Bool) : Bool :=
  decide (startLimit C ranked extended < today.toDays) &&
  !(started.any fun d => decide (d.toDays ≤ startLimit C ranked extended))

/-- The next candidate is called: the one before did not start in time or was refused, and the
tender is still valid (`tenderValid`; the decree does not say for how long).

Source: DL 226-A/2007 [decreto] art. 21 n.º 4 e) (vigor 2023-10-11), "enquanto não se esgotar o
prazo de validade do concurso". -/
def passToNext (C : Cal) (ranked today : Date) (started : Option Date)
    (extended refused tenderValid : Bool) : Bool :=
  tenderValid && (startMissed C ranked today started extended || refused)

/-- Ranked on 8 November 2025, never started: the next one is called only after Monday, 9 November
2026. -/
example : passToNext pt ⟨2025, 11, 8⟩ ⟨2026, 11, 9⟩ none false false true = false ∧
    passToNext pt ⟨2025, 11, 8⟩ ⟨2026, 11, 10⟩ none false false true = true := by decide +kernel

/-- To the letter (not claimed as the law, see Findings). With no competing request in the 30 days
of c), licensing starts (d). e) says «durante o prazo referido na alínea b)», which has none, so
`bWindow` is empty. Results: `some true` = start licensing (d), `some false` = tender (e), `none` =
no rule.

Source: DL 226-A/2007 [decreto] art. 21 n.º 5 c)–e) (vigor 2023-10-11); DL 4/2015 [anexo] art. 87
c), f) (vigor 1900-01-01). -/
def privateRequestOutcomeLiteral (C : Cal) (published : Nat) (competing : Option Nat) :
    Option Bool :=
  let cWindow := fun d => published ≤ d ∧ d ≤ cpaEnd C false published 30
  let bWindow := fun (_ : Nat) => False
  match competing with
  | none => some true
  | some d => if cWindow d then (if bWindow d then some false else none) else some true

/-- Same, with e) read as referring to the alínea c) period.

Source: DL 226-A/2007 [decreto] art. 21 n.º 5 c)–e) (vigor 2023-10-11); DL 4/2015 [anexo] art. 87
c), f) (vigor 1900-01-01). -/
def privateRequestOutcomeIntended (C : Cal) (published : Nat) (competing : Option Nat) :
    Option Bool :=
  match competing with
  | none => some true
  | some d =>
      if published ≤ d ∧ d ≤ cpaEnd C false published 30 then some false else some true

/-- Finding (wrong reference only): with the reference to alínea b) to the letter, a competing
request in the 30 days of 21 n.º 5 c) would fall under neither d) nor e). That it has no rule is not
claimed: c) has the only period for such requests. -/
theorem privateRequestOutcomeLiteral_eq_none_in_30_days (C : Cal) (p d : Nat) (h1 : p ≤ d)
    (h2 : d ≤ cpaEnd C false p 30) :
    privateRequestOutcomeLiteral C p (some d) = none := by
  simp [privateRequestOutcomeLiteral, h1, h2]

/-- With the reference to alínea c), every case falls under d) or e). -/
theorem intended_reading_exhaustive (C : Cal) (p : Nat) (c : Option Nat) :
    (privateRequestOutcomeIntended C p c).isSome := by
  unfold privateRequestOutcomeIntended; split
  · rfl
  · split <;> rfl

/-- The first applicant keeps a preference right if it accepts in time the conditions of the
selected proposal.

Source: DL 226-A/2007 [decreto] art. 21 n.º 6 (vigor 2023-10-11), "no prazo de 10 dias a contar da
notificação da escolha da proposta"; DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). -/
def firstApplicantPreference (C : Cal) (notified communicated : Nat) : Bool :=
  decide (communicated ≤ cpaEnd C false notified 10)

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 7 (vigor 2023-10-11). If the tender is deserted the licence may go to
the former holder on the tendered conditions. -/
def formerHolderMayGetLicence (tenderDeserted : Bool) : Bool := tenderDeserted

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 9 (vigor 2023-10-11); art. 24 n.º 8 (vigor 2023-10-11). Exceptional
extension (in months) of the former holder's title until the tender decision: at most two years for licences, five
for concessions; zero if the former holder did not express interest. -/
def maxOldTitleExtensionMonths (isConcession interested : Bool) : Nat :=
  if !interested then 0 else if isConcession then 60 else 24
def oldTitleExtensionMonths (isConcession interested : Bool) (untilDecision : Nat) : Nat :=
  min untilDecision (maxOldTitleExtensionMonths isConcession interested)

/-! ## Articles 22 and 25: caução -/

/-- The authority may dispense the environmental-recovery caução (`authorityAgrees`: «pode ser
dispensado», «Pode ainda ser dispensada») for a use without significant impact, or when a financial
guarantee covers the use for at least the amount of anexo I, point A). In both cases only after the
ARH verifies that anexo I is complied with. Amounts in cents.

Source: DL 226-A/2007 [decreto] art. 22 n.ºs 3–6 (vigor 2012-09-03); art. 25 n.ºs 5–8 (vigor
2010-07-03). -/
def recoveryCaucaoDispensed (lowImpact authorityAgrees : Bool) (guarantee annexA : Cents)
    (guaranteeCovers arhVerified : Bool) : Bool :=
  arhVerified && authorityAgrees &&
  (lowImpact || (guaranteeCovers && decide (annexA ≤ guarantee)))

/-- Source: DL 226-A/2007 [decreto] art. 22 n.ºs 2, 9 (vigor 2012-09-03). A licence requires the caução, except for
association-protocol licences (art. 20 n.º 1 b)), which are fully dispensed. -/
def licenceCaucaoRequired (associationProtocol : Bool) : Bool := !associationProtocol

/-- Last day to issue the groundwater captação title, from the approval of the report of art. 41
n.º 3. The hydraulic-infrastructure title is issued together with it (n.º 7).

Source: DL 226-A/2007 [decreto] art. 22 n.ºs 7–8 (vigor 2012-09-03); DL 4/2015 [anexo] art. 87 c),
f) (vigor 1900-01-01). -/
def groundwaterTitleDeadline (C : Cal) (reportApproved : Nat) : Nat :=
  cpaEnd C false reportApproved 15

/-! ## Article 23 -/

/-- Uses listed in art. 23 n.º 1 a)–e). -/
inductive ConcessionCandidate
  | navigationSupport (heavyInvestment withServices : Bool)          -- a), b)
  | industrialInfra (heavyInvestment : Bool) (amortizationYears : Nat) -- c)
  | waveEnergy (installedKW : Nat)                                   -- d)
  | beachEquipmentAndSupports                                        -- e)
  | lei58Use                                                         -- uses of Lei 58/2005
  | other
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Whether a prior concession is required. -/
def requiresConcession : ConcessionCandidate → Bool
  | .navigationSupport h s => h && s
  | .industrialInfra h y => h && decide (10 < y)
  | .waveEnergy kw => decide (25000 < kw)
  | .beachEquipmentAndSupports => true
  | .lei58Use => true
  | .other => false

theorem wave_25MW_cliff : requiresConcession (.waveEnergy 25000) = false ∧
    requiresConcession (.waveEnergy 25001) = true := by decide

/-! ## Article 24 -/

/-- Allocation route of a concession. -/
inductive ConcessionRoute | decreeLaw | publicTender | councilResolutionTender | art21PrivateProcedure | none
  deriving DecidableEq, Repr

/-- Association protocols are excluded (n.º 3); public companies running multi-purpose schemes may
get it by decree-law (n.º 1); public hydro infrastructure above 100 MW promoted by the Government
goes to a tender set by Council resolution (n.º 4). A private request follows art. 21 n.ºs 5–7 (n.º
6), unless the number of claims justifies a public tender (`manyClaims`) and the authority chooses
it (`authorityOptsTender`, n.º 7).

Source: DL 226-A/2007 [decreto] art. 24 n.ºs 1–7 (vigor 2023-10-11). -/
def concessionRoute (associationProtocol publicCompanyMultiPurpose byDecreeLaw governmentHydro : Bool)
    (hydroKW : Nat) (publicInitiative manyClaims authorityOptsTender : Bool) : ConcessionRoute :=
  if associationProtocol then .none
  else if publicCompanyMultiPurpose && byDecreeLaw then .decreeLaw
  else if governmentHydro && decide (100000 < hydroKW) then .councilResolutionTender
  else if publicInitiative || (manyClaims && authorityOptsTender) then .publicTender
  else .art21PrivateProcedure

/-! ## Articles 25 and 35: term of the concession -/

/-- Source: DL 226-A/2007 [decreto] art. 25 n.º 2 (vigor 2010-07-03). Maximum term of a concession: 75 years. -/
def maxConcessionYears : Nat := 75
def concessionTermValid (years : Nat) : Bool := decide (years ≤ maxConcessionYears)

/-- Source: DL 226-A/2007 [decreto] art. 25 n.º 3 (vigor 2010-07-03). Start of the term: the start of exploration
when infrastructure must be built or groundwater research done, otherwise the contract date. -/
def concessionTermStart (contract exploration : Nat) (needsWorks : Bool) : Nat :=
  if needsWorks then exploration else contract

/-- Source: DL 226-A/2007 [decreto] art. 35 n.ºs 2–3 (vigor 2023-10-11). At the end of the term the authority may
extend the concession, once, for the time needed to recover authorized, necessary, unrecovered additional
investments (or for hydro plants by the anexo II criterion, `requestedYears`), never beyond 75 years in total. -/
def concessionExtension (term requestedYears : Nat) (eligible alreadyExtended : Bool) : Nat :=
  if eligible && !alreadyExtended then min requestedYears (maxConcessionYears - term) else 0

theorem extension_total_le_75 (term req : Nat) (e a : Bool) (h : concessionTermValid term = true) :
    term + concessionExtension term req e a ≤ 75 := by
  simp [concessionTermValid, maxConcessionYears] at h
  unfold concessionExtension maxConcessionYears; split <;> omega

/-- A concession granted for the full 75 years can never be extended. -/
theorem no_extension_at_75 (req : Nat) (e a : Bool) : concessionExtension 75 req e a = 0 := by
  unfold concessionExtension maxConcessionYears; split <;> simp

/-- Source: DL 226-A/2007 [decreto] art. 35 n.º 4 (vigor 2023-10-11). During an extension no other investment is
allowed except for safety and operability. -/
def investmentAllowedDuringExtension (forSafetyOrOperability : Bool) : Bool := forSafetyOrOperability

/-! ## Article 27 -/

/-- Source: DL 226-A/2007 [decreto] art. 27 n.ºs 1–2 (vigor 1900-01-01). A title may be transferred without
administrative authorization when cumulatively: same river basin, different places, foreseen in the basin plan; no
transfer of public-supply titles to other uses; title requirements met; and, for wastewater licences, the same
parameters, limits and self-monitoring are kept. -/
def freeTransferAllowed (eligibleType sameBasin plannedInPlan publicSupplyToOther requirementsMet : Bool)
    (isWastewater sameParameters : Bool) : Bool :=
  eligibleType && sameBasin && plannedInPlan && !publicSupplyToOther && requirementsMet &&
  (!isWastewater || sameParameters)

/-- Source: DL 226-A/2007 [decreto] art. 27 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The transferor notifies at least one month before the
effective date. -/
def transferNoticeInTime (notified effective : Date) : Bool :=
  decide (notified.toDays ≤ (mesesAntes effective 1).toDays)

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : transferNoticeInTime ⟨2027, 1, 31⟩ ⟨2027, 2, 28⟩ = false := by decide

/-- The authority exercises its preference, or objects, up to 15 working days before the effective
date.

Source: DL 226-A/2007 [decreto] art. 27 n.º 4 (vigor 1900-01-01), "até 15 dias antes da data em que
a transacção produzirá efeitos"; DL 4/2015 [anexo] art. 87 c) (vigor 1900-01-01), counted back. -/
def authorityReactionInTime (C : Cal) (reaction effective : Nat) : Bool :=
  decide (15 ≤ uteisAntes C reaction effective)

/-- The other reading: 15 running days. -/
def authorityReactionInTimeRunning (reaction effective : Nat) : Bool :=
  decide (reaction + 15 ≤ effective)

/-- Whoever reacts in time in working days also does in running days. -/
theorem reaction_working_imp_running (C : Cal) (r e : Nat)
    (h : authorityReactionInTime C r e = true) : authorityReactionInTimeRunning r e = true := by
  have := uteisAntes_le C r e
  simp only [authorityReactionInTime, authorityReactionInTimeRunning, decide_eq_true_eq] at h ⊢
  omega

/-- Effects on 1 June 2026: the last day is 11 May in working days, 17 May in running days. -/
example :
    let d := Date.toDays
    authorityReactionInTime pt (d ⟨2026, 5, 11⟩) (d ⟨2026, 6, 1⟩) = true ∧
    authorityReactionInTime pt (d ⟨2026, 5, 12⟩) (d ⟨2026, 6, 1⟩) = false ∧
    authorityReactionInTimeRunning (d ⟨2026, 5, 17⟩) (d ⟨2026, 6, 1⟩) = true ∧
    authorityReactionInTimeRunning (d ⟨2026, 5, 18⟩) (d ⟨2026, 6, 1⟩) = false := by
  decide +kernel

/-! ## Article 29 -/

/-- Last day for the revision decision, from the latest of the request, the consultations and, if
held, the vistoria.

Source: DL 226-A/2007 [decreto] art. 29 n.º 5 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c), f)
(vigor 1900-01-01). -/
def revisionDecisionDeadline (C : Cal) (request consultations : Nat) (vistoria : Option Nat) :
    Nat :=
  cpaEnd C false (max (max request consultations) (vistoria.getD 0)) 30

/-! ## Article 31 -/

/-- Last day to decide the renunciation. One request for information (day asked, day answered), made
within the first 15 days, suspends the period: the working days left on the day it was asked run
from the answer.

Source: DL 226-A/2007 [decreto] art. 31 n.ºs 3–4 (vigor 1900-01-01), "suspendendo-se o prazo
referido no número anterior até à respectiva apresentação"; DL 4/2015 [anexo] art. 87 c), f) (vigor
1900-01-01). -/
def renunciationDecisionDeadline (C : Cal) (request : Nat) (infoRequest : Option (Nat × Nat)) :
    Nat :=
  match infoRequest with
  | some (asked, answered) =>
      if request ≤ asked ∧ asked ≤ cpaEnd C false request 15 ∧ asked ≤ answered then
        cpaEnd C false answered (45 - uteisAntes C (request + 1) (asked + 1))
      else cpaEnd C false request 45
  | none => cpaEnd C false request 45

theorem renunciation_deadline_ge (C : Cal) (r : Nat) (i : Option (Nat × Nat)) :
    r + 45 ≤ renunciationDecisionDeadline C r i := by
  have h0 := cpa_ge_cont C r 45
  unfold renunciationDecisionDeadline
  split
  · rename_i asked answered
    split
    · have h1 := uteisAntes_le C (r + 1) (asked + 1)
      have h2 := cpa_ge_cont C answered (45 - uteisAntes C (r + 1) (asked + 1))
      omega
    · exact h0
  · exact h0

/-- Request of 2 March 2026: decision until 6 May. With information asked on 9 March and given on 23
March, ten working days later, until 20 May. -/
example :
    let d := Date.toDays
    Date.ofDays (renunciationDecisionDeadline pt (d ⟨2026, 3, 2⟩) none) = ⟨2026, 5, 6⟩ ∧
    Date.ofDays (renunciationDecisionDeadline pt (d ⟨2026, 3, 2⟩)
      (some (d ⟨2026, 3, 9⟩, d ⟨2026, 3, 23⟩))) = ⟨2026, 5, 20⟩ := by
  decide +kernel

/-! ## Article 32 -/

/-- Grounds of revocation of art. 32 n.º 1 (plus those of Lei 58/2005 art. 69 n.ºs 4 and 6, as one input). -/
structure RevocationFacts where
  lei58Ground : Bool
  revisionUnfeasible : Bool      -- a)
  noCaucao : Bool                -- b)
  noSelfMonitoring : Bool        -- c)
  selfMonitoringNotSent : Bool   -- d)
  feeUnpaidSince : Option Date   -- e): last day to pay a fee still unpaid
  art21BreachYears : Nat         -- f): consecutive years, found in audit

/-- Some ground of revocation holds on `today`. The two years of f) are complete and consecutive.

Source: DL 226-A/2007 [decreto] art. 32 n.º 1 (vigor 2012-09-03), "sempre que a mora se prolongue
por mais do que um semestre". -/
def revocationGround (f : RevocationFacts) (today : Date) : Bool :=
  f.lei58Ground || f.revisionUnfeasible || f.noCaucao || f.noSelfMonitoring ||
  f.selfMonitoringNotSent || f.feeUnpaidSince.any (maisDeSeisMeses · today) ||
  decide (2 ≤ f.art21BreachYears)

/-- Source: DL 226-A/2007 [decreto] art. 32 n.ºs 1–2 (vigor 2012-09-03). Revocation is ordered if
some ground holds and the holder, warned, did not cure within the period set. -/
def revoked (f : RevocationFacts) (today : Date) (warned curedInTime : Bool) : Bool :=
  revocationGround f today && warned && !curedInTime

/-- Source: DL 226-A/2007 [decreto] art. 32 n.º 3 (vigor 2012-09-03). Compensation when revision is unfeasible (a)):
unamortized part of investments in fixed installations made on the express premise of a minimum duration, by the
straight-line method over the planned duration. -/
def revocationCompensation (investment : Cents) (plannedMonths elapsedMonths : Nat) (premiseOfDuration : Bool) :
    Cents :=
  if premiseOfDuration && plannedMonths > 0 then
    investment * ((plannedMonths - elapsedMonths : Nat) : Int) / (plannedMonths : Int)
  else 0

theorem compensation_le_investment (i : Cents) (p e : Nat) (b : Bool) (hi : 0 ≤ i) :
    revocationCompensation i p e b ≤ i := by
  unfold revocationCompensation; split
  · rename_i h
    have hp : (0 : Int) < (p : Int) := by simp at h; omega
    have hle : ((p - e : Nat) : Int) ≤ (p : Int) := by omega
    have h1 : i * ((p - e : Nat) : Int) ≤ i * (p : Int) := Int.mul_le_mul_of_nonneg_left hle hi
    have h2 : i * (p : Int) / (p : Int) = i := Int.mul_ediv_cancel i (by omega)
    calc i * ((p - e : Nat) : Int) / (p : Int) ≤ i * (p : Int) / (p : Int) := Int.ediv_le_ediv hp h1
      _ = i := h2
  · exact hi

/-- Last day to return a revoked title.

Source: DL 226-A/2007 [decreto] art. 32 n.º 4 (vigor 2012-09-03), "no prazo de 10 dias"; DL
47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def revokedTitleReturnDeadline (C : Cal) (communicated : Nat) : Nat := ccEnd C communicated 10

/-- Revocation communicated on 7 May 2026: day 10 is Sunday the 17th, and the last day is the 18th.
-/
example :
    Date.ofDays (revokedTitleReturnDeadline pt (Date.toDays ⟨2026, 5, 7⟩)) = ⟨2026, 5, 18⟩ := by
  decide +kernel

/-- Source: DL 226-A/2007 [decreto] art. 32 n.º 5 (vigor 2012-09-03). Any use after the
communication is unlawful, from that same day. -/
def useAfterRevocationUnlawful (communicated useDay : Nat) : Bool := decide (communicated ≤ useDay)

/-! ## Article 33 -/

/-- Lapse of a title. `transmissible`: the authority finds the conditions for the transmission met.
Extinction and inactivity (in complete months) as in e) count only for a non-profit association.

Source: DL 226-A/2007 [decreto] art. 33 (vigor 2012-09-03), "Com a extinção das associações sem fins
lucrativos ou com a cessação da sua atividade durante um ano, sem motivo justificado". -/
def titleLapses (termExpired entityExtinct holderDied transmissible insolvent : Bool)
    (nonProfitAssociation associationExtinct : Bool) (inactiveMonths : Nat) (justified : Bool) :
    Bool :=
  termExpired || entityExtinct || (holderDied && !transmissible) || insolvent ||
  (nonProfitAssociation &&
    (associationExtinct || (decide (12 ≤ inactiveMonths) && !justified)))

/-- The inactivity of a holder that is not such an association never ends the title. -/
theorem inactivity_only_associations (m : Nat) (j : Bool) :
    titleLapses false false false false false false false m j = false := by
  simp [titleLapses]

/-! ## Article 34 -/

/-- Last day to return the title at the end of the licence. The 15 days are two weeks; to the letter
they end one day later.

Source: DL 226-A/2007 [decreto] art. 34 n.º 1 (vigor 2023-02-11), "no prazo de 15 dias"; DL
47344/1966 [anexo] art. 279 b), d), e) (vigor 1900-01-01). -/
def endOfLicenceReturnDeadline (C : Cal) (termEnd : Nat) : Nat := ccEnd C termEnd 15

/-- Last day for the authority to impose corrective measures, from the return of the title.

Source: DL 226-A/2007 [decreto] art. 34 n.º 3 (vigor 2023-02-11); DL 4/2015 [anexo] art. 87 c), f)
(vigor 1900-01-01). -/
def correctiveMeasuresDeadline (C : Cal) (returned : Nat) : Nat := cpaEnd C false returned 30

/-- Licence kinds for automatic renewal (art. 34 n.º 4). -/
inductive RenewKind | wastewater | captacao (withWastewaterLicence : Bool) | associationOccupation
  | fishingHousing | other
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 34 n.º 4 (vigor 2023-02-11). Automatic renewal, for the same term, of the
listed licences when the conditions of attribution and the title obligations are still met and the facts at issue
are unchanged, unless the holder expressly objects. -/
def autoRenewed (k : RenewKind) (conditionsHold factsUnchanged holderObjects : Bool) : Bool :=
  let listed := match k with
    | .wastewater | .associationOccupation | .fishingHousing => true
    | .captacao w => w
    | .other => false
  listed && conditionsHold && factsUnchanged && !holderObjects

/-- Source: DL 226-A/2007 [decreto] art. 34 n.ºs 5 a), 6 (vigor 2023-02-11). Term in years of a fishing-housing title
(30) and maximum term of a research licence (1). -/
def fishingHousingTitleYears : Nat := 30
def researchLicenceMaxYears : Nat := 1

/-- Source: DL 226-A/2007 [decreto] art. 34 n.º 5 b) (vigor 2023-02-11). On death of the holder of a fishing-housing
title it passes to heirs or legatees if the conditions of attribution are still met. -/
def fishingHousingTransmits (conditionsHold : Bool) : Bool := conditionsHold

/-! ## Article 36 -/

/-- Entity nominating the third technician of the vistoria. -/
inductive ThirdTechnician | dgeg | ersar | dgadr | portAuthority | none
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 36 n.º 3 (vigor 1900-01-01). The third technician of the
reversion vistoria (besides the authority's and INAG's) by kind of installation. -/
def thirdTechnician (electricity publicSupply hydroAgri portParticipated : Bool) : ThirdTechnician :=
  if electricity then .dgeg else if publicSupply then .ersar else if hydroAgri then .dgadr
  else if portParticipated then .portAuthority else .none

/-- Last day for the authority to impose measures after the reversion vistoria.

Source: DL 226-A/2007 [decreto] art. 36 n.º 5 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c), f)
(vigor 1900-01-01). -/
def reversionMeasuresDeadline (C : Cal) (vistoria : Nat) : Nat := cpaEnd C false vistoria 30

/-! ## Article 37 -/

/-- Source: DL 226-A/2007 [decreto] art. 37 n.º 1 (vigor 1900-01-01). For a use subject to AIA, the title procedure
may start only after a favourable or conditionally favourable DIA, or a dispensation decision. Not for tenders. -/
inductive DIA | favourable | conditional | unfavourable | dispensed | pending
  deriving DecidableEq, Repr
def titleProcedureMayStart (subjectToAIA byTender : Bool) (d : DIA) : Bool :=
  !subjectToAIA || byTender || d == .favourable || d == .conditional || d == .dispensed

/-- In tenders the next candidate is called, while the tender is valid, if the one before did not
start the AIA in the period of `startLimit`, the same as in art. 21, or if on `today` the AIA is
still suspended, since `suspendedSince`, for more than six months for a reason attributable to it.

Source: DL 226-A/2007 [decreto] art. 37 n.º 2 a)–b) (vigor 1900-01-01), "suspenso por período
superior a seis meses por motivo que lhe seja imputável". -/
def aiaPassToNext (C : Cal) (ranked today : Date) (started : Option Date) (extended : Bool)
    (suspendedSince : Option Date) (attributable tenderValid : Bool) : Bool :=
  tenderValid && (startMissed C ranked today started extended ||
    (suspendedSince.any (maisDeSeisMeses · today) && attributable))

/-! ## Article 41 -/

/-- Source: DL 226-A/2007 [decreto] art. 41 n.º 2 d) (vigor 1900-01-01). Minimum distance (metres) between captações
of different users of the same groundwater body: 100 m, unless the ARH sets another limit on technical grounds. -/
def minWellSpacing (arhLimit : Option Nat) : Nat := arhLimit.getD 100
def wellSpacingOk (sameUser sameWaterBody : Bool) (distance : Nat) (arhLimit : Option Nat) : Bool :=
  sameUser || !sameWaterBody || decide (minWellSpacing arhLimit ≤ distance)

/-- Last day for the report on the works, from their completion.

Source: DL 226-A/2007 [decreto] art. 41 n.º 3 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 c), f)
(vigor 1900-01-01). -/
def wellReportDeadline (C : Cal) (worksCompleted : Nat) : Nat := cpaEnd C false worksCompleted 60

/-- From the completion of the well to the last day to issue the title (41 n.º 3 and 22 n.º 8), the
60 and 15 working days take at least 101 days, plus the delay of the approval. -/
theorem groundwater_chain_ge (C : Cal) (done approvalDelay : Nat) :
    done + 101 + approvalDelay ≤
      groundwaterTitleDeadline C (wellReportDeadline C done + approvalDelay) := by
  have h1 := cpa_weekend_floor C done 60 (by decide)
  have h2 := cpa_weekend_floor C (wellReportDeadline C done + approvalDelay) 15 (by decide)
  unfold groundwaterTitleDeadline
  unfold wellReportDeadline at h2 ⊢
  omega

/-! ## Article 44 -/

/-- Source: DL 226-A/2007 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Captação of public water for irrigation of more
than 50 ha must meet the efficiency rates of the Programa Nacional para o Uso Eficiente da Água. Area in hectares. -/
def irrigationEfficiencyRequired (publicWater : Bool) (hectares : Nat) : Bool := publicWater && decide (50 < hectares)

end Law.Acts.DL_226_A_2007.P013
