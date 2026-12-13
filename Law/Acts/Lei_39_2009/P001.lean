import Law.Common
import Law.Prazos.Counting

/-!
# Lei 39/2009 (violência no desporto), batch 001: arts. 5, 7, 7-A, 8, 9, 10-A, 12, 14, 15, 16-A

## Articles formalized
5 (validity of the prevention regulation, admissible sanctions, 15-day report), 7 (who must approve a security
regulation, binding opinions, prohibition of events), 7-A (functioning regulation, one-year opinion), 8 (promoter duties
that carry a decidable condition), 9 n.º 2 (season report), 10-A (security manager: training, link, report, requirements),
12 (risk classification), 14 (support to organised supporters' groups), 15 (internal register), 16-A (special zones).

## Modelling choices and readings
* Periods in days are nominal (last day = trigger + n, `Date.addDays`); periods in months/years end on the corresponding
  day (`Law.Prazos.addMonths`); the "cinco dias úteis" of art. 14 n.º 5 are counted with `Law.Prazos.addC` over a
  business-day predicate that the caller supplies, the start day excluded. Hours are plain `Nat`.
* Facts left to judgment or to other acts are `Bool` inputs (e.g. "alterações … que possam ter impacto", "indícios",
  whether a banner is "destinado a ser conjugado"). The age of majority and of "adulto" are not in these articles, so
  the majority age is a parameter.
* Art. 7 n.º 1: "no qual decorram" is read as: the venue hosts at least one event of the listed kinds. "Período não
  inferior a dois anos" is 24 months. The capacity thresholds (15 000 open air, 5000 enclosed) are shared with art. 12
  n.º 1 a) and art. 10-A n.º 2 a) through `largeCapacity`.
* Art. 7 n.º 5 / n.º 4: the prohibition follows non-approval, non-adoption or refused registration. A regulation approved
  and adopted whose registration is still pending is not prohibited by n.º 5 although n.º 4 makes registration a
  condition of validity (`pendente_registo_sem_proibicao`). n.º 6 (the prohibition is decreed by the APCVD) is not
  modelled as a separate step.
* Art. 8 n.º 1 s) and art. 16-A n.º 8: "dimensão superior a 1 m por 1 m" is read as: either side over 1 m. Reading it as
  area over 1 m² gives a subset (`area_implica_lados`, `leituras_dimensao_diferem`).
* Art. 8 n.º 1 s): the words "que não sejam da responsabilidade dos clubes e sociedades" are read as qualifying every
  item, so material of the clubs themselves is outside the duty.
* Art. 10-A n.º 12 c): "até cinco anos após o cumprimento da respetiva pena" is read as: disqualified up to and including
  the day five years after the sentence was served, unless judicially rehabilitated. The listed crimes are disqualifying
  only if intentional, except crimes under this law; any other intentional crime counts if its penalty exceeds 3 years
  of prison (read as the maximum of the abstract penalty).
* Art. 12: the despacho of n.º 1 is what makes an event "de risco elevado"; the alíneas a) and b) only choose the level.
  n.º 2 (declared by APCVD or international bodies) forces level 1; n.º 3 and 4 are the residual cases.
* Art. 16-A n.ºs 15-16: the age is tested on the day of purchase for acquisition and on the day of entry for use;
  `idade_aquisicao_vs_ingresso` shows a child can be barred at purchase yet admitted at entry. A minor who cannot show a
  document at entry is not treated as having proved being 16 or over.
* Art. 14 n.º 5: the same deadline runs from the start of the protocol, from each alteration and from its denunciation.

## Findings
None. The DB text omits alínea a) of art. 5 n.º 2 (it goes "2 … conforme com: b)"), so only b) is visible; the
conformity duty is not encoded as a validity condition (the statute makes only approval and registration the condition).

