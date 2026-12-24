import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.IRC.Rates

/-!
# Varios — batch 1839

## Articles formalized
* DLR 2/2001/M arts. 2, 3 (Madeira IRC rates: 13,3 % general rate, 10,5 % on the first 50 000 € for SMEs,
  8,75 % for startups; territorial scope; six-month construction sites; 30 % reduction of the CIRC art. 87 n.º 4
  and art. 94 n.º 4 rates, 35 % rates kept).
* DL 272/2001 arts. 3, 7, 8, 14, 17, 18 (procedures before the Ministério Público and the conservatória:
  competent MP, 15-day opposition, 10-day reappraisal, conciliation within 15 days, 8-day allegations,
  divorce by mutual consent with the 30-day MP opinion, substitution of the conservador beyond 30 days,
  five-day period for acts of mere expediente).
* DL 263-A/2007 arts. 8, 19 (order of the acts of the «Casa Pronta» procedure, 60-day plantas period;
  10-day prior manifestation of a public preference right, shortened to a shorter legal period, caducidade).
* DL 119/2012 arts. 4, 9, 11, 13, 16, 17 (Fundo Sanitário revenue with 10 % of other DGAV fees; taxa de
  segurança alimentar mais 5–8 €/m² and its exemption; 3-year retention; two-year cap on the suspension
  sanction; 30-day period for the portarias; 2012 pro-rata reduction and 60-day payment).
* DL 107/2012 arts. 3, 4, 6, 11 (ICT procurement: information to AMA before the procedure or within 30 days
  for urgent ones; 8-day eligibility answer; 15-day binding opinion, tacit positive, suspension, 10-day
  reappraisal; entry into force 120 days after publication).
* DL 96/2024 art. 13 (nominative list notified and published within 20 days of entry into force).
* DL 9-A/2025 art. 8 (temporal application of the amended DL 79/2014 by starting school year; transitional
  supplement and grant for cycles begun up to 2024-2025).
* Portaria 363/2010 art. 5 (certificate within 30 days, suspended during conformity tests).

Triaged: DL 263-A/2007 art. 28 (`superseded`, transitional rules expired on 2007-12-31).

## Modelling choices and readings
* Rates are `Rate` (milli-percent), money `Cents`. The Madeira schedules reuse `Law.IRC.Schedule`
  (`Law/IRC/Rates.lean`, CIRC art. 87 read from the DB in this session: 17 %, 15 % on the first 50 000 €,
  12,5 % for startups, 25 % / 35 % for non-residents without PE). Withholding rates of CIRC art. 94 n.º 4
  (25 %, 21,5 % for members of statutory bodies) are defined locally with their source.
* DLR 2/2001/M art. 2 n.º 6 (de minimis) is a `Bool` input; when false the reduced rates of n.ºs 5/8 are not
  available and the whole matéria coletável is taxed at 13,3 %.
* DLR 2/2001/M art. 2 n.º 3 "exceder seis meses": the site's end day is after the same day six months later
  (`Law.Prazos.addMonths`); n.º 4: the start is the start of activity of that site, preparatory work included,
  and interruptions are not deducted (so the duration is just end − start).
* Day periods "no prazo de N dias" are given as day numbers (`Nat`), the period ending on trigger + N; holiday
  and working-day transfers are modelled only for DL 272/2001 art. 3 n.º 6. Where the trigger is a
  fixed date in the DB the date is computed
  with `Date.addDays`: DL 119/2012 art. 19 (day after publication on 2012-06-15), DL 96/2024 art. 30 (day after
  publication on 2024-11-28), DL 107/2012 art. 11 (120 days after publication on 2012-05-18).
* DL 272/2001 art. 3 n.º 6: the end of the period to sue passes from a Sunday, a holiday or the
  judicial holidays (Código Civil, arts. 279 e) and 296). The day numbers are those of
  `Date.toDays`. The other reading: the application may be filed during the judicial holidays, so
  they are not equated to Sundays.
* School years in DL 9-A/2025 art. 8 are identified by their first calendar year (2025 = 2025-2026).
* Judgment facts ("mais idóneo", "acautela devidamente os interesses dos menores", the art. 4 n.º 2 DL 107/2012
  assessment, "em função da gravidade") are `Bool` inputs.
* DL 119/2012 art. 9 n.º 2: the "desde que" conditions a) and b) are read as applying to both alternatives
  (area under 2000 m² or microempresa).

## Findings
* `urgent_conditions_unsatisfiable` (depends on the reading): by DL 107/2012 art. 6 n.º 1 the
  conditions of a conditioned opinion are met «antes do início do procedimento de contratação». In
  urgent procurement the information reaches AMA only «no prazo de 30 dias após o início do
  procedimento de contratação» (art. 3 n.º 4), and the 15 days for the opinion run from that
  communication (art. 6 n.º 2). If n.º 1 applies as it stands to the urgent case, the opinion comes
  after the start and its conditions can never be met in time. If «antes do início» is only for the
  procedure that has not started when the opinion is given, the conditions of an urgent one are met
  afterwards and the defect disappears. No paragraph adapts n.º 1 to the urgent case; n.º 2 adapts
  only the period («consoante o caso»).

