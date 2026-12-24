import Law.Common
import Law.Prazos.Counting

/-!
# DL 226-A/2007 (regime da utilização dos recursos hídricos), articles 2, 5, 11, 14, 15, 17, 18, 20–25, 27, 29,
# 31–37, 41, 44

## Articles formalized
* 2 (utilização abusiva): intimation with a deadline, restoration by the authority once it expires, judicial
  collection (execução fiscal) of expenses unpaid 20 days after notification.
* 5 (autocontrolo): installation duty only when the title requires it; accident report within 24 hours.
* 11 (informação prévia): decision within 30 days of receipt; binding if the title is requested within one year of
  notification (exceptionally extendable).
* 14 (requerimentos): 10-day completeness check (one request only, or an instructory conference instead); 60 days
  to supply the elements (exceptionally extendable), otherwise liminary rejection.
* 15 (consultas): the n.º 1 favourable opinions as a function of the use, the 5-day period to promote them, the
  certificate remedy (n.ºs 3–4), and tacit favourable opinion after 10 days except in c) with safety at stake.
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
* Days are day numbers (`Date.toDays`) counted continuously: the decree does not say which counting regime applies.
  Periods in months/years use `Law.Prazos.addMonths` on `Date`. Durations of terms are in whole years or months.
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
Content of requests (14 n.ºs 1–3, 5), conferência de serviços (15 n.ºs 6–7), protocol content (20 n.º 2), the
reversion inventory (36 n.ºs 1–2, 4, 6), technical requirements of 41 n.º 2 a)–c), 44 n.ºs 2–3 (soft rules), 27
n.º 8 (future market), and the anexo I/II amounts.
-/

namespace Law.Acts.DL_226_A_2007.P013

open Law Law.Prazos

/-! ## Article 2 -/

/-- What follows an abusive occupation of the domínio público hídrico. -/
inductive AbuseStep | awaitingDeadline | authorityRestores | voluntaryPaymentWindow | execucaoFiscal | paid
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 2 n.ºs 1–3 (vigor 1900-01-01). Stage reached on day `today`: before the
deadline fixed by the authority the infractor may still vacate/demolish; afterwards the authority restores at the
infractor's cost; expenses not paid within 20 days of the notification to pay are collected in execução fiscal.
`expenseNotice` is the day of that notification (if any). -/
def abuseStep (deadline today : Nat) (expenseNotice : Option Nat) (paid : Bool) : AbuseStep :=
  if today ≤ deadline then .awaitingDeadline
  else match expenseNotice with
    | none => .authorityRestores
    | some n => if paid then .paid else if today ≤ n + 20 then .voluntaryPaymentWindow else .execucaoFiscal

/-! ## Article 5 -/

/-- Source: DL 226-A/2007 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Self-monitoring must be installed only when
the title requires it. -/
def mustInstallSelfMonitoring (requiredByTitle : Bool) : Bool := requiredByTitle

/-- Source: DL 226-A/2007 [decreto] art. 5 n.º 6 (vigor 1900-01-01). A serious accident or anomaly must be reported
within 24 hours of its occurrence (times in hours). -/
def accidentReportTimely (occurredHour reportedHour : Nat) : Bool := reportedHour ≤ occurredHour + 24

/-! ## Article 11 -/

/-- Source: DL 226-A/2007 [decreto] art. 11 n.º 3 (vigor 2023-02-11). Last day to decide a request for prior
information: 30 days from receipt. -/
def priorInfoDecisionDeadline (received : Nat) : Nat := received + 30

/-- Source: DL 226-A/2007 [decreto] art. 11 n.º 4 (vigor 2023-02-11). The prior information binds the authority if
the title is requested within one year of its notification, or within an exceptional extension decided with
reasons (`extendedUntil`); subject to concurso rules and later binding opinions (`laterBindingObstacle`). -/
def priorInfoBinding (notified request : Date) (extendedUntil : Option Date) (laterBindingObstacle : Bool) : Bool :=
  let lim := match extendedUntil with
    | none => addMonths notified 12
    | some e => e
  decide (request.toDays ≤ lim.toDays) && !laterBindingObstacle