## Left out
Art. 3 (definitions, triaged), 5 n.º 1, 3, 7, 9 (duties to draw up, content lists, publication), 7 n.º 2 a)-o) (content list),
n.º 3, 7, 8, 8 n.º 1 a)-d), g), i)-r), t)-w) (general duties without decidable condition), 9 n.º 1, 10-A n.ºs 1, 4, 8, 11,
12 n.ºs 5-7, 14 n.ºs 7, 12-14, 15 n.º 2-3, 6-7, 16-A n.ºs 4, 14 (references or organisational).
-/

namespace Law.Acts.Lei_39_2009.P001
open Law Law.Prazos

/-! ## Shared helpers -/

/-- Source: Lei 39/2009 [corpo] art. 7 n.º 1 (vigor 2023-09-09). Capacity at or above 15 000 (open air) or 5000 (enclosed). -/
def largeCapacity (openAir : Bool) (capacity : Nat) : Bool :=
  if openAir then decide (15000 ≤ capacity) else decide (5000 ≤ capacity)

theorem largeCapacity_limites :
    largeCapacity true 14999 = false ∧ largeCapacity true 15000 = true ∧
    largeCapacity false 4999 = false ∧ largeCapacity false 5000 = true := by decide

/-- Whole years completed on `today` by someone born on `birth`. -/
def ageOn (birth today : Date) : Nat :=
  today.y - birth.y - (if today.m < birth.m || (today.m == birth.m && today.d < birth.d) then 1 else 0)

/-! ## Art. 5 -/

/-- Source: Lei 39/2009 [corpo] art. 5 n.º 2 (vigor 2023-09-09). The prevention regulation is valid only if approved and registered by the APCVD. -/
def preventionRegulationValid (approvedByApcvd registeredByApcvd : Bool) : Bool :=
  approvedByApcvd && registeredByApcvd

inductive SanctionKind | disciplinary | sporting | venueInterdiction | closedDoors
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 5 n.º 4 (vigor 2023-09-09). Disciplinary and sporting sanctions for any agent; interdiction and closed doors only for promoters. -/
def sanctionAllowed (targetIsPromoter : Bool) : SanctionKind → Bool
  | .disciplinary => true
  | .sporting => true
  | .venueInterdiction => targetIsPromoter
  | .closedDoors => targetIsPromoter

/-- Source: Lei 39/2009 [corpo] art. 5 n.º 8 (vigor 2023-09-09). Report of a concluded procedure to the APCVD within 15 days of the conclusion. -/
def conclusionReportedInTime (conclusion communication : Date) : Bool :=
  decide (conclusion ≤ communication) && decide (communication ≤ conclusion.addDays 15)

theorem report15_exemplo :
    conclusionReportedInTime ⟨2024, 3, 1⟩ ⟨2024, 3, 16⟩ = true ∧
    conclusionReportedInTime ⟨2024, 3, 1⟩ ⟨2024, 3, 17⟩ = false := by decide

/-! ## Art. 7 -/

/-- Who holds the venue: the owner, or a promoter with exclusive right of use for `months` months. -/
inductive Holder | owner | exclusivePromoter (months : Nat)

def holderQualifies : Holder → Bool
  | .owner => true
  | .exclusivePromoter m => decide (24 ≤ m)

/-- Source: Lei 39/2009 [corpo] art. 7 n.º 1 (vigor 2023-09-09). Owner, or promoter with exclusive use of at least 2 years, must approve a security regulation if the venue hosts level-1 high-risk events, professional competitions, or any event with large capacity. -/
def mustApproveSecurityRegulation (h : Holder) (hostsRisk1 hostsProfessional openAir : Bool) (capacity : Nat) : Bool :=
  holderQualifies h && (hostsRisk1 || hostsProfessional || largeCapacity openAir capacity)

inductive Opinion | securityForce | civilProtection | inem | owner | organizer
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 7 n.º 2 (vigor 2023-09-09). Binding opinions required; the owner's only when the owner is not the approver. -/
def requiredOpinions (approverIsOwner : Bool) : List Opinion :=
  [.securityForce, .civilProtection, .inem] ++ (if approverIsOwner then [] else [.owner]) ++ [.organizer]

theorem requiredOpinions_tamanho :
    (requiredOpinions true).length = 4 ∧ (requiredOpinions false).length = 5 := by decide