## Notes (not findings)
* DLR 2/2001/M art. 2: the reduced SME and startup rates are exactly 70 % of the national ones
  (`madeira_sme_rates_seventy_pct`); the general rate 13,3 % is about 78,2 % of the national 17 %
  (`madeira_general_reduction`), i.e. a reduction of about 21,8 %, not 30 %. Madeira tax never exceeds the
  national tax on the same schedule type (`madeira_le_national_sme`, `madeira_le_national_general`).
* DLR 2/2001/M art. 2 n.º 2 says "As taxas" for the single rate of n.º 1; n.º 2 c) is contained in a)
  (`scope_c_within_a`); n.º 6 still cites Regulamento (CE) n.º 1998/2006; n.º 4 says "estaleiros de construção,
  de fiscalização ou de montagem" where n.º 3 says "de instalação". Drafting slips with no effect.
* DLR 2/2001/M art. 3 n.º 3: the 35 % exception repeats the exception of n.º 1 (`definitive_withholding_coherent`).
* DL 272/2001 art. 3: the DB text repeats a fragment of n.º 6 after n.º 5 (artefact). N.º 3 names whom to cite
  only for art. 2 n.º 1 a) and b); for c) and d) no citation rule is given (`citation_none_for_c_d`).
* DL 272/2001 art. 14 n.º 4 refers to «a conferência prevista no número anterior», but n.º 3 no longer provides
  for a conferência; the MP referral simply precedes the decree.
* DL 107/2012 mixes AMA, I. P. and ARTE, I. P. after the 2025/2026 amendments; art. 4 gives no consequence for
  missing the 8-day answer, but art. 6 n.º 3 (tacit positive opinion after 15 days) covers it
  (`eligibility_within_opinion_window`). Art. 6 n.º 5 gives no consequence for missing the 10-day period.
* DL 96/2024 produces effects from 2024-11-01, before its entry into force on 2024-11-29.
* DL 263-A/2007 art. 8 n.º 10 does not say from when the 60 days run; it is a parameter (days elapsed).

## Left out
DL 272/2001 art. 17 n.ºs 1, 3, 4 (exclusive competence, effects equal to judgments), art. 14 n.º 8 (renvoi),
DL 263-A/2007 art. 8 n.ºs 2, 3, 5–9 (optional requests, dispensation of the escritura, competence, plantas
logistics), DL 119/2012 art. 4 n.º 2 (list of fees counted in c)) and art. 9 n.º 3 (definition),
DL 107/2012 art. 3 n.ºs 2, 6, art. 6 n.ºs 6–7 (communication channels), Portaria 363/2010 art. 5 n.ºs 3–5
(tests at any time, public list, certified programs bound by the requirements).
-/

namespace Law.Acts.Varios.P1839

open Law Law.Date
open Law.Prazos (calendario ccEndJuizo)

/-! ## DLR 2/2001/M art. 2 — Madeira IRC rates -/

/-- Source: DLR 2/2001/M [corpo] art. 2 n.º 1 (vigor 2025-12-31). Madeira rate for CIRC art. 87 n.ºs 1 and 5:
13,3 %. -/
def madeiraGeneralRate : Rate := 13300

/-- Source: DLR 2/2001/M [corpo] art. 2 n.º 5 (vigor 2025-12-31). SME rate on the first 50 000 € of matéria
coletável: 10,5 %, the n.º 1 rate on the excess. -/
def madeiraSmeRate : Rate := 10500

/-- Source: DLR 2/2001/M [corpo] art. 2 n.º 8 (vigor 2025-12-31). Startup: the n.º 5 rate reduced to 8,75 %. -/
def madeiraStartupRate : Rate := 8750

/-- Source: DLR 2/2001/M [corpo] art. 2 n.º 5 (vigor 2025-12-31). "primeiros 50 000 euros", in cents. -/
def madeiraSmeBand : Cents := 5000000

/-- Where the taxpayer has its seat or effective management. -/
inductive Seat
  | madeira
  | otherNational   -- "noutra circunscrição"
  | abroad          -- "fora do território nacional"
  deriving DecidableEq, Repr

structure MadeiraFacts where
  seat : Seat
  /-- estabelecimento estável na RAM -/
  peInMadeira : Bool
  /-- sucursais, delegações, … representação permanente sem personalidade jurídica na RAM -/
  representationInMadeira : Bool
  /-- "exerçam, diretamente e a título principal, uma atividade … agrícola, comercial ou industrial" -/
  principalActivity : Bool
  /-- PME / Small Mid Cap (anexo ao DL 372/2007) -/
  sme : Bool
  /-- startup (Lei 21/2023) meeting its art. 2 n.º 1 f) -/
  startup : Bool
  /-- n.º 6: within the de minimis rules -/
  withinDeMinimis : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 2/2001/M [corpo] art. 2 n.º 2 a)–c) (vigor 2025-12-31). Taxpayers to whom the Madeira rates