/-! ## Article 14 -/

/-- Source: DL 226-A/2007 [decreto] art. 14 n.ºs 4, 6 (vigor 1900-01-01). Last day for the completeness check (or
convening an instructory conference instead): 10 days from the initial request. Only one request for elements. -/
def completenessCheckDeadline (submitted : Nat) : Nat := submitted + 10

/-- Source: DL 226-A/2007 [decreto] art. 14 n.ºs 7–8 (vigor 1900-01-01). The request is liminarily rejected if the
requested elements are not supplied within 60 days of the notification (plus any exceptional reasoned extension
`extraDays`), or are supplied deficiently. `supplied` is the day of delivery, if any. -/
def liminaryRejection (notified : Nat) (extraDays : Nat) (supplied : Option Nat) (deficient : Bool) : Bool :=
  match supplied with
  | none => true
  | some d => decide (notified + 60 + extraDays < d) || deficient

/-- Without an extension, supplying on day 60 is in time, day 61 is not. -/
theorem day60_in_time (n : Nat) :
    liminaryRejection n 0 (some (n + 60)) false = false ∧ liminaryRejection n 0 (some (n + 61)) false = true := by
  simp [liminaryRejection]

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
  powerMW : Nat                            -- i)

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
  (if 100 < u.powerMW then [.dgeg] else [])

/-- Source: DL 226-A/2007 [decreto] art. 15 n.ºs 2–4 (vigor 2023-02-11). Consultations must be promoted within 5
days of receipt of the request or of the additional elements; after that day the applicant may ask for a certificate,
and if it is negative or not issued may promote the consultations directly or go to court. -/
def consultationsDeadline (receivedOrSupplemented : Nat) : Nat := receivedOrSupplemented + 5
def applicantMayActDirectly (receivedOrSupplemented today : Nat) (certificatePositive : Bool) : Bool :=
  decide (consultationsDeadline receivedOrSupplemented < today) && !certificatePositive

/-- Source: DL 226-A/2007 [decreto] art. 15 n.º 5 (vigor 2023-02-11). Silence for 10 days after the consultation was
promoted counts as a favourable opinion, except for opinions under n.º 1 c) where the safety of persons and goods is
at stake. -/
def tacitFavourable (promoted today : Nat) (opinionIssued : Bool) (isAlineaC safetyAtStake : Bool) : Bool :=
  !opinionIssued && decide (promoted + 10 < today) && !(isAlineaC && safetyAtStake)

/-- No silence, however long, yields a favourable dam-safety opinion when safety is at stake. -/
theorem no_tacit_dam_safety (p t : Nat) : tacitFavourable p t false true true = false := by
  simp [tacitFavourable]

/-- DGEG is consulted at 101 MW but not at exactly 100 MW (all else absent). -/
theorem dgeg_threshold :
    let base : UseFeatures := ⟨false, false, false, false, false, false, false, false, false, false, 100⟩
    requiredConsultations base = [] ∧ requiredConsultations { base with powerMW := 101 } = [.dgeg] := by
  decide

/-! ## Articles 17, 18 -/

/-- Source: DL 226-A/2007 [decreto] art. 17 (vigor 2023-02-11). An authorization request is tacitly granted with no
express decision notified within 45 days of submission, except captação for human consumption or captação in an
area in severe or extreme drought at the time of the request. -/
def authorizationTacitlyGranted (submitted today : Nat) (decisionNotified humanConsumption severeDrought : Bool) :
    Bool :=
  !decisionNotified && decide (submitted + 45 < today) && !humanConsumption && !severeDrought