/-- State of the regulation of art. 7 n.º 1 before the APCVD. -/
structure RegState where
  adopted : Bool
  approved : Bool
  registered : Bool
  registrationRefused : Bool

/-- Source: Lei 39/2009 [corpo] art. 7 n.º 4 (vigor 2023-09-09). Approval and registration by the APCVD are the condition of validity. -/
def securityRegulationValid (s : RegState) : Bool := s.approved && s.registered

/-- Source: Lei 39/2009 [corpo] art. 7 n.º 5 (vigor 2023-09-09). While the regulation is required, events are prohibited if not approved, not adopted or registration refused. -/
def eventsProhibited (required : Bool) (s : RegState) : Bool :=
  required && (!s.adopted || !s.approved || s.registrationRefused)

theorem pendente_registo_sem_proibicao :
    ∃ s : RegState, securityRegulationValid s = false ∧ eventsProhibited true s = false :=
  ⟨⟨true, true, false, false⟩, by decide⟩

theorem valido_nao_proibido (s : RegState) (h : securityRegulationValid s = true) (h2 : s.adopted = true)
    (h3 : s.registrationRefused = false) : eventsProhibited true s = false := by
  simp [securityRegulationValid] at h
  simp [eventsProhibited, h, h2, h3]

/-! ## Art. 7-A -/

/-- Source: Lei 39/2009 [corpo] art. 7-A n.º 1 (vigor 2023-09-09). Venues not covered by art. 7 n.º 1 must have a functioning regulation. -/
def needsFunctioningRegulation (coveredByArt7 : Bool) : Bool := !coveredByArt7

/-- Source: Lei 39/2009 [corpo] art. 7-A n.º 2 (vigor 2023-09-09). Binding opinions are required when level-2 high-risk events in non-professional competitions are determined. -/
def art7AOpinionsRequired (needsReg level2Determined nonProfessional : Bool) : Bool :=
  needsReg && level2Determined && nonProfessional

/-- Source: Lei 39/2009 [corpo] art. 7-A n.º 3 (vigor 2023-09-09). The opinion is valid for a year from issue, unless the installation changed in a way that matters. -/
def art7AOpinionValid (issued today : Date) (changeDate : Option Date) : Bool :=
  decide (issued ≤ today) && decide (today ≤ addMonths issued 12) &&
    (match changeDate with | none => true | some c => decide (today < c))

theorem parecer_ano_exemplo :
    art7AOpinionValid ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ none = true ∧
    art7AOpinionValid ⟨2024, 2, 29⟩ ⟨2025, 3, 1⟩ none = false ∧
    art7AOpinionValid ⟨2024, 5, 1⟩ ⟨2024, 9, 1⟩ (some ⟨2024, 8, 1⟩) = false := by decide

/-! ## Art. 8 -/

inductive Substance | alcohol | narcotic | psychotropic
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 1 x) (vigor 2023-09-09). An alcohol area exists only if defined by the promoter with the binding opinion of the territorial security force. -/
def alcoholAreaValid (definedByPromoter bindingOpinion : Bool) : Bool := definedByPromoter && bindingOpinion

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 4 (vigor 2023-09-09). Inside the security perimeter and the venue, sale, consumption and distribution are prohibited; alcohol is excepted in an x) area. -/
def prohibitedByArt8n4 (s : Substance) (insidePerimeterOrVenue inAlcoholArea : Bool) : Bool :=
  insidePerimeterOrVenue && (match s with | .alcohol => !inAlcoholArea | _ => true)

theorem estupefacientes_sempre_proibidos (s : Substance) (a : Bool) (h : s ≠ .alcohol) :
    prohibitedByArt8n4 s true a = true := by
  cases s <;> simp_all [prohibitedByArt8n4]

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 1 f) (vigor 2023-09-09). Promoter must ensure presence of the security manager and OLA in professional, high-risk or organizer-designated events. -/
def mustEnsureManagerAndOlaPresent (professional highRisk organizerRequires : Bool) : Bool :=
  professional || highRisk || organizerRequires

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 1 h) (vigor 2023-09-09). Access and club benefits must be denied to anyone under a criminal bar or an administrative or sporting bar on access. -/
def mustDenyAccess (criminalBar administrativeBar : Bool) : Bool := criminalBar || administrativeBar