apply. -/
def inScope (f : MadeiraFacts) : Bool :=
  (f.seat == .madeira || f.peInMadeira)                              -- a)
  || (f.seat == .otherNational && f.representationInMadeira)          -- b)
  || (f.seat == .abroad && f.peInMadeira)                             -- c)

/-- Alínea c) adds nothing to alínea a) ("estabelecimento estável na Região"). -/
theorem scope_c_within_a (f : MadeiraFacts) :
    inScope f = ((f.seat == .madeira || f.peInMadeira)
      || (f.seat == .otherNational && f.representationInMadeira)) := by
  cases f with
  | mk s pe r a b c d => cases s <;> cases pe <;> cases r <;> rfl

/-- Source: DLR 2/2001/M [corpo] art. 2 n.ºs 3–4 (vigor 2025-12-31). A construction, installation or assembly
site (and related coordination/supervision) is a permanent representation when it exceeds six months, counted
per site from the start of activity including preparatory work, interruptions not deducted. -/
def siteIsRepresentation (start finish : Date) : Bool :=
  decide (Law.Prazos.addMonths start 6 < finish)

/-- Source: DLR 2/2001/M [corpo] art. 2 n.ºs 1, 5, 6, 8 (vigor 2025-12-31). Schedule applicable in Madeira:
10,5 % (8,75 % for startups) on the first 50 000 € for qualifying SMEs within de minimis, 13,3 % otherwise. -/
def madeiraSchedule (f : MadeiraFacts) : Law.IRC.Schedule :=
  if f.principalActivity && f.sme && f.withinDeMinimis then
    .split (if f.startup then madeiraStartupRate else madeiraSmeRate) madeiraSmeBand madeiraGeneralRate
  else .flat madeiraGeneralRate

/-- The SME and startup rates are exactly 70 % of the national CIRC art. 87 n.ºs 2 and 8 rates. -/
theorem madeira_sme_rates_seventy_pct :
    madeiraSmeRate * 10 = 15000 * 7 ∧ madeiraStartupRate * 10 = 12500 * 7 ∧
    Law.IRC.smeSchedule = .split 15000 madeiraSmeBand 17000 ∧
    Law.IRC.startupSchedule = .split 12500 madeiraSmeBand 17000 := by decide

/-- The general rate is not a 30 % reduction of the national 17 %: it is 782 ‰ of it (rounded down),
i.e. 11,9 % < 13,3 %. -/
theorem madeira_general_reduction :
    Law.IRC.general = .flat 17000 ∧ madeiraGeneralRate * 1000 / 17000 = 782 ∧
    17000 * 7 / 10 < madeiraGeneralRate := by decide

/-- On the same schedule type, Madeira tax never exceeds the national tax (SME / startup). -/
theorem madeira_le_national_sme (startup : Bool) (x : Int) (hx : 0 ≤ x) :
    (Law.IRC.Schedule.split (if startup then madeiraStartupRate else madeiraSmeRate) madeiraSmeBand
        madeiraGeneralRate).tax x ≤
      (if startup then Law.IRC.startupSchedule else Law.IRC.smeSchedule).tax x := by
  cases startup <;>
    simp only [Law.IRC.Schedule.tax, Law.IRC.startupSchedule, Law.IRC.smeSchedule, Law.IRC.smeThreshold,
      madeiraStartupRate, madeiraSmeRate, madeiraSmeBand, madeiraGeneralRate, Bool.false_eq_true,
      if_true, if_false] <;> omega

theorem madeira_le_national_general (x : Int) (hx : 0 ≤ x) :
    (Law.IRC.Schedule.flat madeiraGeneralRate).tax x ≤ Law.IRC.general.tax x := by
  simp only [Law.IRC.Schedule.tax, Law.IRC.general, madeiraGeneralRate]; omega

/-- Without de minimis room the startup and SME flags are inert. -/
theorem no_de_minimis_flat (f : MadeiraFacts) (h : f.withinDeMinimis = false) :
    madeiraSchedule f = .flat madeiraGeneralRate := by
  simp [madeiraSchedule, h]

/-! ## DLR 2/2001/M art. 3 — other CIRC rates -/

/-- Source: Lei 2/2014 [anexo] art. 94 n.º 4 (vigor 1900-01-01). National withholding rates: 25 %, and 21,5 %
for remunerations of members of statutory bodies (n.º 1 d)). -/
def nationalWithholding (statutoryBody : Bool) : Rate := if statutoryBody then 21500 else 25000

/-- 30 % reduction of a rate (exact for the rates involved, all multiples of 10 milli-percent). -/
def reduce30 (r : Rate) : Rate := r * 7 / 10