theorem no_tacit_for_human_consumption (s t : Nat) (d : Bool) :
    authorizationTacitlyGranted s t false true d = false := by
  simp [authorizationTacitlyGranted]

/-- Source: DL 226-A/2007 [decreto] art. 18 (vigor 1900-01-01). The authorization title is sent within 15 days of
the final decision. -/
def authorizationTitleDeadline (decision : Nat) : Nat := decision + 15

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

/-- Source: DL 226-A/2007 [decreto] art. 20 n.º 4 (vigor 2023-02-11). A licence request is decided within 45 days. -/
def licenceDecisionDeadline (submitted : Nat) : Nat := submitted + 45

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

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 4 a), c) (vigor 2023-10-11). Public-initiative tender: proposals
within 30 days of the announcement; jury report within 30 days of the end of that period. -/
def proposalsDeadline (announced : Nat) : Nat := announced + 30
def juryReportDeadline (announced : Nat) : Nat := proposalsDeadline announced + 30

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 4 b) (vigor 2023-10-11). A proposal is admitted only if received in
time and complete. -/
def proposalAdmitted (announced received : Nat) (complete : Bool) : Bool :=
  decide (received ≤ proposalsDeadline announced) && complete

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 4 d)–e), n.º 5 d) (vigor 2023-10-11). The selected candidate must
start licensing within one year of being ranked, extendable once by an equal period. If not, or if refused, the
next candidate is called (while the tender is valid). -/
def startLimit (ranked : Date) (extended : Bool) : Date := addMonths ranked (if extended then 24 else 12)
def passToNext (ranked started : Date) (extended refused : Bool) : Bool :=
  decide ((startLimit ranked extended).toDays < started.toDays) || refused

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 5 c)–e) (vigor 2023-10-11), to the letter (not
claimed as the law, see Findings). A 30-day publicity period (c); with no competing request,
licensing starts (d). e): «durante o prazo referido na alínea b)», which has none, so `bWindow` is
empty. Results: `some true` = start licensing (d), `some false` = tender (e), `none` = no rule. -/
def privateRequestOutcomeLiteral (published : Nat) (competing : Option Nat) : Option Bool :=
  let cWindow := fun d => published ≤ d ∧ d ≤ published + 30
  let bWindow := fun (_ : Nat) => False
  match competing with
  | none => some true
  | some d => if cWindow d then (if bWindow d then some false else none) else some true

/-- Same, with e) read as referring to the alínea c) period. -/
def privateRequestOutcomeIntended (published : Nat) (competing : Option Nat) : Option Bool :=
  match competing with
  | none => some true
  | some d => if published ≤ d ∧ d ≤ published + 30 then some false else some true

/-- Finding (wrong reference only): with the reference to alínea b) to the letter, a competing
request in the 30 days of 21 n.º 5 c) would fall under neither d) nor e). That it has no rule is not
claimed: c) has the only period for such requests. -/
theorem privateRequestOutcomeLiteral_eq_none_in_30_days (p d : Nat) (h1 : p ≤ d) (h2 : d ≤ p + 30) :
    privateRequestOutcomeLiteral p (some d) = none := by
  simp [privateRequestOutcomeLiteral, h1, h2]

/-- With the reference to alínea c), every case falls under d) or e). -/
theorem intended_reading_exhaustive (p : Nat) (c : Option Nat) :
    (privateRequestOutcomeIntended p c).isSome := by
  unfold privateRequestOutcomeIntended; split
  · rfl
  · split <;> rfl

/-- Source: DL 226-A/2007 [decreto] art. 21 n.º 6 (vigor 2023-10-11). The first applicant keeps a preference right if
it communicates, within 10 days of notification of the selected proposal, that it accepts its conditions. -/
def firstApplicantPreference (notified communicated : Nat) : Bool := decide (communicated ≤ notified + 10)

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