/-- A banner or similar accessory; dimensions in centimetres. -/
structure Banner where
  w : Nat
  h : Nat

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 1 s) (vigor 2023-09-09). "Superior a 1 m por 1 m": either side over 100 cm. -/
def exceedsOneByOne (b : Banner) : Bool := decide (100 < b.w) || decide (100 < b.h)

/-- Alternative reading of "1 m por 1 m": area over 1 m². -/
def exceedsOneSquareMetre (b : Banner) : Bool := decide (10000 < b.w * b.h)

theorem area_implica_lados (b : Banner) (h : exceedsOneSquareMetre b = true) : exceedsOneByOne b = true := by
  simp only [exceedsOneSquareMetre, exceedsOneByOne, decide_eq_true_eq, Bool.or_eq_true] at *
  by_cases hw : 100 < b.w
  · exact Or.inl hw
  · by_cases hh : 100 < b.h
    · exact Or.inr hh
    · exfalso
      have : b.w * b.h ≤ 100 * 100 := Nat.mul_le_mul (by omega) (by omega)
      omega

theorem leituras_dimensao_diferem :
    exceedsOneByOne ⟨50, 150⟩ = true ∧ exceedsOneSquareMetre ⟨50, 150⟩ = false := by decide

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 1 s) (vigor 2023-09-09). Duty to prevent noise instruments and oversized (or combinable into oversized) banners outside the special zones in professional competitions, unless the clubs are responsible for them. -/
def mustPreventItem (professionalCompetition insideSpecialZone clubResponsible : Bool)
    (noiseInstrument : Bool) (banner : Option Banner) (combinesToOversized : Bool) : Bool :=
  professionalCompetition && !insideSpecialZone && !clubResponsible &&
    (noiseInstrument || (match banner with | some b => exceedsOneByOne b | none => false) || combinesToOversized)

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 2 (vigor 2023-09-09). The duties of alíneas b), c), i), j) and k) apply to competition organizers. -/
def dutyAppliesToOrganizer (letter : Char) : Bool := ['b', 'c', 'i', 'j', 'k'].contains letter

/-- Source: Lei 39/2009 [corpo] art. 8 n.º 3 (vigor 2023-09-09). The duties of alíneas e) and x) apply to the venue owner. -/
def dutyAppliesToOwner (letter : Char) : Bool := ['e', 'x'].contains letter

theorem deveres_organizador_proprietario_disjuntos :
    ∀ c ∈ ['a','b','c','e','i','j','k','x'], ¬ (dutyAppliesToOrganizer c = true ∧ dutyAppliesToOwner c = true) := by
  decide

/-! ## Art. 9 -/

/-- Source: Lei 39/2009 [corpo] art. 9 n.º 2 (vigor 2023-09-09). Organizers of professional or national competitions report to the APCVD within 30 days after the end of the season. -/
def seasonReportInTime (professionalOrNational : Bool) (seasonEnd submitted : Date) : Bool :=
  !professionalOrNational || decide (submitted ≤ seasonEnd.addDays 30)

theorem relatorio_epoca_exemplo :
    seasonReportInTime true ⟨2024, 6, 30⟩ ⟨2024, 7, 30⟩ = true ∧
    seasonReportInTime true ⟨2024, 6, 30⟩ ⟨2024, 7, 31⟩ = false := by decide

/-! ## Art. 10-A -/

inductive Formation | securityDirector | apcvdCourse
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 2 a) (vigor 2023-09-09). Security-director training for large venues or professional competitions. -/
def formationA (openAir : Bool) (capacity : Nat) (professional : Bool) : Bool :=
  largeCapacity openAir capacity || professional

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 2 b) (vigor 2023-09-09). APCVD course for venues under the capacity thresholds with no professional competitions. -/
def formationB (openAir : Bool) (capacity : Nat) (professional : Bool) : Bool :=
  (if openAir then decide (capacity < 15000) else decide (capacity < 5000)) && !professional