/-- Source: DLR 2/2001/M [corpo] art. 3 n.º 1 (vigor 2025-07-03). Non-resident without PE: the CIRC art. 87
n.º 4 rate (`national`) reduced by 30 %, except the 35 % rates of alíneas d), h), i), which are kept.
`special` = the income falls under d), h) or i). -/
def madeiraNonResidentRate (special : Bool) (national : Rate) : Rate :=
  if special then 35000 else reduce30 national

/-- Source: DLR 2/2001/M [corpo] art. 3 n.º 2 (vigor 2025-07-03). Withholding rates of CIRC art. 94 n.º 4
reduced by 30 %. -/
def madeiraWithholding (statutoryBody : Bool) : Rate := reduce30 (nationalWithholding statutoryBody)

/-- Source: DLR 2/2001/M [corpo] art. 3 n.º 3 (vigor 2025-07-03). Definitive withholdings: the corresponding
art. 2 / art. 3 n.º 1 rate, except income taxed at 35 %, which keeps 35 %. -/
def madeiraDefinitiveWithholding (nationalRate correspondingMadeira : Rate) : Rate :=
  if nationalRate = 35000 then 35000 else correspondingMadeira

theorem madeira_withholding_values :
    madeiraWithholding false = 17500 ∧ madeiraWithholding true = 15050 ∧
    madeiraNonResidentRate false 25000 = 17500 := by decide

/-- N.º 3 agrees with n.º 1 on the non-resident rates of CIRC art. 87 n.º 4 (25 % or 35 %). -/
theorem definitive_withholding_coherent (special : Bool) :
    let nat : Rate := if special then 35000 else 25000
    madeiraDefinitiveWithholding nat (madeiraNonResidentRate special nat) =
      madeiraNonResidentRate special nat := by
  cases special <;> decide

/-! ## DL 272/2001 art. 3 — procedure before the Ministério Público -/

/-- The four requests of DL 272/2001 art. 2 n.º 1 (read in this session). -/
inductive MPRequest
  | a_suprimento      -- suprimento do consentimento
  | b_autorizacao     -- autorização ao representante legal
  | c_alienacaoAusente
  | d_confirmacao
  deriving DecidableEq, Repr

inductive MPCourt
  | appointmentCourt   -- tribunal do processo de nomeação do representante
  | curadoriaCourt     -- tribunal do processo de curadoria
  | residenceCourt     -- 1.ª instância competente, circunscrição da residência do representante
  deriving DecidableEq, Repr

/-- Source: DL 272/2001 [corpo] art. 3 n.º 1 (vigor 2019-02-10). The MP agent to whom the request is filed. -/
def mpCourt (req : MPRequest) (judiciallyAppointed : Bool) : MPCourt :=
  if judiciallyAppointed then .appointmentCourt
  else if req = .c_alienacaoAusente then .curadoriaCourt
  else .residenceCourt

/-- Who is cited (art. 3 n.º 3). -/
inductive CitedParty
  | representativeCuratorOrRelatives  -- a): representante / procurador / curador, cônjuge ou parente, e o maior acompanhado que possa agir
  | nearestSuccessibleRelative        -- b)
  deriving DecidableEq, Repr

/-- Source: DL 272/2001 [corpo] art. 3 n.ºs 3–4 (vigor 2019-02-10). Citation rule by request; n.º 4 extends a)
to suprimento where acompanhamento or absence is not yet decreed, which is already a request of type a). -/
def citedParty : MPRequest → Option CitedParty
  | .a_suprimento => some .representativeCuratorOrRelatives
  | .b_autorizacao => some .nearestSuccessibleRelative
  | _ => none

theorem citation_none_for_c_d :
    citedParty .c_alienacaoAusente = none ∧ citedParty .d_confirmacao = none := ⟨rfl, rfl⟩

/-- Source: DL 272/2001 [corpo] art. 3 n.º 3 (vigor 2019-02-10). Opposition within 15 days of citation. -/
def mpOppositionTimely (citation filing : Nat) : Bool := filing ≤ citation + 15

/-- Source: DL 272/2001 [corpo] art. 3 n.º 5 (vigor 2019-02-10). The MP decides only after the admitted evidence,
the other diligences and, when its opinion is mandatory, hearing the family council. -/
def mpMayDecide (evidenceDone diligencesDone councilMandatory councilHeard : Bool) : Bool :=
  evidenceDone && diligencesDone && (!councilMandatory || councilHeard)

/-- Source: DL 272/2001 [corpo] art. 3 n.º 6 (vigor 2019-02-10). Reappraisal by action in court, within 10 days
of notification of the decision, by the applicant or an interested party who opposed. -/
def mayRequestReappraisal (isApplicant opposed : Bool) (notification filing : Nat) : Bool :=
  (isApplicant || opposed) && filing ≤ ccEndJuizo calendario notification 10

/-- The ten days end on 24 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [(⟨2025, 9, 1⟩ : Date), ⟨2025, 9, 2⟩].map (fun d =>
    mayRequestReappraisal true false (Date.toDays ⟨2025, 7, 14⟩) d.toDays) = [true, false] := by
  decide +kernel