/-- Source: DL 226-A/2007 [decreto] art. 22 n.ºs 3–6 (vigor 2012-09-03); art. 25 n.ºs 5–8 (vigor 2010-07-03). The
environmental-recovery caução may be dispensed when the use is not likely to cause significant impact on water
resources (`lowImpact`, with the authority's discretion `authorityAgrees`), or when a financial guarantee under the
environmental-liability regime covers the use with an amount ≥ the anexo I point A) amount; in either case only
after the ARH verifies anexo I is complied with. Amounts in cents. -/
def recoveryCaucaoDispensed (lowImpact authorityAgrees : Bool) (guarantee annexA : Cents)
    (guaranteeCovers arhVerified : Bool) : Bool :=
  arhVerified && ((lowImpact && authorityAgrees) || (guaranteeCovers && decide (annexA ≤ guarantee)))

/-- Source: DL 226-A/2007 [decreto] art. 22 n.ºs 2, 9 (vigor 2012-09-03). A licence requires the caução, except for
association-protocol licences (art. 20 n.º 1 b)), which are fully dispensed. -/
def licenceCaucaoRequired (associationProtocol : Bool) : Bool := !associationProtocol

/-- Source: DL 226-A/2007 [decreto] art. 22 n.ºs 7–8 (vigor 2012-09-03). The groundwater captação title is issued
within 15 days of approval of the art. 41 n.º 3 report (the hydraulic-infrastructure title together with the
captação title). -/
def groundwaterTitleDeadline (reportApproved : Nat) : Nat := reportApproved + 15

/-! ## Article 23 -/

/-- Uses listed in art. 23 n.º 1 a)–e). -/
inductive ConcessionCandidate
  | navigationSupport (heavyInvestment withServices : Bool)          -- a), b)
  | industrialInfra (heavyInvestment : Bool) (amortizationYears : Nat) -- c)
  | waveEnergy (installedMW : Nat)                                   -- d)
  | beachEquipmentAndSupports                                        -- e)
  | lei58Use                                                         -- uses of Lei 58/2005
  | other
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Whether a prior concession is required. -/
def requiresConcession : ConcessionCandidate → Bool
  | .navigationSupport h s => h && s
  | .industrialInfra h y => h && decide (10 < y)
  | .waveEnergy mw => decide (25 < mw)
  | .beachEquipmentAndSupports => true
  | .lei58Use => true
  | .other => false

theorem wave_25MW_cliff : requiresConcession (.waveEnergy 25) = false ∧
    requiresConcession (.waveEnergy 26) = true := by decide

/-! ## Article 24 -/

/-- Allocation route of a concession. -/
inductive ConcessionRoute | decreeLaw | publicTender | councilResolutionTender | art21PrivateProcedure | none
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 24 n.ºs 1–7 (vigor 2023-10-11). Association protocols are excluded (n.º 3);
public companies running multi-purpose schemes may get it by decree-law (n.º 1); public hydro infrastructure above
100 MW promoted by the Government goes to a tender set by Council resolution (n.º 4); other public initiatives go to
public tender (n.º 2); private requests follow art. 21 n.ºs 5–7 unless the authority opts for a public tender
because of the number of claims (n.ºs 6–7). -/
def concessionRoute (associationProtocol publicCompanyMultiPurpose byDecreeLaw governmentHydro : Bool)
    (hydroMW : Nat) (publicInitiative manyClaims : Bool) : ConcessionRoute :=
  if associationProtocol then .none
  else if publicCompanyMultiPurpose && byDecreeLaw then .decreeLaw
  else if governmentHydro && decide (100 < hydroMW) then .councilResolutionTender
  else if publicInitiative || manyClaims then .publicTender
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

/-- Source: DL 226-A/2007 [decreto] art. 27 n.ºs 3–4 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The transferor notifies at least one month before the
effective date; the authority may exercise preference or object up to 15 days before that date. -/
def transferNoticeInTime (notified effective : Date) : Bool :=
  decide (notified.toDays ≤ (mesesAntes effective 1).toDays)

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : transferNoticeInTime ⟨2027, 1, 31⟩ ⟨2027, 2, 28⟩ = false := by decide