theorem formacao_a_b_complementares (openAir : Bool) (capacity : Nat) (professional : Bool) :
    formationA openAir capacity professional = !formationB openAir capacity professional := by
  cases openAir <;> cases professional <;> simp [formationA, formationB, largeCapacity] <;> first
    | (by_cases h : capacity < 15000 <;> simp [h] <;> omega)
    | (by_cases h : capacity < 5000 <;> simp [h] <;> omega)

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 2 (vigor 2023-09-09). The training required. -/
def requiredFormation (openAir : Bool) (capacity : Nat) (professional : Bool) : Formation :=
  if formationA openAir capacity professional then .securityDirector else .apcvdCourse

inductive Link | corporateBody | employment | serviceContract | otherLegalLink
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 3 (vigor 2023-09-09). Professional entities: corporate body or employment; others: also service contract or any other lawful link, paid or not. -/
def linkAllowed (professional : Bool) : Link → Bool
  | .corporateBody => true
  | .employment => true
  | .serviceContract => !professional
  | .otherLegalLink => !professional

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 5 (vigor 2023-09-09). The manager meets the security force, civil protection, health, private security and fire brigade in professional or high-risk events. -/
def preEventMeetingRequired (professional highRisk : Bool) : Bool := professional || highRisk

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 6 (vigor 2023-09-09). The event report is mandatory in professional competitions and, otherwise, when incidents were recorded. -/
def reportMandatory (professional incidentsRecorded : Bool) : Bool := professional || incidentsRecorded

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 6 (vigor 2023-09-09). The manager writes the report; the promoter does where the sport or competition is not in the despacho of n.º 11. -/
def reportAuthorIsManager (inDespacho : Bool) : Bool := inDespacho

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 7 (vigor 2023-09-09). The report goes to APCVD, PNID, security force and organizer within 48 hours of the end. -/
def reportDelivered (toApcvd toPnid toForce toOrganizer : Bool) (hoursAfterEnd : Nat) : Bool :=
  toApcvd && toPnid && toForce && toOrganizer && decide (hoursAfterEnd ≤ 48)

/-- A conviction relevant to n.º 12 c). -/
structure Conviction where
  finalJudgment : Bool
  underThisLaw : Bool
  intentional : Bool
  listedCategory : Bool
  maxPrisonMonths : Nat
  servedOn : Option Date
  rehabilitated : Bool

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 12 c) (vigor 2023-09-09). Disqualifying crime: under this law, or intentional and either in a listed category or punishable by more than 3 years. -/
def disqualifyingCrime (c : Conviction) : Bool :=
  c.finalJudgment && (c.underThisLaw || (c.intentional && (c.listedCategory || decide (36 < c.maxPrisonMonths))))

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 12 c) (vigor 2023-09-09). The conviction bars the person until 5 years after serving the sentence, unless judicially rehabilitated. -/
def convictionBars (c : Conviction) (today : Date) : Bool :=
  disqualifyingCrime c && !c.rehabilitated &&
    (match c.servedOn with | none => true | some s => decide (today ≤ addMonths s 60))

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 12 (vigor 2023-09-09). Cumulative requirements: schooling, full legal capacity and no barring conviction. -/
def managerEligible (compulsorySchooling fullCapacity : Bool) (convictions : List Conviction) (today : Date) : Bool :=
  compulsorySchooling && fullCapacity && convictions.all (fun c => !convictionBars c today)

theorem reabilitacao_afasta (c : Conviction) (today : Date) (h : c.rehabilitated = true) :
    convictionBars c today = false := by
  simp [convictionBars, h]