/-! ## DL 272/2001 arts. 7, 8 — procedure in the conservatória -/

inductive ConsStep
  | granted                     -- declara a procedência
  | noDeclaration               -- pressupostos not met: art. 7 says nothing further
  | conciliation (byDay : Nat)  -- tentativa de conciliação
  deriving DecidableEq, Repr

/-- Source: DL 272/2001 [corpo] art. 7 n.ºs 2–4 (vigor 1900-01-01). Opposition within 15 days of citation;
without opposition the facts are confessed and the conservador grants once the legal requirements are verified;
with opposition a conciliation is held within 15 days. -/
def art7Step (opposedInTime pressupostos : Bool) (oppositionDay : Nat) : ConsStep :=
  if opposedInTime then .conciliation (oppositionDay + 15)
  else if pressupostos then .granted else .noDeclaration

/-- Source: DL 272/2001 [corpo] art. 7 n.º 2 (vigor 1900-01-01). -/
def consOppositionTimely (citation filing : Nat) : Bool := filing ≤ citation + 15

/-- Source: DL 272/2001 [corpo] art. 8 (vigor 1900-01-01). After opposition and failed agreement the parties have
eight days from notification to allege and request new evidence; then the case goes to the court of 1.ª instância
of the conservatória's area. -/
def art8Remission (opposed agreement : Bool) : Bool := opposed && !agreement

/-- Source: DL 272/2001 [corpo] art. 8 (vigor 1900-01-01). -/
def art8AllegationTimely (notification filing : Nat) : Bool := filing ≤ notification + 8

/-! ## DL 272/2001 art. 14 — separation and divorce by mutual consent -/

inductive DivorceOutcome
  | decreed
  | awaitingMP (byDay : Nat)   -- MP to pronounce within 30 days
  | newVista                   -- new agreement → new vista to MP
  | remittedToCourt
  | none_                      -- spouses dropped the purpose
  deriving DecidableEq, Repr

/-- Inputs of art. 14 n.ºs 3–7. -/
structure DivorceFacts where
  maintainPurpose : Bool        -- mantendo os cônjuges o propósito de se divorciar
  pressupostos : Bool           -- art. 12 n.º 5 verification
  parentalAgreement : Bool      -- acordo sobre o poder paternal relativo a filhos menores
  referralDay : Nat
  mpPronounced : Bool
  mpApproves : Bool             -- "acautela devidamente os interesses dos menores"
  alteredAsIndicated : Bool
  newAgreement : Bool
  deriving DecidableEq, Repr

/-- Source: DL 272/2001 [corpo] art. 14 n.ºs 3–7 (vigor 2013-09-01). Decision flow of the conservatória. -/
def divorceOutcome (f : DivorceFacts) : DivorceOutcome :=
  if !f.maintainPurpose then .none_
  else if !f.parentalAgreement then (if f.pressupostos then .decreed else .none_)
  else if !f.mpPronounced then .awaitingMP (f.referralDay + 30)
  else if f.mpApproves || f.alteredAsIndicated then (if f.pressupostos then .decreed else .none_)
  else if f.newAgreement then .newVista
  else .remittedToCourt

/-- With a parental agreement, a decree requires the MP's approval or conformity with its indications. -/
theorem decree_with_children_needs_mp (f : DivorceFacts) (hc : f.parentalAgreement = true)
    (hd : divorceOutcome f = .decreed) :
    f.mpPronounced = true ∧ (f.mpApproves = true ∨ f.alteredAsIndicated = true) := by
  revert hd; cases f with
  | mk a b c d e g h i =>
    simp only at hc; subst hc
    cases a <;> cases b <;> cases e <;> cases g <;> cases h <;> cases i <;> simp [divorceOutcome]

/-! ## DL 272/2001 arts. 17, 18 -/

/-- Source: DL 272/2001 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The conservador is replaced (same or bordering
concelho) when vacancy, leave or impediment is presumed to exceed 30 days. -/
def substitutionRequired (presumedDays : Nat) : Bool := presumedDays > 30

/-- Source: DL 272/2001 [corpo] art. 17 n.º 5 (vigor 1900-01-01). A conservador who practises law may not accept
a mandate in these processes. -/
def mayAcceptMandate (isConservador : Bool) : Bool := !isConservador

/-- Source: DL 272/2001 [corpo] art. 18 (vigor 1900-01-01). Acts of mere expediente by registry staff: five days. -/
def expedienteTimely (trigger act : Nat) : Bool := act ≤ trigger + 5

/-! ## DL 263-A/2007 art. 8 — order of acts -/

inductive CPAct
  | a_diario | b_documentos | c_imt | d_emolumentos | e_assinaturas | f_fichaTecnica | g_registos
  | h_licenca
  deriving DecidableEq, Repr

/-- Source: DL 263-A/2007 [corpo] art. 8 n.º 1 (vigor 2009-05-22). Acts in the order indicated; reading of the
documents may be waived on request (n.º 4). -/
def cpOrder : List CPAct :=
  [.a_diario, .b_documentos, .c_imt, .d_emolumentos, .e_assinaturas, .f_fichaTecnica, .g_registos, .h_licenca]