def authorityReactionInTime (reaction effective : Nat) : Bool := decide (reaction + 15 ≤ effective)

/-! ## Article 29 -/

/-- Source: DL 226-A/2007 [decreto] art. 29 n.º 5 (vigor 1900-01-01). Revision decision within 30 days of the
latest of: the request, the consultations, and (if held) the vistoria. -/
def revisionDecisionDeadline (request consultations : Nat) (vistoria : Option Nat) : Nat :=
  max (max request consultations) (vistoria.getD 0) + 30

/-! ## Article 31 -/

/-- Source: DL 226-A/2007 [decreto] art. 31 n.ºs 3–4 (vigor 1900-01-01). Renunciation decided within 45 days of the
request; one information request made within the first 15 days suspends the period until the answer. -/
def renunciationDecisionDeadline (request : Nat) (infoRequest : Option (Nat × Nat)) : Nat :=
  match infoRequest with
  | some (asked, answered) =>
      if asked ≤ request + 15 ∧ asked ≤ answered then request + 45 + (answered - asked) else request + 45
  | none => request + 45

theorem renunciation_deadline_ge (r : Nat) (i : Option (Nat × Nat)) : r + 45 ≤ renunciationDecisionDeadline r i := by
  unfold renunciationDecisionDeadline; split
  · split <;> omega
  · omega

/-! ## Article 32 -/

/-- Grounds of revocation of art. 32 n.º 1 (plus those of Lei 58/2005 art. 69 n.ºs 4 and 6, as one input). -/
structure RevocationFacts where
  lei58Ground : Bool
  revisionUnfeasible : Bool      -- a)
  noCaucao : Bool                -- b)
  noSelfMonitoring : Bool        -- c)
  selfMonitoringNotSent : Bool   -- d)
  feeArrearsMonths : Nat         -- e)
  art21BreachYears : Nat         -- f): consecutive years, found in audit

/-- Source: DL 226-A/2007 [decreto] art. 32 n.ºs 1–2 (vigor 2012-09-03). Revocation is ordered if some ground holds
(fee arrears for more than a semester; breach of the art. 21 conditions for two consecutive years) and the holder,
warned, did not cure within the period set. -/
def revocationGround (f : RevocationFacts) : Bool :=
  f.lei58Ground || f.revisionUnfeasible || f.noCaucao || f.noSelfMonitoring || f.selfMonitoringNotSent ||
  decide (6 < f.feeArrearsMonths) || decide (2 ≤ f.art21BreachYears)
def revoked (f : RevocationFacts) (warned curedInTime : Bool) : Bool :=
  revocationGround f && warned && !curedInTime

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

/-- Source: DL 226-A/2007 [decreto] art. 32 n.ºs 4–5 (vigor 2012-09-03). The title is returned within 10 days of the
communication of revocation; any use after the communication is unlawful. -/
def revokedTitleReturnDeadline (communicated : Nat) : Nat := communicated + 10
def useAfterRevocationUnlawful (communicated useDay : Nat) : Bool := decide (communicated ≤ useDay)

/-! ## Article 33 -/

/-- Source: DL 226-A/2007 [decreto] art. 33 (vigor 2012-09-03). Lapse of a title: term expired; holder legal person
extinct; death of a natural-person holder when transmission conditions are not met; insolvency; extinction of a
non-profit association or its inactivity for a year without justified reason. -/
def titleLapses (termExpired entityExtinct holderDied transmissible insolvent associationExtinct : Bool)
    (inactiveMonths : Nat) (justified : Bool) : Bool :=
  termExpired || entityExtinct || (holderDied && !transmissible) || insolvent || associationExtinct ||
  (decide (12 ≤ inactiveMonths) && !justified)