theorem impedimento_so_diminui (c : Conviction) (a b : Date) (h : a ≤ b) (hb : convictionBars c b = true) :
    convictionBars c a = true := by
  unfold convictionBars at *
  cases hs : c.servedOn with
  | none => simpa [hs] using hb
  | some s =>
    simp only [hs, Bool.and_eq_true, decide_eq_true_eq] at hb ⊢
    exact ⟨hb.1, Nat.le_trans h hb.2⟩

theorem pena_cumprida_exemplo :
    let c : Conviction := ⟨true, true, false, false, 0, some ⟨2020, 2, 29⟩, false⟩
    convictionBars c ⟨2025, 2, 28⟩ = true ∧ convictionBars c ⟨2025, 3, 1⟩ = false := by decide

inductive Document | idCopy | criminalRecord | schoolingCertificate | honourDeclaration
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 10-A n.º 13 (vigor 2023-09-09). Documents accompanying the communication: certified copies and criminal record for large venues or professional competitions; honour declaration otherwise. -/
def requiredDocuments (largeOrProfessional : Bool) : List Document :=
  if largeOrProfessional then [.idCopy, .criminalRecord, .schoolingCertificate] else [.honourDeclaration]

/-! ## Art. 12 -/

structure RiskInput where
  declaredElevatedByDespacho : Bool
  declaredLevel1ByApcvdOrInternational : Bool
  professionalCompetition : Bool
  nonProfessionalWithProfessionalTeams : Bool
  openAir : Bool
  capacity : Nat
  proposedLevel1 : Bool
  youthCompetition : Bool

inductive Risk | elevado1 | elevado2 | reduzido | normal
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 12 n.º 1 a) (vigor 2023-09-09). Conditions for level 1. -/
def level1Criteria (i : RiskInput) : Bool :=
  i.professionalCompetition || i.nonProfessionalWithProfessionalTeams || largeCapacity i.openAir i.capacity || i.proposedLevel1

/-- Source: Lei 39/2009 [corpo] art. 12 n.º 1 a), b), n.º 2, 3 and 4 (vigor 2023-09-09). Level 1 if declared; level 1 or 2 if elevated by despacho; otherwise reduced for youth competitions, else normal. -/
def classify (i : RiskInput) : Risk :=
  if i.declaredLevel1ByApcvdOrInternational then .elevado1
  else if i.declaredElevatedByDespacho then (if level1Criteria i then .elevado1 else .elevado2)
  else if i.youthCompetition then .reduzido
  else .normal

theorem nivel2_nunca_profissional (i : RiskInput) (h : classify i = .elevado2) :
    i.professionalCompetition = false ∧ largeCapacity i.openAir i.capacity = false := by
  unfold classify level1Criteria at h
  split at h
  · cases h
  · split at h
    · split at h
      · cases h
      · simp_all
    · split at h <;> cases h

theorem declarado_e_nivel1 (i : RiskInput) (h : i.declaredLevel1ByApcvdOrInternational = true) :
    classify i = .elevado1 := by simp [classify, h]

theorem despacho_mais_lotacao_grande_nivel1 (i : RiskInput) (h : i.declaredElevatedByDespacho = true)
    (h2 : largeCapacity i.openAir i.capacity = true) : classify i = .elevado1 := by
  simp [classify, level1Criteria, h, h2]

/-! ## Art. 14 -/

/-- Status of a supporters' group. -/
structure Group where
  registered : Bool
  suspendedOrCancelled : Bool
  prohibitedSymbols : Bool

/-- Source: Lei 39/2009 [corpo] art. 14 n.º 1 (vigor 2023-09-09). Only groups previously constituted as associations can be registered. -/
def groupRegistrable (constitutedAsAssociation : Bool) : Bool := constitutedAsAssociation

/-- Source: Lei 39/2009 [corpo] art. 14 n.º 2 and n.º 6 (vigor 2023-09-09). Support is permitted only to registered, non-suspended groups that adopt no prohibited signs or political expressions. -/
def supportPermitted (g : Group) : Bool := g.registered && !g.suspendedOrCancelled && !g.prohibitedSymbols