def cpRank (x : CPAct) : Nat := cpOrder.idxOf x

/-- IMT is paid before signatures (the deal is celebrated) and before registration, as n.º 1 c) requires
("pagamento prévio à celebração"). -/
theorem imt_before_signature_and_registration :
    cpRank .c_imt < cpRank .e_assinaturas ∧ cpRank .e_assinaturas < cpRank .g_registos := by decide

/-- Source: DL 263-A/2007 [corpo] art. 8 n.º 10 (vigor 2009-05-22). The tax administration must ask the interested
party for the plantas when they are not deposited at the câmara or not made available within 60 days
(`daysElapsed`: days since the period began; start not stated). -/
def taxAuthorityMustAsk (deposited madeAvailable : Bool) (daysElapsed : Nat) : Bool :=
  !deposited || (!madeAvailable && daysElapsed > 60)

/-! ## DL 263-A/2007 art. 19 — public preference rights -/

/-- Source: DL 263-A/2007 [corpo] art. 19 n.ºs 2–3 (vigor 1900-01-01). Period for the prior manifestation:
10 days from the inscription of the alienation, reduced to the legal preference period if shorter. -/
def manifestationPeriod (legalPeriod : Nat) : Nat := min 10 legalPeriod

/-- Source: DL 263-A/2007 [corpo] art. 19 n.ºs 1, 4, 5 (vigor 1900-01-01). Whether a public entity's legal
preference right survives: it needs a timely prior manifestation when the alienante used the art. 18 faculty,
except for alienations under DL 135/2004. -/
def preferenceSurvives (publicEntity alienanteUsedFaculty dl135 : Bool) (legalPeriod inscription : Nat)
    (manifestation : Option Nat) : Bool :=
  if !publicEntity || !alienanteUsedFaculty || dl135 then true
  else match manifestation with
    | some d => d ≤ inscription + manifestationPeriod legalPeriod
    | none => false

theorem manifestation_never_longer (legalPeriod : Nat) :
    manifestationPeriod legalPeriod ≤ 10 ∧ manifestationPeriod legalPeriod ≤ legalPeriod := by
  unfold manifestationPeriod; omega

/-! ## DL 119/2012 — Fundo Sanitário e de Segurança Alimentar Mais -/

/-- Source: DL 119/2012 [corpo] art. 4 n.º 1 a)–e) (vigor 1900-01-01). Fund revenue: the carcass-collection fee,
the taxa de segurança alimentar mais, 10 % of other DGAV fees, other assigned fees and other revenue (in cents;
the 10 % share is kept exact in tenths of a cent). -/
def fundRevenueTenthCents (carcassFee foodSafetyFee otherDgavFees assigned other : Cents) : Int :=
  10 * (carcassFee + foodSafetyFee + assigned + other) + otherDgavFees

/-- Source: DL 119/2012 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The portaria fixes the annual fee between 5 € and
8 € per m² of sales area. -/
def feePerM2Valid (perM2 : Cents) : Bool := 500 ≤ perM2 && perM2 ≤ 800

/-- Source: DL 119/2012 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Exemption: sales area under 2000 m² or owned by
a microempresa, provided neither the company (banners) nor its group has an accumulated national sales area of
6000 m² or more. -/
def foodFeeExempt (area : Nat) (micro : Bool) (companyArea groupArea : Nat) : Bool :=
  (area < 2000 || micro) && companyArea < 6000 && groupArea < 6000

/-- Source: DL 119/2012 [corpo] art. 9 n.ºs 1–2 (vigor 1900-01-01). Annual fee in cents. -/
def foodFee (perM2 : Cents) (area : Nat) (micro : Bool) (companyArea groupArea : Nat) : Cents :=
  if foodFeeExempt area micro companyArea groupArea then 0 else perM2 * area

/-- A shop of 6000 m² or more is never exempt (its company's accumulated area includes it). -/
theorem large_shop_never_exempt (area companyArea groupArea : Nat) (micro : Bool)
    (h : 6000 ≤ area) (hc : area ≤ companyArea) :
    foodFeeExempt area micro companyArea groupArea = false := by
  simp [foodFeeExempt]; omega

/-- A microempresa shop between 2000 and 5999 m² outside any large chain is exempt, a shop of 1999 m² in a
chain of 6000 m² is not. -/
theorem exemption_turns_on_chain :
    foodFeeExempt 5999 true 5999 5999 = true ∧ foodFeeExempt 1999 false 6000 0 = false := by decide

/-- Source: DL 119/2012 [corpo] art. 11 (vigor 2017-07-01). Payment proofs must be kept for at least 3 years. -/
def mustKeepProof (paid asked : Date) : Bool := decide (asked ≤ Law.Prazos.addMonths paid 36)

/-- Source: DL 119/2012 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). Accessory sanctions only together with a
coima; suspension of authorisations lasts at most two years from the final conviction. -/
def suspensionValid (withCoima : Bool) (finalDecision ends : Date) : Bool :=
  withCoima && decide (ends ≤ Law.Prazos.addMonths finalDecision 24)