/-! ## Article 34 -/

/-- Source: DL 226-A/2007 [decreto] art. 34 n.ºs 1, 3 (vigor 2023-02-11). At the end of the licence the title is
returned within 15 days; the authority may impose corrective measures within 30 days of the return. -/
def endOfLicenceReturnDeadline (termEnd : Nat) : Nat := termEnd + 15
def correctiveMeasuresDeadline (returned : Nat) : Nat := returned + 30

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

/-- Source: DL 226-A/2007 [decreto] art. 36 n.ºs 3, 5 (vigor 1900-01-01). The third technician of the reversion
vistoria (besides the authority's and INAG's) by kind of installation; measures may be imposed within 30 days of the
vistoria. -/
def thirdTechnician (electricity publicSupply hydroAgri portParticipated : Bool) : ThirdTechnician :=
  if electricity then .dgeg else if publicSupply then .ersar else if hydroAgri then .dgadr
  else if portParticipated then .portAuthority else .none
def reversionMeasuresDeadline (vistoria : Nat) : Nat := vistoria + 30

/-! ## Article 37 -/

/-- Source: DL 226-A/2007 [decreto] art. 37 n.º 1 (vigor 1900-01-01). For a use subject to AIA, the title procedure
may start only after a favourable or conditionally favourable DIA, or a dispensation decision. Not for tenders. -/
inductive DIA | favourable | conditional | unfavourable | dispensed | pending
  deriving DecidableEq, Repr
def titleProcedureMayStart (subjectToAIA byTender : Bool) (d : DIA) : Bool :=
  !subjectToAIA || byTender || d == .favourable || d == .conditional || d == .dispensed

/-- Source: DL 226-A/2007 [decreto] art. 37 n.º 2 a)–b) (vigor 1900-01-01). In tenders the first-ranked candidate
must start the AIA within one year (extendable once by an equal period); the next candidate is called if it does
not, or if the AIA is suspended for more than six months for a reason attributable to it. -/
def aiaPassToNext (ranked started : Date) (extended : Bool) (suspendedMonths : Nat) (attributable : Bool) : Bool :=
  decide ((addMonths ranked (if extended then 24 else 12)).toDays < started.toDays) ||
  (decide (6 < suspendedMonths) && attributable)

/-! ## Article 41 -/

/-- Source: DL 226-A/2007 [decreto] art. 41 n.º 2 d) (vigor 1900-01-01). Minimum distance (metres) between captações
of different users of the same groundwater body: 100 m, unless the ARH sets another limit on technical grounds. -/
def minWellSpacing (arhLimit : Option Nat) : Nat := arhLimit.getD 100
def wellSpacingOk (sameUser : Bool) (distance : Nat) (arhLimit : Option Nat) : Bool :=
  sameUser || decide (minWellSpacing arhLimit ≤ distance)

/-- Source: DL 226-A/2007 [decreto] art. 41 n.º 3 (vigor 1900-01-01). Report on the works within 60 days of their
completion. -/
def wellReportDeadline (worksCompleted : Nat) : Nat := worksCompleted + 60

/-- Chain from completion of the well to the latest issue of the title (41 n.º 3 + 22 n.º 8), given the approval
delay. -/
theorem groundwater_chain (done approvalDelay : Nat) :
    groundwaterTitleDeadline (wellReportDeadline done + approvalDelay) = done + 75 + approvalDelay := by
  simp [groundwaterTitleDeadline, wellReportDeadline]; omega

/-! ## Article 44 -/

/-- Source: DL 226-A/2007 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Captação of public water for irrigation of more
than 50 ha must meet the efficiency rates of the Programa Nacional para o Uso Eficiente da Água. Area in hectares. -/
def irrigationEfficiencyRequired (publicWater : Bool) (hectares : Nat) : Bool := publicWater && decide (50 < hectares)

end Law.Acts.DL_226_A_2007.P013