/-- Source: Lei 39/2009 [corpo] art. 14 n.º 10 and n.º 11 (vigor 2023-09-09). Any entity must first confirm registration with the APCVD. -/
def mayGrantSupport (g : Group) (confirmedWithApcvd : Bool) : Bool := supportPermitted g && confirmedWithApcvd

inductive Support | facilities | tickets | travel | technical | financial | material
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 14 n.º 3 (vigor 2023-09-09). Technical, financial and material support requires a protocol. -/
def needsProtocol : Support → Bool
  | .technical | .financial | .material => true
  | _ => false

/-- Source: Lei 39/2009 [corpo] art. 14 n.º 4 (vigor 2023-09-09). The protocol states total membership and the members of the governing bodies. -/
def protocolContentComplete (statesTotalMembers statesGoverningBodies : Bool) : Bool :=
  statesTotalMembers && statesGoverningBodies

/-- Source: Lei 39/2009 [corpo] art. 14 n.º 5 (vigor 2023-09-09). Protocol, alterations and denunciation go to the APCVD and security force within 5 business days (day numbers; start excluded). -/
def protocolDeadline (isBusinessDay : Nat → Bool) (trigger : Nat) : Nat := addC isBusinessDay trigger 5

theorem protocolo_prazo_minimo (c : Nat → Bool) (t : Nat) : t + 5 ≤ protocolDeadline c t := addC_ge c t 5

theorem protocolo_prazo_todos_uteis (t : Nat) : protocolDeadline (fun _ => true) t = t + 5 := addC_all t 5

inductive Sanction14 | closedDoors | suspendRegistry | cancelRegistry
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 14 n.º 8 and n.º 9 (vigor 2023-09-09). On breach by the promoter the APCVD may impose closed doors, or suspension or cancellation of the group's registry. -/
def possibleSanctions14 (promoterBreach : Bool) : List Sanction14 :=
  if promoterBreach then [.closedDoors, .suspendRegistry, .cancelRegistry] else []

/-! ## Art. 15 -/

/-- Source: Lei 39/2009 [corpo] art. 15 n.º 1 (vigor 2023-09-09). Whether a member is a minor, with the age of majority as parameter. -/
def isMinor (majorityAge : Nat) (birth today : Date) : Bool := decide (ageOn birth today < majorityAge)

structure MemberRecord where
  name : Bool
  citizenCard : Bool
  birthDate : Bool
  photo : Bool
  parentage : Bool
  address : Bool
  phone : Bool
  email : Bool

/-- Source: Lei 39/2009 [corpo] art. 15 n.º 1 (vigor 2023-09-09). The internal record holds name, card number, birth date, photo, address, phone and email, plus parentage for minors. -/
def recordComplete (minor : Bool) (r : MemberRecord) : Bool :=
  r.name && r.citizenCard && r.birthDate && r.photo && r.address && r.phone && r.email && (!minor || r.parentage)

inductive SuspensionDuty | mustSuspend | maySuspend | none
  deriving DecidableEq, Repr

/-- Source: Lei 39/2009 [corpo] art. 15 n.º 4 and n.º 5 (vigor 2023-09-09). Suspension is mandatory on signs of false identity declarations, optional when missing data compromises identification. -/
def suspensionDuty (falseDeclarationIndicia missingDataCompromisesId : Bool) : SuspensionDuty :=
  if falseDeclarationIndicia then .mustSuspend
  else if missingDataCompromisesId then .maySuspend else .none

/-- Source: Lei 39/2009 [corpo] art. 15 n.º 8 (vigor 2023-09-09). Suspending the register ends all support at once and requires immediate documented notice to the APCVD. -/
def mustCeaseSupportAndNotify (registerSuspended : Bool) : Bool := registerSuspended

/-- Source: Lei 39/2009 [corpo] art. 15 n.º 9 (vigor 2023-09-09). A suspension that lasts one year obliges the promoter to cancel the registration with the APCVD. -/
def mustCancelRegistration (suspendedSince today : Date) : Bool := decide (addMonths suspendedSince 12 ≤ today)