/-- Source: DL 119/2012 [corpo] art. 19 (vigor 1900-01-01). Entry into force: the day after publication
(2012-06-15, DR n.º 115/2012). -/
def dl119EntryIntoForce : Date := Date.addDays ⟨2012, 6, 15⟩ 1

/-- Source: DL 119/2012 [corpo] art. 16 (vigor 1900-01-01). The portarias of arts. 6 and 9 are due within 30 days
of entry into force. -/
def portariaDeadline : Date := Date.addDays dl119EntryIntoForce 30

theorem portariaDeadline_value : dl119EntryIntoForce = ⟨2012, 6, 16⟩ ∧ portariaDeadline = ⟨2012, 7, 16⟩ := by
  decide +kernel

/-- Complete months of a year elapsed at date `t` (`t` not the last day of its month). -/
def completeMonths (t : Date) : Nat := t.m - 1

/-- Source: DL 119/2012 [corpo] art. 17 n.º 1 (vigor 1900-01-01). 2012 bounds reduced in proportion to the complete
months elapsed at entry into force; result in twelfths of a cent (exact). -/
def bound2012Twelfths (bound : Cents) : Int := bound * (12 - completeMonths dl119EntryIntoForce)

/-- In 2012 the per-m² range was 7/12 of 5–8 €: about 2,92 € to 4,67 €. -/
theorem bounds2012 :
    completeMonths dl119EntryIntoForce = 5 ∧ bound2012Twelfths 500 = 3500 ∧ bound2012Twelfths 800 = 5600 := by
  decide +kernel

/-- Source: DL 119/2012 [corpo] art. 17 n.º 2 (vigor 1900-01-01). The 2012 fee is paid within 60 days of the entry
into force of the art. 9 portaria. -/
def payment2012Timely (portariaInForce paid : Nat) : Bool := paid ≤ portariaInForce + 60

/-! ## DL 107/2012 — ICT procurement -/

/-- Source: DL 107/2012 [decreto] art. 3 n.ºs 1, 4 (vigor 2026-05-01). Information to AMA before the procedure
starts; for urgent procurement (CCP art. 24 n.º 1 c)) within 30 days after the start. -/
def informationTimely (urgent : Bool) (procedureStart info : Nat) : Bool :=
  if urgent then procedureStart ≤ info && info ≤ procedureStart + 30 else info < procedureStart

/-- Source: DL 107/2012 [decreto] art. 4 n.ºs 1, 3 (vigor 2026-05-01). AMA answers within eight days whether the
contract is subject to a prior opinion; not applicable to art. 1 n.ºs 3–4 contracts. `assessedSubject` is the
art. 4 n.º 2 assessment (judgment). -/
def subjectToOpinion (excludedArt1 assessedSubject requestedByBody : Bool) : Bool :=
  !excludedArt1 && (assessedSubject || requestedByBody)

/-- Source: DL 107/2012 [decreto] art. 4 n.º 1 (vigor 2026-05-01). -/
def eligibilityTimely (info answer : Nat) : Bool := answer ≤ info + 8

inductive Opinion | positive | conditioned | negative
  deriving DecidableEq, Repr

/-- Source: DL 107/2012 [decreto] art. 6 n.ºs 2, 4 (vigor 2026-05-01). 15 days from the information (or the
art. 3 n.º 4 communication), suspended while new elements are requested. -/
def opinionDeadline (trigger suspendedDays : Nat) : Nat := trigger + 15 + suspendedDays

/-- Source: DL 107/2012 [decreto] art. 6 n.ºs 1, 3 (vigor 2026-05-01). Opinion in force on day `today`:
the opinion issued in time, or a tacit positive opinion once the period ran out. -/
def effectiveOpinion (trigger suspendedDays today : Nat) (issued : Option (Nat × Opinion)) : Option Opinion :=
  let dl := opinionDeadline trigger suspendedDays
  match issued with
  | some (d, o) => if d ≤ dl then some o else if today > dl then some .positive else none
  | none => if today > dl then some .positive else none

/-- Source: DL 107/2012 [decreto] art. 6 n.º 5 (vigor 2026-05-01). Reformulated information is appraised within
10 days of receipt. -/
def reformulationTimely (received appraised : Nat) : Bool := appraised ≤ received + 10

theorem tacit_positive (trigger s today : Nat) (h : today > opinionDeadline trigger s) :
    effectiveOpinion trigger s today none = some .positive := by
  simp [effectiveOpinion, h]

/-- The 8-day eligibility answer always falls inside the 15-day opinion window, so a missed answer is covered by
the tacit positive opinion. -/
theorem eligibility_within_opinion_window (info answer s : Nat) (h : eligibilityTimely info answer = true) :
    answer ≤ opinionDeadline info s := by
  simp [eligibilityTimely, opinionDeadline] at *; omega

/-- Source: DL 107/2012 [decreto] art. 6 n.º 1 (vigor 2026-05-01). Conditions of a conditioned
opinion must be complied with before the procedure starts; applied as it stands also to urgent
procurement (the other reading is in Findings). -/
def conditionsInTime (opinionDay compliedDay procedureStart : Nat) : Bool :=
  opinionDay ≤ compliedDay && compliedDay < procedureStart

/-- Finding (depends on the reading): if art. 6 n.º 1 applies as it stands to urgent procurement,
the information (hence the opinion) comes after the start and the conditions can never be met «antes
do início do procedimento de contratação». There is no defect if that limit is only for procedures
not yet started. -/
theorem urgent_conditions_unsatisfiable (start info opinionDay complied : Nat)
    (hinfo : informationTimely true start info = true) (hop : info ≤ opinionDay) :
    conditionsInTime opinionDay complied start = false := by
  simp [informationTimely, conditionsInTime] at *; omega

/-- Source: DL 107/2012 [decreto] art. 11 (vigor 1900-01-01). Entry into force 120 days after publication
(2012-05-18), art. 1 n.º 5 on the following day. -/
def dl107EntryIntoForce : Date := Date.addDays ⟨2012, 5, 18⟩ 120

/-- Source: DL 107/2012 [decreto] art. 11 (vigor 1900-01-01). Exception for art. 1 n.º 5. -/
def dl107Art1n5EntryIntoForce : Date := Date.addDays ⟨2012, 5, 18⟩ 1

theorem dl107_dates : dl107EntryIntoForce = ⟨2012, 9, 15⟩ ∧ dl107Art1n5EntryIntoForce = ⟨2012, 5, 19⟩ := by
  decide +kernel

/-! ## DL 96/2024 art. 13 -/

/-- Source: DL 96/2024 [corpo] art. 30 (vigor 1900-01-01). Entry into force the day after publication
(2024-11-28); effects from 2024-11-01. -/
def dl96EntryIntoForce : Date := Date.addDays ⟨2024, 11, 28⟩ 1

/-- Source: DL 96/2024 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The nominative list is notified to each worker
and published on the SGPCM site within 20 days of entry into force. -/
def listDeadline : Date := Date.addDays dl96EntryIntoForce 20

/-- Source: DL 96/2024 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). The list, approved by dispatch, is validly
disclosed when notified and published by the deadline. -/
def listDisclosureOk (approved notifiedEach published : Bool) (lastAct : Date) : Bool :=
  approved && notifiedEach && published && decide (lastAct ≤ listDeadline)

theorem listDeadline_value : dl96EntryIntoForce = ⟨2024, 11, 29⟩ ∧ listDeadline = ⟨2024, 12, 19⟩ := by
  decide +kernel

/-! ## DL 9-A/2025 art. 8 -/

/-- Source: DL 9-A/2025 [decreto] art. 8 n.º 1 (vigor 2026-01-15). The amended DL 79/2014 applies to master's
cycles begun from 2025-2026 (school years by first calendar year); chapter VIII and art. 32-A apply at once
(n.º 2 a)), `immediatePart`. -/
def amendedRegimeApplies (cycleStart : Nat) (immediatePart : Bool) : Bool := immediatePart || cycleStart ≥ 2025

/-- Source: DL 9-A/2025 [decreto] art. 8 n.º 3 a) (vigor 2026-01-15). Supplement for cooperating supervisors of
cycles begun up to 2024-2025, for supervision from 2025-2026, when they have no reduction of teaching time. -/
def transitionalSupplement (cycleStart supervisionYear : Nat) (hasReduction : Bool) : Bool :=
  cycleStart ≤ 2024 && supervisionYear ≥ 2025 && !hasReduction

/-- Source: DL 9-A/2025 [decreto] art. 8 n.º 3 b) (vigor 2026-01-15). Grant to students of cycles begun up to
2024-2025 attending, from 2025-2026, the final semester(s) coinciding with supervised teaching practice. -/
def transitionalGrant (cycleStart attendanceYear : Nat) (finalSemestersSupervisedPractice : Bool) : Bool :=
  cycleStart ≤ 2024 && attendanceYear ≥ 2025 && finalSemestersSupervisedPractice

/-- The new regime (outside its immediate part) and the transitional supplement never overlap. -/
theorem regime_and_transition_disjoint (c y : Nat) (r : Bool) :
    !(amendedRegimeApplies c false && transitionalSupplement c y r) := by
  simp [amendedRegimeApplies, transitionalSupplement]
  omega

/-! ## Portaria 363/2010 art. 5 -/

/-- Source: Portaria 363/2010 [corpo] art. 5 n.ºs 1–2 (vigor 1900-01-01). AT issues the certificate within 30 days
of receiving the declaration; the period is suspended until conformity tests end. -/
def certificateDeadline (received testDays : Nat) : Nat := received + 30 + testDays

end Law.Acts.Varios.P1839