theorem anulacao_exemplo :
    mustCancelRegistration ⟨2024, 2, 29⟩ ⟨2025, 2, 27⟩ = false ∧
    mustCancelRegistration ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ = true := by decide

/-! ## Art. 16-A -/

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 1 and n.º 6 (vigor 2023-09-09). Home and visitors' special zones are required in professional competitions. -/
def specialZonesRequired (professional : Bool) : Bool := professional

structure Ticket where
  valid : Bool
  viaPromoterElectronic : Bool
  named : Bool
  idMatched : Bool

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 3 (vigor 2023-09-09). Tickets are bought only electronically from the promoter; if the organizer so determines, also in the holder's name matched to photo ID. -/
def ticketAcquisitionLawful (t : Ticket) (organizerRequiresNamed : Bool) : Bool :=
  t.viaPromoterElectronic && (!organizerRequiresNamed || (t.named && t.idMatched))

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 15 (vigor 2023-09-09). Purchase by a child under 16 is barred unless accompanied by an adult. -/
def acquisitionAgeOk (ageAtPurchase : Nat) (accompaniedByAdult : Bool) : Bool :=
  decide (16 ≤ ageAtPurchase) || accompaniedByAdult

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 15 and n.º 16 (vigor 2023-09-09). Use by a child under 16 is barred unless accompanied by an adult; age is proved by a document at entry. -/
def entryAgeOk (ageAtEntry : Nat) (documentShown accompaniedByAdult : Bool) : Bool :=
  (decide (16 ≤ ageAtEntry) && documentShown) || accompaniedByAdult

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 2, n.º 3 and n.º 15 (vigor 2023-09-09). Entry to a special zone requires a valid, lawfully acquired ticket and the age condition. -/
def zoneEntryAllowed (t : Ticket) (organizerRequiresNamed : Bool) (ageAtEntry : Nat) (documentShown accompaniedByAdult : Bool) : Bool :=
  t.valid && ticketAcquisitionLawful t organizerRequiresNamed && entryAgeOk ageAtEntry documentShown accompaniedByAdult

theorem idade_aquisicao_vs_ingresso :
    ∃ a b : Nat, acquisitionAgeOk a false = false ∧ entryAgeOk b true false = true ∧ a < 16 ∧ 16 ≤ b :=
  ⟨15, 16, by decide, by decide, by decide, by decide⟩

theorem sem_documento_menor_barrado : entryAgeOk 20 false false = false := by decide

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 7 (vigor 2023-09-09). Visiting clubs give the estimated numbers at least 48 hours ahead. -/
def visitorInfoInTime (hoursBefore : Nat) : Bool := decide (48 ≤ hoursBefore)

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 8 and n.º 9 (vigor 2023-09-09). Noise instruments and large banners are allowed in the zone only for registered groups, in choreographies, within the sector and with joint approval. -/
def materialsPermitted (usedByRegisteredGroup inChoreography withinSector jointApproval : Bool) : Bool :=
  usedByRegisteredGroup && inChoreography && withinSector && jointApproval

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 11 (vigor 2023-09-09). Use outside n.ºs 8 and 9 means immediate removal of the fan and seizure of the materials. -/
def mustRemoveAndSeize (permitted : Bool) : Bool := !permitted

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 10 (vigor 2023-09-09). Registered groups may be only in the special zones; others are not so restricted by this rule. -/
def groupPlacementOk (registeredGroup inSpecialZone : Bool) : Bool := !registeredGroup || inSpecialZone

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 12 (vigor 2023-09-09). Breach of n.ºs 1, 4, 5, 6 or 10 means closed doors, imposed by the APCVD. -/
def closedDoorsImposed (b1 b4 b5 b6 b10 : Bool) : Bool := b1 || b4 || b5 || b6 || b10

/-- Source: Lei 39/2009 [corpo] art. 16-A n.º 13 (vigor 2023-09-09). A visiting club breaching n.º 7 cannot receive tickets for matches in which it is again the visitor. -/
def visitorTicketsBarred (breachedN7 : Bool) : Bool := breachedN7

end Law.Acts.Lei_39_2009.P001
