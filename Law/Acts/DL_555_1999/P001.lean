import Law.Common
import Law.Urbanismo.RJUE

/-!
# DL 555/1999 (RJUE) — municipal regulations, titles, exemptions, requests, alterations, communication, cessions

## Articles formalized (all in `[corpo]`)
3, 4-A, 6, 6-A, 7, 9, 12, 25, 27, 34, 35, 40-A, 43, 44. Nothing in the batch is triaged.

## Modelling choices and readings
* Lengths are in decimetres and areas in square decimetres (so 2,2 m = 22 dm and 10 m² = 1000 dm²), so that every
  limit of article 6-A is a natural number.
* Procedural deadlines in days are natural numbers (`elapsed`, `days`); "no prazo de N dias" is
  `elapsed ≤ N` and the "decurso" of a deadline is `N < elapsed`. The act has no rule of its own for
  counting days, and art. 122 sends to the CPA: by CPA art. 87 b) to d) the day of the event is not
  counted and a period of up to six months stops on Saturdays, Sundays and holidays. Whoever gives
  `elapsed` counts the days in that way (see `Law/Prazos`). Periods in years use
  `Law.Urbanismo.RJUE.addMonths` (CC 279 c), the period ends on the corresponding day).
* Judgments the statute leaves open ("pequenas obras", "alterem significativamente a topografia", "proporcionais à
  sobrecarga", whether a parcel is "admissível", whether the location of equipment is "justificada") are `Bool` inputs.
* Values defined elsewhere are parameters: the plan parameters of article 43 n.º 2, the minimum area of article 6 n.º 5 b),
  the complexity order between operations of article 9 n.º 3 (article 2 gives no order), the thresholds of article 22
  n.º 2 are those of `Law.Urbanismo.RJUE.consMandatory`.
* 6-A n.º 1 a): "ou, em alternativa, à cércea" is read as `height ≤ 2,2 m ∨ height ≤ cércea`, with the 10 m² area and the
  "não confinem com a via pública" conditions applying to both alternatives. 6-A n.º 1 b): the condition "não confinem"
  is applied to the fences only. 6-A n.º 1 g): the hidden-tank condition is applied to the storage units and thermal
  collectors only. 6-A n.º 1 f): "edificações referidas nas alíneas anteriores" is read as those of a), b), c) and e).
  6-A n.º 3: "limites além dos previstos" is read as limits at least as large.
* 6 n.º 6: the ten-year ban ends at the end of the corresponding day, so a new destaque is allowed from the day after.
* 35 n.º 10: the lapse of the successive control is "one year from payment, or the date the building starts to be used if
  that is later" (`lapseDate`); the alternative reading "one year from the later of the two" is `lapseDateAlt`.
* 44 n.º 5: "para esses fins" is read in the literal way (any of the four situations frees every purpose of n.º 1) in
  `noCessionLiteral`, and in a purpose-by-purpose way in `noCessionNarrow`.
* 27 n.º 3: the opposition of the majority of the area of the lots is read as applying to every
  alteration of a loteamento licence except those excepted by n.º 11, including the ones approved by
  simple deliberation under n.ºs 8 and 9: it is a limit to the approval and not a formality. The
  public consultation of n.º 2 is a formality, and n.ºs 8 and 9 approve «com dispensa de quaisquer
  outras formalidades», so `consultationRequired` leaves those alterations out. The other reading
  keeps it for them, by the «sem prejuízo das demais disposições legais e regulamentares aplicáveis»
  of n.º 8 (`consultationRequiredAlways`).
* 6 n.º 1 opens with «Sem prejuízo do disposto na alínea d) do n.º 2 do artigo 4.º», which submits
  to licence the works on classified property and some works in protection zones
  (`licensedAsProtected`). It is applied to every alínea about works, g) included, except c),
  which follows art. 6-A: the replacement of window frames is exempt in a protection zone too
  («incluindo nos imóveis situados em zonas de proteção de imóveis classificados ou em vias de
  classificação», 6-A n.º 1 j)). Only k) exempts the conservation of classified property. With
  favourable prior information those works are subject to comunicação prévia (4 n.º 4 l)), so h)
  does not exempt them. In protection zones art. 4 names «construção, ampliação, alteração
  exterior ou demolição»: whether that includes the reconstruction depends on the reading, since 2
  c) defines it as «as obras de construção subsequentes à demolição» while the first part of the
  alínea names it apart. The Boolean `reconIsConstruction` chooses.
* 6-A n.º 1 g): «associada a edificação principal» is applied to the photovoltaic panels and the
  wind generators, which the text names before it, and not to the storage units and thermal
  collectors, which come after «bem como».
* 44 n.º 5, purpose by purpose: the infrastructures of 2 h) are the roads and networks «e ainda
  espaços verdes e outros espaços de utilização colectiva», so a property already served by them is
  freed from ceding for roads and green spaces. It is not freed from ceding for equipment, which 2
  h) does not name.

## Findings
* `n3_operations_not_exempt_by_n1`: 7 n.º 3 regulates loteamento and urbanização works of local authorities "em área não
  abrangida por plano municipal ou intermunicipal", and n.º 8 treats them as operations "previstas no presente artigo", but
  the only provision of n.º 1 that exempts operations of local authorities, alínea a), requires "área abrangida por plano".
  Read literally, no alínea of n.º 1 exempts them. This depends on reading n.º 3 as an exemption (and not as a duty
  that adds to licensing); under the second reading the article is coherent.

## Other consequences proved (not claimed as errors)
* `simple8_needs_34_fogos`, `simple9_needs_10_fogos`: a change of one dwelling by simple deliberation (27 n.º 8 at 3 %,
  27 n.º 9 at 10 % per lot) is possible only for 34 or more, or 10 or more dwellings.
* `lapse_readings_differ`: the two readings of 35 n.º 10 differ when use starts after payment.
* `no_cession_readings_differ`, `narrow_implies_literal`: the two readings of 44 n.º 5.
* `classified_conservation_only_by_k`, `protection_zone_conservation_exempt`,
  `reconstruction_readings_differ`, `unprotected_not_licensed`: 6 n.º 1 with 4 n.º 2 d).
* `late_deliberation_does_not_undo`, `housing_compensation_needs_missed_parameter`: 27 n.º 10 and 43
  n.º 5.
* `scarce_mono_limits`, `classified_never_scarce`, `window_in_protection_zone`: 6-A.
* `straddling_tie_undetermined`: 6 n.º 10 does not say what happens when the two areas are equal.

## Left out
* Organisational or purely procedural content: 3 n.º 2 (list of matters the regulations cover), n.º 7; 4-A n.ºs 1, 3, 6, 9
  (models by portaria, update of the síntese, responsibility for filling in, compulsory registration of the loteamento);
  6 n.ºs 8, 9, 12; 6-A n.º 4; 7 n.º 9; 9 n.ºs 4, 6, 9; 27 n.ºs 1, 4, 6, 7; 35 n.ºs 1, 2, 4–6;
  43 n.ºs 1, 4 (private spaces are common parts of the lots, under the Civil Code); 44 n.ºs 9–10 (municipal responsibility
  for the ceded parcels). The approval of models by portaria, the content of the cited articles (14, 54, 62-A, 71, 80-A,
  89, 117) and of the other law cited (CC 1420–1438-A, DL 80/2015, DL 263-A/2007) are not reproduced.
* Repealed: 6 n.ºs 2, 3 and 11, 9 n.ºs 2 and 5, 25 n.º 2, 35 n.ºs 3 and 7, 44 n.º 7.
-/

namespace Law.Acts.DL_555_1999.P001

open Law Law.Date
open Law.Urbanismo.RJUE (addMonths consMandatory)

/-! ## Article 3 — Regulamentos municipais -/

/-- A norm of a municipal urbanisation or building regulation, described by which of the forbidden contents of
article 3 n.º 3 it has. -/
structure RegNorm where
  /-- Lays down a rule of a procedural nature (n.º 3 a)). -/
  procedural : Bool
  /-- The law remits the concretisation of that procedure to municipal regulation (exception in n.º 3 a)). -/
  lawRemitsProcedure : Bool
  /-- Lays down instructional rules beyond those legally provided (n.º 3 b)). -/
  instructoryBeyondLaw : Bool
  /-- Requires elements not provided in the portaria nor in the applicable legislation (n.º 3 c)). -/
  requiresElementOutsidePortaria : Bool
  /-- Requires delivery of elements (telas finais, other documents) not legally provided (n.º 3 d)). -/
  requiresElementNotLegal : Bool
  /-- Gives the câmara cognition powers beyond articles 20 and 21 (n.º 3 e)). -/
  cognitionBeyondLaw : Bool

/-- Source: DL 555/1999 [corpo] art. 3 n.º 3 (vigor 1900-01-01). The regulations "não podem" have any of the five contents
a)–e); the exception of a) is a procedure the law remits to municipal regulation. -/
def RegNorm.forbidden (n : RegNorm) : Bool :=
  (n.procedural && !n.lawRemitsProcedure) || n.instructoryBeyondLaw || n.requiresElementOutsidePortaria ||
    n.requiresElementNotLegal || n.cognitionBeyondLaw

/-- Source: DL 555/1999 [corpo] art. 3 n.º 6 (vigor 1900-01-01). "São nulas as normas ... na parte em que disponham sobre
matérias referidas no n.º 3": a norm is null exactly when it has a forbidden content. -/
def RegNorm.null (n : RegNorm) : Bool := n.forbidden

/-- Source: DL 555/1999 [corpo] art. 3 n.ºs 4, 5 (vigor 1900-01-01). The draft goes to public discussion for "não inferior a
30 dias" before approval, and the regulation is published in the 2.ª série do Diário da República. -/
def regulationProcedureOk (discussionDays : Nat) (publishedInDR2 : Bool) : Bool :=
  decide (30 ≤ discussionDays) && publishedInDR2

/-! ## Article 4-A — Títulos urbanísticos -/

/-- How a licence was granted. -/
inductive Deferral | express | tacit
  deriving DecidableEq

/-- The documents that make up the title of a licence. -/
structure LicenceTitle where
  feesPaid : Bool
  /-- The last requerimento, duly filled in, containing the síntese da operação urbanística. -/
  lastRequestFilled : Bool
  deferral : Deferral
  /-- Notification of the express grant. -/
  notificationOfGrant : Bool
  /-- Proof of submission (tacit grant). -/
  proofOfSubmission : Bool
  /-- The operation is subject to cessions (article 44 n.º 3). -/
  cessionsRequired : Bool
  cessionsProof : Bool

/-- Source: DL 555/1999 [corpo] art. 4-A n.ºs 2, 5 (vigor 2026-10-01). The licence is titled by the proof of payment, the last
filled request, and the notification of the express grant (a) or the proof of submission in case of tacit grant (b);
where there are cessions, also their proof. -/
def LicenceTitle.complete (t : LicenceTitle) : Bool :=
  t.feesPaid && t.lastRequestFilled &&
    (match t.deferral with | .express => t.notificationOfGrant | .tacit => t.proofOfSubmission) &&
    (!t.cessionsRequired || t.cessionsProof)

/-- Simple communication or communication with a deadline. -/
inductive CommKind | simple | withDeadline
  deriving DecidableEq

/-- The documents that make up the title of a comunicação prévia. -/
structure CommTitle where
  kind : CommKind
  feesPaid : Bool
  /-- The model of the communication, duly filled in. -/
  modelFilled : Bool
  proofOfSubmission : Bool
  /-- No pronúncia by the câmara or the vistoria was not held (alínea b)). -/
  noPronouncementOrNoInspection : Bool
  /-- Accompanied by the declaração de conformidade (alínea c)). -/
  conformityDeclaration : Bool
  cessionsRequired : Bool
  cessionsProof : Bool

/-- Source: DL 555/1999 [corpo] art. 4-A n.ºs 4, 5 (vigor 2026-10-01). The comunicação prévia is titled by the proof of payment
and by a) the filled model with proof of submission; the comunicação prévia com prazo by b) the filled model with proof
of submission when there was no pronúncia or no vistoria, or c) the same accompanied by the declaração de conformidade;
where there are cessions, also their proof. -/
def CommTitle.complete (t : CommTitle) : Bool :=
  t.feesPaid && t.modelFilled && t.proofOfSubmission &&
    (match t.kind with
      | .simple => true
      | .withDeadline => t.noPronouncementOrNoInspection || t.conformityDeclaration) &&
    (!t.cessionsRequired || t.cessionsProof)

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 7 (vigor 2026-10-01). The owner or the site director publicises the operation
by updating the notice with the execution period "no prazo de 10 dias a contar do pagamento das taxas". -/
def publicityTimely (daysSincePayment : Nat) : Bool := decide (daysSincePayment ≤ 10)

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 8 (vigor 2026-10-01). For a loteamento or a building work of relevant impact
the câmara also publicises the title within the same 10 days on the municipal website and by a notice in the municipal
bulletin or, if there is none, by edital at the paços do concelho and at the seats of the juntas de freguesia concerned. -/
def cameraPublicityOk (loteamentoOrRelevantImpact : Bool) (days : Nat) (website : Bool) (hasBulletin : Bool)
    (bulletinNotice edictCouncilHall edictParishes : Bool) : Bool :=
  !loteamentoOrRelevantImpact ||
    (decide (days ≤ 10) && website && (if hasBulletin then bulletinNotice else edictCouncilHall && edictParishes))

/-- Acts that the câmara may have to communicate to the land registry. -/
inductive RegistryAct
  /-- Invalidity, lapse or revocation of the licence. -/
  | licence
  /-- Invalidity, lapse or revocation of a favourable prior information, covering all elements a)–f) of article 14 n.º 2 or not. -/
  | priorInfo (coversAllElements : Bool)
  /-- Ineptitude or lapse of the communication, preventing the operation or not. -/
  | communication (preventsOperation : Bool)

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 10 (vigor 2026-10-01). The câmara communicates to the registry the acts
declaring invalidity, lapse or revocation of the licence or of the favourable prior information that covers all the
elements a)–f), and the ineptitude or lapse of the communication that prevents the operation, in each case when it
concerns a loteamento. -/
def registryCommunicationRequired (isLoteamento : Bool) : RegistryAct → Bool
  | .licence => isLoteamento
  | .priorInfo all => isLoteamento && all
  | .communication prevents => isLoteamento && prevents

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 11 (vigor 2026-10-01). In case of lapse the communication must specify the lots
and parcels in the conditions of alíneas a) and b) of article 71 n.º 7. -/
def registryCommunicationComplete (isLapse specifiesLots : Bool) : Bool := !isLapse || specifiesLots

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 12 (vigor 2026-10-01). The substitute proves the substitution to the president
of the câmara so that it is annotated "no prazo de 15 dias a contar da data da substituição". The text places the 15 days after
"proceda ao respetivo averbamento"; it is read here as the time limit from the substitution for the proof as well. -/
def substitutionTimely (daysSinceSubstitution : Nat) : Bool := decide (daysSinceSubstitution ≤ 15)

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 13 (vigor 2026-10-01). The title of use of a building or unit passes
automatically with the property: after a transfer the holder is the new owner. -/
def useTitleHolder {P : Type} (transferred : Bool) (holderBefore newOwner : P) : P :=
  if transferred then newOwner else holderBefore

/-- The three situations of the transferor's title. -/
inductive TitleSituation
  /-- The title is presented. -/
  | presented
  /-- Not presented, the transferor declares he has it. -/
  | notPresentedHas
  /-- The transferor declares he has none. -/
  | notPresentedNone
  deriving DecidableEq

/-- What the deed must mention. -/
inductive Mention
  | existenceOfTitle
  | declarationHas
  | declarationNone
  deriving DecidableEq

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 14 (vigor 2026-10-01). The mention required by alínea a), b) or c). -/
def requiredMention : TitleSituation → Mention
  | .presented => .existenceOfTitle
  | .notPresentedHas => .declarationHas
  | .notPresentedNone => .declarationNone

/-- Source: DL 555/1999 [corpo] art. 4-A n.º 14 (vigor 2026-10-01). A deed transferring land for construction, buildings
or units is voidable ("anulabilidade") if it does not carry the mention required by the transferor's situation. -/
def deedVoidable (transfersUrbanProperty : Bool) (s : TitleSituation) (mention : Option Mention) : Bool :=
  transfersUrbanProperty && decide (mention ≠ some (requiredMention s))

/-! ## Article 6-A — Obras de escassa relevância urbanística -/

/-- The limits of alíneas a)–c) of article 6-A n.º 1 (dm and dm²). -/
structure Limits where
  annexHeight : Nat
  annexArea : Nat
  fenceHeight : Nat
  retainingHeight : Nat
  /-- The greenhouse height must be strictly below this. -/
  greenhouseHeight : Nat
  greenhouseArea : Nat

/-- Source: DL 555/1999 [corpo] art. 6-A n.º 1 a) b) c) (vigor 2026-10-01). Statutory limits: 2,2 m and 10 m²; 1,8 m;
2 m; 3 m and 20 m². -/
def Limits.statutory : Limits := ⟨22, 1000, 18, 20, 30, 2000⟩

/-- The works of article 6-A n.º 1 (length in dm, area in dm²). -/
inductive Work
  /-- a) Annex to the main building: height, ground-floor cércea of the main building, area, borders the public road. -/
  | annex (height cercea area : Nat) (bordersRoad : Bool)
  /-- b) Fence wall. -/
  | fence (height : Nat) (bordersRoad : Bool)
  /-- b) Retaining wall; `alters` = alters significantly the topography. -/
  | retainingWall (height : Nat) (alters : Bool)
  /-- c) Garden greenhouse. -/
  | greenhouse (height area : Nat)
  /-- d) Small works on the surroundings; `small` is a judgment. -/
  | surroundings (small affectsPublicDomain : Bool)
  /-- e) Leisure equipment associated with the main building. -/
  | leisure (area mainArea : Nat)
  /-- f) Demolition of one of the buildings above. -/
  | demolition (target : Work)
  /-- g) Photovoltaic panels: area, roof area of the building, height above the building;
  `associated` = the installation is associated with a main building. -/
  | photovoltaic (area roofArea heightAbove : Nat) (associated : Bool)
  /-- g) Wind generator: height above the building and radius of the generating equipment;
  `associated` as above. -/
  | wind (heightAbove radius : Nat) (associated : Bool)
  /-- g) Storage unit or solar thermal collector; `hidden` = the tank or unit is hidden. -/
  | storageOrThermal (area roofArea heightAbove : Nat) (hidden : Bool)
  /-- h) Replacement of exterior cladding or roofing. -/
  | cladding (sameFinish improvesEfficiency : Bool)
  /-- i) Other works qualified by the municipal regulation. -/
  | other (qualifiedByRegulation : Bool)
  /-- j) Replacement of window frames. -/
  | windows (keepsGeometryAndVolume sameFinish improvesEfficiency : Bool)

/-- Where the work is: the three exceptions of n.º 2. -/
structure Site where
  /-- a) Classified or in classification (national, public or municipal interest). -/
  classified : Bool
  /-- b) In the protection zone of a classified property or one in classification. -/
  protectionZone : Bool
  /-- c) Integrated in a classified set or site or one in classification. -/
  inClassifiedSet : Bool

/-- Source: DL 555/1999 [corpo] art. 6-A n.º 1 (vigor 2026-10-01). Whether the work meets the conditions of the alínea
that lists it, with the limits `L` (the statutory ones, or the municipal ones of n.º 3). -/
def Work.baseOk (L : Limits) : Work → Bool
  | .annex h c a b => (decide (h ≤ L.annexHeight) || decide (h ≤ c)) && decide (a ≤ L.annexArea) && !b
  | .fence h b => decide (h ≤ L.fenceHeight) && !b
  | .retainingWall h alt => decide (h ≤ L.retainingHeight) || !alt
  | .greenhouse h a => decide (h < L.greenhouseHeight) && decide (a ≤ L.greenhouseArea)
  | .surroundings small aff => small && !aff
  | .leisure a m => decide (a < m)
  | .demolition t =>
      (match t with
        | .annex .. | .fence .. | .retainingWall .. | .greenhouse .. | .leisure .. => true
        | _ => false) && t.baseOk L
  | .photovoltaic a r h m => decide (a ≤ r) && decide (h ≤ 10) && m
  | .wind h r m => decide (h ≤ 40) && decide (r ≤ 15) && m
  | .storageOrThermal a r h hid => decide (a ≤ r) && decide (h ≤ 10) && hid
  | .cladding s e => s && e
  | .other q => q
  | .windows g s e => g && s && e

/-- Source: DL 555/1999 [corpo] art. 6-A n.º 2 (vigor 2026-10-01). The exceptions: works in classified properties and in
classified sets, and in protection zones except the replacement of window frames of alínea j). -/
def Work.excluded (site : Site) (w : Work) : Bool :=
  site.classified || site.inClassifiedSet ||
    (site.protectionZone && (match w with | .windows .. => false | _ => true))

/-- Source: DL 555/1999 [corpo] art. 6-A n.ºs 1, 2 (vigor 2026-10-01). A work of "escassa relevância urbanística". -/
def Work.scarce (L : Limits) (site : Site) (w : Work) : Bool := w.baseOk L && !w.excluded site

/-- Source: DL 555/1999 [corpo] art. 6-A n.º 3 (vigor 2026-10-01). The municipal limits are at least the statutory ones. -/
def Limits.atLeast (M L : Limits) : Bool :=
  decide (L.annexHeight ≤ M.annexHeight) && decide (L.annexArea ≤ M.annexArea) &&
    decide (L.fenceHeight ≤ M.fenceHeight) && decide (L.retainingHeight ≤ M.retainingHeight) &&
    decide (L.greenhouseHeight ≤ M.greenhouseHeight) && decide (L.greenhouseArea ≤ M.greenhouseArea)

/-- The notification of the installation of a wind generator. -/
structure WindNotification where
  location : Bool
  cerceaAndRadius : Bool
  noiseLevel : Bool
  responsibilityStatement : Bool

/-- Source: DL 555/1999 [corpo] art. 6-A n.º 6 (vigor 2026-10-01). The notification must include the location, the cércea
and radius, the noise level and the termo de responsabilidade. -/
def WindNotification.complete (n : WindNotification) : Bool :=
  n.location && n.cerceaAndRadius && n.noiseLevel && n.responsibilityStatement

/-- Source: DL 555/1999 [corpo] art. 6-A n.º 5 (vigor 2026-10-01). The installation of a wind generator is preceded by a
notification to the câmara; other works need none. -/
def Work.installationOk (w : Work) (notification : Option WindNotification) : Bool :=
  match w with
  | .wind .. => match notification with | some n => n.complete | none => false
  | _ => true

theorem classified_never_scarce (L : Limits) (site : Site)
    (h : (site.classified || site.inClassifiedSet) = true) (w : Work) :
    w.scarce L site = false := by
  simp [Work.scarce, Work.excluded, h]

theorem window_in_protection_zone (L : Limits) (g s e : Bool) :
    Work.scarce L ⟨false, true, false⟩ (.windows g s e) = (g && s && e) := by
  simp [Work.scarce, Work.excluded, Work.baseOk]

/-- Municipal limits at least as large only admit more works. -/
theorem scarce_mono_limits (M L : Limits) (hM : M.atLeast L = true) (site : Site) (w : Work) :
    w.scarce L site = true → w.scarce M site = true := by
  simp only [Limits.atLeast, Bool.and_eq_true, decide_eq_true_eq] at hM
  obtain ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩ := hM
  simp only [Work.scarce, Bool.and_eq_true, Bool.not_eq_true']
  intro ⟨hb, hx⟩
  refine ⟨?_, hx⟩
  clear hx
  induction w with
  | annex h c a b =>
      simp only [Work.baseOk, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at hb ⊢
      obtain ⟨⟨hh, ha⟩, hbb⟩ := hb
      exact ⟨⟨by omega, by omega⟩, hbb⟩
  | fence h b =>
      simp only [Work.baseOk, Bool.and_eq_true, decide_eq_true_eq] at hb ⊢
      exact ⟨by omega, hb.2⟩
  | retainingWall h alt =>
      simp only [Work.baseOk, Bool.or_eq_true, decide_eq_true_eq] at hb ⊢
      rcases hb with hb | hb
      · exact Or.inl (by omega)
      · exact Or.inr hb
  | greenhouse h a =>
      simp only [Work.baseOk, Bool.and_eq_true, decide_eq_true_eq] at hb ⊢
      exact ⟨by omega, by omega⟩
  | demolition t ih =>
      simp only [Work.baseOk, Bool.and_eq_true] at hb ⊢
      exact ⟨hb.1, ih hb.2⟩
  | _ => simpa [Work.baseOk] using hb

/-! ## Article 6 — Isenção de licença e comunicação prévia -/

/-- The conditions of an interior alteration (n.º 1 b)). -/
structure InteriorAlteration where
  /-- Implies exterior modifications with impact on physical or aesthetic characteristics (heights, façades, roofs). -/
  exteriorImpact : Bool
  /-- Implies an intervention on the stability of the building. -/
  touchesStability : Bool
  /-- Stability project and termo de responsabilidade by a qualified technician. -/
  stabilityProjectAndTermo : Bool
  /-- The termo declares that the works improve or do not harm the structure. -/
  termoDeclaresNoHarm : Bool
  /-- A seismic reinforcement project is required by law. -/
  seismicRequired : Bool
  /-- It was deposited with the information on the start of works. -/
  seismicDeposited : Bool

/-- Source: DL 555/1999 [corpo] art. 6 n.º 1 b) (vigor 2026-10-01). Interior alterations are exempt if i) there are no
exterior modifications with impact and ii) either the stability is not affected or the intervention comes with the stability
project and termo and, where required, the seismic project deposited. -/
def InteriorAlteration.exempt (a : InteriorAlteration) : Bool :=
  !a.exteriorImpact &&
    (!a.touchesStability || (a.stabilityProjectAndTermo && a.termoDeclaresNoHarm && (!a.seismicRequired || a.seismicDeposited)))

/-- Where a parcel to be detached lies relative to the urban perimeter. -/
inductive Loc
  /-- In urban perimeter or delimited rural cluster. -/
  | urban
  /-- Outside them. -/
  | outside
  /-- The parcel to be detached lies partly in and partly outside: the two areas. -/
  | straddling (areaInside areaOutside : Nat)

/-- The rule of n.º 4 or of n.º 5 that applies. -/
inductive DestaqueRule | n4 | n5
  deriving DecidableEq

/-- Source: DL 555/1999 [corpo] art. 6 n.º 10 (vigor 2026-10-01). A parcel in urban perimeter is judged by n.º 4, one outside
by n.º 5, one that lies on both sides by the location of the larger area. With equal areas the text gives no rule (`none`). -/
def Loc.rule : Loc → Option DestaqueRule
  | .urban => some .n4
  | .outside => some .n5
  | .straddling i o => if o < i then some .n4 else if i < o then some .n5 else none

/-- A destaque. -/
structure Destaque where
  /-- Detaches one single parcel of a property with a land-registry description. -/
  singleParcelWithDescription : Bool
  /-- The two resulting parcels border public streets (n.º 4). -/
  bothBorderPublicStreets : Bool
  loc : Loc
  /-- On the detached parcel only a building exclusively for housing with at most two dwellings is built (n.º 5 a)). -/
  detachedOnlyHousingMax2 : Bool
  /-- Area of the remainder and the minimum area of the plan or the unit of cultivation (n.º 5 b)). -/
  remainderArea : Nat
  minimumArea : Nat
  /-- Date of the destaque and of the previous one from the original property, if any. -/
  date : Date
  previousDate : Option Date

/-- Source: DL 555/1999 [corpo] art. 6 n.º 6 (vigor 2026-10-01). No new destaque from the original property for ten years from
the date of the previous one (here: only on a day after the corresponding day ten years later). -/
def newDestaqueAllowed (previous : Option Date) (date : Date) : Bool :=
  match previous with
  | none => true
  | some p => decide (addMonths p 120 < date)

/-- Source: DL 555/1999 [corpo] art. 6 n.ºs 4, 5, 6 (vigor 2026-10-01). A destaque is exempt if it satisfies the condition
of the rule selected by n.º 10 and the ten-year ban. -/
def Destaque.exempt (d : Destaque) : Bool :=
  d.singleParcelWithDescription && newDestaqueAllowed d.previousDate d.date &&
    (match d.loc.rule with
      | some .n4 => d.bothBorderPublicStreets
      | some .n5 => d.detachedOnlyHousingMax2 && decide (d.minimumArea ≤ d.remainderArea)
      | none => false)

/-- Source: DL 555/1999 [corpo] art. 6 n.º 7 (vigor 2026-10-01). The building restriction and the non-subdivision burden
must be registered on the parcels, otherwise no construction work can be licensed or communicated on them. -/
def worksOnParcelAdmissible (burdensRegistered : Bool) : Bool := burdensRegistered

/-- The kinds of work of article 4 n.º 2 d); `other` is an operation that is none of them. -/
inductive WorkKind
  | construction | reconstruction | enlargement | exteriorAlteration | interiorAlteration
  | conservation | demolition | other
  deriving DecidableEq

/-- Source: DL 555/1999 [corpo] art. 4 n.º 2 d) (vigor 2026-10-01), first part: «conservação,
reconstrução, ampliação, alteração ou demolição» of classified property. -/
def WorkKind.namedForClassified : WorkKind → Bool
  | .construction => false
  | .other => false
  | _ => true

/-- Source: DL 555/1999 [corpo] art. 4 n.º 2 d) (vigor 2026-10-01), second part: «construção,
ampliação, alteração exterior ou demolição» in protection zones. `reconIsConstruction` chooses the
reading for the reconstruction. -/
def WorkKind.namedForZone (reconIsConstruction : Bool) : WorkKind → Bool
  | .construction => true
  | .enlargement => true
  | .exteriorAlteration => true
  | .demolition => true
  | .reconstruction => reconIsConstruction
  | _ => false

/-- Source: DL 555/1999 [corpo] art. 4 n.º 2 d) (vigor 2026-10-01). Works subject to licence because
of the property, by its two parts. -/
def licensedAsProtected (reconIsConstruction : Bool) (site : Site) (w : WorkKind) : Bool :=
  ((site.classified || site.inClassifiedSet) && w.namedForClassified) ||
    (site.protectionZone && w.namedForZone reconIsConstruction)

/-- The exempt operations of n.º 1. -/
inductive Exemption
  /-- a) -/
  | conservation
  /-- b) -/
  | interiorAlteration (a : InteriorAlteration)
  /-- c); `scarce` is the result of `Work.scarce`, which leaves out the protected property, except
  the window frames of art. 6-A n.º 1 j) in a protection zone. -/
  | scarce (scarce : Bool)
  /-- d) -/
  | destaque (d : Destaque)
  /-- e) -/
  | reconstruction
  /-- g) `withinIntimation`: limited to the works specified in the intimation. -/
  | intimationWorks (kind : WorkKind) (withinIntimation : Bool)
  /-- h) Operation preceded by favourable prior information covering all the applicable elements, unless it is a use or a
  change of use. -/
  | priorInformation (kind : WorkKind) (coversAllApplicable useOrChangeOfUse : Bool)
  /-- i) Demolition of illegal buildings. -/
  | demolition (illegalBuildings : Bool)
  /-- k) Conservation of classified property: with the favourable opinion of the competent entity delivered with the
  information on the start of works. -/
  | classifiedConservation (favourableOpinion delivered : Bool)

/-- Source: DL 555/1999 [corpo] art. 6 n.º 1 (vigor 2026-10-01). Exempt from licence and comunicação
prévia (alíneas a)–e), g)–i), k); f) and j) are repealed), «Sem prejuízo do disposto na alínea d) do
n.º 2 do artigo 4.º»: a work of that alínea is exempt only under k), or under c) as far as art. 6-A
admits it (the window frames of its n.º 1 j) in a protection zone). -/
def Exemption.exempt (reconIsConstruction : Bool) (site : Site) : Exemption → Bool
  | .conservation => !licensedAsProtected reconIsConstruction site .conservation
  | .interiorAlteration a =>
      a.exempt && !licensedAsProtected reconIsConstruction site .interiorAlteration
  | .scarce s => s
  | .destaque d => d.exempt
  | .reconstruction => !licensedAsProtected reconIsConstruction site .reconstruction
  | .intimationWorks k w => w && !licensedAsProtected reconIsConstruction site k
  | .priorInformation k all use => all && !use && !licensedAsProtected reconIsConstruction site k
  | .demolition ill => ill && !licensedAsProtected reconIsConstruction site .demolition
  | .classifiedConservation f d => (site.classified || site.inClassifiedSet) && f && d

/-- The conservation of classified property is exempt only under k), with the favourable opinion
delivered: not under a), g) or h). For c) see `classified_never_scarce`; the other alíneas are not
about conservation. -/
theorem classified_conservation_only_by_k (r : Bool) (site : Site) (f d w t u : Bool)
    (h : (site.classified || site.inClassifiedSet) = true) :
    Exemption.exempt r site .conservation = false ∧
    Exemption.exempt r site (.intimationWorks .conservation w) = false ∧
    Exemption.exempt r site (.priorInformation .conservation t u) = false ∧
    Exemption.exempt r site (.classifiedConservation f d) = (f && d) := by
  simp [Exemption.exempt, licensedAsProtected, WorkKind.namedForClassified, h]

/-- In a protection zone the conservation stays exempt under a): art. 4 n.º 2 d) does not name it
there. -/
theorem protection_zone_conservation_exempt (r : Bool) :
    Exemption.exempt r ⟨false, true, false⟩ .conservation = true := by
  cases r <;> decide

/-- The two readings of the reconstruction in a protection zone. -/
theorem reconstruction_readings_differ :
    Exemption.exempt true ⟨false, true, false⟩ .reconstruction = false ∧
    Exemption.exempt false ⟨false, true, false⟩ .reconstruction = true := by decide

/-- Outside protected property the opening words of n.º 1 take no exemption away. -/
theorem unprotected_not_licensed (r : Bool) (w : WorkKind) :
    licensedAsProtected r ⟨false, false, false⟩ w = false := by
  simp [licensedAsProtected]

/-- Source: DL 555/1999 [corpo] art. 6 n.º 13 (vigor 2026-10-01). Before the information on the start of works (or the
registration) the exempt operation must have formalised the cessions where it is a loteamento or of relevant impact, posted
the caução of article 54 where due and paid the fees. -/
def mayInformStart (cessionsDue cessionsFormalised cautionDue cautionPosted feesPaid : Bool) : Bool :=
  (!cessionsDue || cessionsFormalised) && (!cautionDue || cautionPosted) && feesPaid

/-- Source: DL 555/1999 [corpo] art. 6 n.º 14 (vigor 2026-10-01). In an operation that includes works subject to licence or
communication and exempt works, the exempt works may proceed whatever the state of the other formalities, provided they
comply fully with the legal and regulatory norms. -/
def exemptWorkMayProceed (compliesFully : Bool) (_otherFormalitiesDone : Bool) : Bool := compliesFully

theorem straddling_tie_undetermined (a : Nat) : (Loc.straddling a a).rule = none := by simp [Loc.rule]

theorem destaque_ban_example :
    newDestaqueAllowed (some ⟨2020, 2, 29⟩) ⟨2030, 2, 28⟩ = false ∧
    newDestaqueAllowed (some ⟨2020, 2, 29⟩) ⟨2030, 3, 1⟩ = true := by decide

theorem no_exemption_on_tie (d : Destaque) (a : Nat) (h : d.loc = .straddling a a) : d.exempt = false := by
  simp [Destaque.exempt, h, Loc.rule]

/-! ## Article 7 — Operações promovidas pela Administração Pública ou para fins de interesse público -/

/-- Who promotes the operation. -/
inductive Promoter
  /-- Autarquias locais, their associations, municipal or intermunicipal companies (`isMunicipality`: the municipality
  itself; `isCompany`: a municipal or intermunicipal company, which n.º 3 does not name). -/
  | local (isMunicipality isCompany : Bool)
  /-- The State, public institutes (including public real-estate investment funds), universities, polytechnics and public
  companies of the State and regional business sector (`isStateItself`: the State itself, the only one n.º 4 names). -/
  | state (isStateItself : Bool)
  /-- Concessionaire of public works or services. -/
  | concessionaire
  /-- Housing cooperative or other private entity. -/
  | privateHousing
  /-- Anyone else. -/
  | other

/-- The purposes of alínea b). -/
inductive Purpose
  | publicServices
  | directPublicUse
  /-- Port areas or public railway, airport or water domain: in its jurisdiction and pursuing its attributions. -/
  | portRailAirWater (inJurisdictionPursuingAttributions : Bool)
  | housing
  | industrialOrLogisticsPark
  | culturalHeritageEquipment
  | none

/-- Kind of operation; `terrain` = "trabalhos de remodelação de terrenos" (article 2 m)). -/
inductive OpKind | lot | urbanisation | building | terrain | other
  deriving DecidableEq

/-- Facilities of alínea h). -/
inductive Facility | none | elderlyResidence | daycare | urgentHousingBolsa
  deriving DecidableEq

/-- An operation promoted for public purposes. -/
structure Op7 where
  promoter : Promoter
  kind : OpKind
  /-- In an area covered by a municipal or intermunicipal territorial plan. -/
  coveredByTerritorialPlan : Bool
  purpose : Purpose
  /-- Concessionaire: the operation pursues the object of the concession. -/
  pursuesConcession : Bool
  /-- Private entity: the urbanistic parameters are part of the concession or cession contract with a local authority or
  State entity, concluded after a competitive procedure. -/
  parametersInContractAfterCompetition : Bool
  facility : Facility
  publiclyFunded : Bool
  regulatorFavourable : Bool

/-- Source: DL 555/1999 [corpo] art. 7 n.º 1 (vigor 2026-10-01). Exempt from licence, comunicação prévia or comunicação prévia
com prazo: a) operations of local authorities in an area covered by a plan; b) operations of the State bloc for the purposes
i)–vi); e) of concessionaires pursuing the concession; g) loteamento, urbanização, edification and terrain works of private
entities for housing, under a contract after competition; h) edification and rehabilitation of elderly residences, day-care
centres and the Bolsa Nacional with public funding and favourable opinion. -/
def Op7.exempt (o : Op7) : Bool :=
  (match o.promoter with
    | .local _ _ => o.coveredByTerritorialPlan
    | .state _ =>
        (match o.purpose with
          | .publicServices | .directPublicUse | .housing | .industrialOrLogisticsPark | .culturalHeritageEquipment => true
          | .portRailAirWater j => j
          | .none => false)
    | .concessionaire => o.pursuesConcession
    | .privateHousing =>
        (match o.purpose with | .housing => true | _ => false) && decide (o.kind ≠ .other) &&
          o.parametersInContractAfterCompetition
    | .other => false) ||
  (decide (o.facility ≠ .none) && o.kind = .building && o.publiclyFunded && o.regulatorFavourable)

/-- Source: DL 555/1999 [corpo] art. 7 n.º 2 (vigor 2026-10-01). The operations of n.º 1 (the exempt ones), except those promoted
by the municipalities themselves, require a prior non-binding opinion of the câmara. -/
def needsCameraOpinion (o : Op7) : Bool :=
  o.exempt && (match o.promoter with | .local true _ => false | _ => true)

/-- Source: DL 555/1999 [corpo] art. 7 n.º 2 (vigor 2026-10-01). The opinion is due "no prazo de 20 dias" from the receipt of
the request; `suspension` are the days the deadline is suspended under n.º 5. -/
def opinionDeadline (suspension : Nat) : Nat := 20 + suspension

/-- Source: DL 555/1999 [corpo] art. 7 n.º 5 (vigor 2026-10-01). A loteamento or urbanização exempt under this article in an
area not covered by an urbanisation or detail plan goes to public discussion (announcement 8 days, duration 15 days). -/
def publicDiscussionRequired (o : Op7) (coveredByUrbanisationOrDetailPlan : Bool) : Bool :=
  o.exempt && (decide (o.kind = .lot) || decide (o.kind = .urbanisation)) && !coveredByUrbanisationOrDetailPlan

/-- Source: DL 555/1999 [corpo] art. 7 n.º 5 (vigor 2026-10-01). The announcement and the discussion last 8 and 15 days. -/
def discussionSpan : Nat := 8 + 15

/-- Source: DL 555/1999 [corpo] art. 7 n.ºs 3, 4 (vigor 2026-10-01). A loteamento or urbanização of a local authority or its
association (not of a municipal company) outside a plan area needs prior authorisation of the municipal assembly after the
non-binding opinion of the CCDR (20 days); one of the State itself needs prior authorisation of the two ministers after
hearing the câmara (20 days). -/
def authorisationRequired (o : Op7) : Bool :=
  (decide (o.kind = .lot) || decide (o.kind = .urbanisation)) &&
    (match o.promoter with
      | .local _ isCompany => !isCompany && !o.coveredByTerritorialPlan
      | .state isStateItself => isStateItself
      | _ => false)

/-- What was done before the works of an operation of article 7. -/
structure StartFacts where
  /-- The opinion of n.º 2 was issued. -/
  opinionIssued : Bool
  /-- The operation was the object of a request for prior information, the alternative of n.º 2, and
  it was answered. -/
  priorInformationIssued : Bool
  /-- Days since the request for the opinion, and days the deadline was suspended (n.º 5). -/
  elapsed : Nat
  suspension : Nat
  /-- The authorisation of n.º 3 or n.º 4 was issued. -/
  authorisationIssued : Bool
  feesPaid : Bool
  cessionsDue : Bool
  cessionsFormalised : Bool

/-- Source: DL 555/1999 [corpo] art. 80 n.º 3 (vigor 2026-10-01). The works of article 7 start only
after the payment of the fees and charges due (`feesPaid`, true if none is due) and the
formalisation of the cessions, «quando aplicável». -/
def StartFacts.feesAndCessionsDone (s : StartFacts) : Bool :=
  s.feesPaid && (!s.cessionsDue || s.cessionsFormalised)

/-- Source: DL 555/1999 [corpo] art. 7 n.ºs 2, 8 (vigor 2026-10-01). The operation may start only
after the opinions and authorisations are issued, or after the deadlines fixed for them have elapsed
(none is fixed for the authorisations of n.ºs 3 and 4), «nos termos do disposto no n.º 3 do artigo
80.º». -/
def mayStart (o : Op7) (s : StartFacts) : Bool :=
  (!needsCameraOpinion o || s.opinionIssued || s.priorInformationIssued ||
    decide (opinionDeadline s.suspension < s.elapsed)) &&
  (!authorisationRequired o || s.authorisationIssued) && s.feesAndCessionsDone

/-- Source: DL 555/1999 [corpo] art. 7 n.º 7 (vigor 2026-10-01). Termo de responsabilidade,
publicity of start and end, information on the start of works, and before it the cessions, when due,
and the fees. -/
def preStartDutiesDone (termo publicity startInfo : Bool) (s : StartFacts) : Bool :=
  termo && publicity && startInfo && s.feesAndCessionsDone

/-- Finding that depends on the reading. A loteamento or urbanização of a local authority or its
association outside the area of a plan is not exempt under any alínea of n.º 1, although n.º 3
regulates it and n.º 8 speaks of the operations «previstas no presente artigo». No defect if n.º 3
is not an exemption but a duty that adds to licensing. -/
theorem n3_operations_not_exempt_by_n1 (o : Op7) (m : Bool) (h1 : o.promoter = .local m false)
    (h2 : o.coveredByTerritorialPlan = false) (h3 : o.kind = .lot ∨ o.kind = .urbanisation) :
    o.exempt = false ∧ authorisationRequired o = true := by
  constructor
  · simp only [Op7.exempt, h1, h2]
    rcases h3 with h | h <;> simp [h]
  · simp [authorisationRequired, h1, h2]; rcases h3 with h | h <;> simp [h]

/-! ## Article 9 — Requerimento e instrução -/

/-- Source: DL 555/1999 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The procedures begin by requerimento, comunicação prévia or
comunicação prévia com prazo, in the model of the portaria, submitted electronically through the system of article 8-A
(unless the law provides otherwise). -/
def procedureStartValid (inPortariaModel electronic otherwiseProvided : Bool) : Bool :=
  otherwiseProvided || (inPortariaModel && electronic)

/-- The operation of greatest complexity: the first of the list that no later one exceeds. -/
def mostComplex {α : Type} (c : α → Nat) : α → List α → α
  | best, [] => best
  | best, x :: xs => mostComplex c (if c best < c x then x else best) xs

/-- Source: DL 555/1999 [corpo] art. 9 n.º 3 (vigor 1900-01-01). A request covering several related operations identifies all
of them, and the procedure form is that of "o tipo de operação mais complexa". The article does not rank the types:
`c` is the complexity order. -/
def procedureOf {α : Type} (c : α → Nat) (first : α) (rest : List α) : α := mostComplex c first rest

theorem mostComplex_ge_init {α : Type} (c : α → Nat) (rest : List α) (b : α) :
    c b ≤ c (mostComplex c b rest) := by
  induction rest generalizing b with
  | nil => simp [mostComplex]
  | cons x xs ih =>
      simp only [mostComplex]
      by_cases h : c b < c x
      · simp only [h, if_true]; exact Nat.le_trans (Nat.le_of_lt h) (ih x)
      · simp only [h, if_false]; exact ih b

/-- The chosen operation is at least as complex as every operation of the request. -/
theorem procedureOf_max {α : Type} (c : α → Nat) (first : α) (rest : List α) (x : α) (hx : x = first ∨ x ∈ rest) :
    c x ≤ c (procedureOf c first rest) := by
  unfold procedureOf
  induction rest generalizing first with
  | nil => rcases hx with rfl | h <;> simp_all [mostComplex]
  | cons y ys ih =>
      simp only [mostComplex]
      rcases hx with rfl | h
      · by_cases hh : c x < c y
        · simp only [hh, if_true]; exact Nat.le_trans (Nat.le_of_lt hh) (mostComplex_ge_init c ys y)
        · simp only [hh, if_false]; exact mostComplex_ge_init c ys x
      · rcases List.mem_cons.mp h with rfl | h'
        · by_cases hh : c first < c x
          · simp only [hh, if_true]; exact mostComplex_ge_init c ys x
          · simp only [hh, if_false]
            exact Nat.le_trans (Nat.le_of_not_lt hh) (mostComplex_ge_init c ys first)
        · exact ih (if c first < c y then y else first) (Or.inr h')

/-- Source: DL 555/1999 [corpo] art. 9 n.ºs 7, 8 (vigor 1900-01-01). On request the applicant is told which entities must
issue an opinion, authorisation or approval, within 15 days; not when the request is rejected liminarily (article 11). -/
def entitiesInfoTimely (requested rejectedLiminarily : Bool) (days : Nat) : Bool :=
  !requested || rejectedLiminarily || decide (days ≤ 15)

/-- Source: DL 555/1999 [corpo] art. 9 n.º 10 (vigor 1900-01-01). The substitution of applicant, holder of the alvará,
author of the project, project coordinator, site director or fiscalisation director is requested to the president of the
câmara within 15 days of the substitution. -/
def substitutionRequestTimely (daysSinceSubstitution : Nat) : Bool := decide (daysSinceSubstitution ≤ 15)

/-- Source: DL 555/1999 [corpo] art. 9 n.º 11 (vigor 1900-01-01). The gestor do procedimento verifies that the holder's
habilitações fit the nature and estimated cost of the operation. -/
def qualificationsAdequate (habilitation : Nat) (neededForCost : Nat) : Bool := decide (neededForCost ≤ habilitation)

/-- The elements the portaria and the municipalities cannot require. -/
inductive Demand
  /-- a) Authentication, recognition or certification of signatures. -/
  | signatureCertification
  /-- b) Copies of documents held by the câmara (titles, registrations). -/
  | copyOfCameraDocument
  /-- c) Caderneta predial. -/
  | cadernetaPredial
  /-- d) Copies of permanent certificates (the number is enough). -/
  | permanentCertificateCopy
  /-- e) Resending a permanent certificate or its code because its validity expired, when it was valid at submission. -/
  | resendExpiredPermanentCertificate (validAtSubmission : Bool)
  /-- f) Resending any certificate, document or certificate because its validity expired, when valid at submission. -/
  | resendExpiredDocument (validAtSubmission : Bool)
  /-- g) Plano de segurança e saúde. -/
  | safetyAndHealthPlan
  /-- h) Relatório de segurança. -/
  | safetyReport
  /-- i) Digitalised livro de obra. -/
  | digitalSiteBook
  /-- j) Copies of citizen card, identity card or professional cards. -/
  | idCopies
  /-- l) Termo de responsabilidade that the execution conforms to the Regulamento Geral do Ruído. -/
  | noiseTermo

/-- Source: DL 555/1999 [corpo] art. 9 n.º 12 (vigor 1900-01-01). The portaria cannot list as instruction elements, nor the
municipalities require, the items a)–j) and l) (alínea k) is repealed); e) and f) only when the document was valid at
submission. -/
def Demand.prohibited : Demand → Bool
  | .resendExpiredPermanentCertificate v => v
  | .resendExpiredDocument v => v
  | _ => true

/-- Source: DL 555/1999 [corpo] art. 9 n.º 12 (vigor 1900-01-01). Alínea g): the safety and health plan may be asked to be
shown in the course of inspection, when applicable. -/
def safetyPlanShownOnInspection (applicable requestedAtInspection : Bool) : Bool := applicable && requestedAtInspection

/-! ## Article 12 — Publicidade do pedido -/

/-- Source: DL 555/1999 [corpo] art. 12 (vigor 2008-03-02). The request for a licence or the comunicação prévia is publicised
by a notice, in the model approved by portaria, placed on site, visible from the public road, "no prazo de 10 dias a contar
da apresentação do requerimento inicial ou comunicação". -/
def requestNoticeOk (daysSinceFiling : Nat) (inApprovedModel placedOnSite visibleFromRoad : Bool) : Bool :=
  decide (daysSinceFiling ≤ 10) && inApprovedModel && placedOnSite && visibleFromRoad

/-! ## Article 25 — Reapreciação do pedido -/

/-- The ground of the draft refusal. -/
inductive Ground | art24n2b | art24n5 | other
  deriving DecidableEq

/-- What the applicant undertakes at the audiência prévia. -/
structure Undertaking where
  madeAtPriorHearing : Bool
  /-- Commits to carry out the necessary works or bear the charges for their execution. -/
  worksOrCharges : Bool
  /-- Years for which the operating charges of the infrastructures are guaranteed. -/
  guaranteedYears : Nat

/-- Source: DL 555/1999 [corpo] art. 25 n.º 1 (vigor 1900-01-01). A draft refusal on the grounds of article 24 n.º 2 b) or
n.º 5 can become a grant if at the audiência prévia the applicant undertakes to carry out the works or bear their charges and
to guarantee the operating charges of the infrastructures "por um período mínimo de 10 anos". -/
def mayDeferDespiteRefusal (g : Ground) (u : Undertaking) : Bool :=
  (decide (g = .art24n2b) || decide (g = .art24n5)) && u.madeAtPriorHearing && u.worksOrCharges &&
    decide (10 ≤ u.guaranteedYears)

/-- Source: DL 555/1999 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Before paying the fees the applicant concludes the contract
with the câmara and posts an adequate caução; then the fees for infrastructures are reduced or waived as the municipal
regulation says. -/
def mayPayFees (contractConcluded cautionPosted : Bool) : Bool := contractConcluded && cautionPosted

/-- Source: DL 555/1999 [corpo] art. 25 n.ºs 4, 6 (vigor 1900-01-01). The grant under n.º 1 is valid when the caução and the
execution or maintenance of the works are expressly stated as conditions and the applicant's charges under the contract
are proportionate to the overload of the existing infrastructures. -/
def deferralValid (g : Ground) (u : Undertaking) (cautionAndWorksStatedAsCondition chargesProportionate : Bool) : Bool :=
  mayDeferDespiteRefusal g u && cautionAndWorksStatedAsCondition && chargesProportionate

/-! ## Article 27 — Alterações à licença -/

/-- An alteration of a licence. Areas in m², dwellings in number. -/
structure Alteration where
  /-- It concerns a loteamento licence. -/
  isLoteamento : Bool
  /-- The alteration only concerns the completion period or the amount of the caução (n.º 11). -/
  onlyDeadlineOrCaution : Bool
  /-- It meets n.º 8 or n.º 9 (`simpleDeliberation8`, `simpleDeliberation9`). -/
  bySimpleDeliberation : Bool
  /-- A municipal regulation requires public consultation. -/
  regulationRequiresConsultation : Bool
  /-- Area, dwellings and new population of the operation, population of the settlement (article 22 n.º 2). -/
  area : Nat
  fogos : Nat
  newPopulation : Nat
  settlementPopulation : Nat
  /-- Area of the lots whose holders oppose in writing, and total area of the lots. -/
  opposingArea : Nat
  totalLotArea : Nat

/-- Source: DL 555/1999 [corpo] art. 27 n.º 2 (vigor 2026-10-01). The alteration of a loteamento
licence is preceded by public consultation when a municipal regulation provides for it or when any
limit of article 22 n.º 2 is exceeded. Here for every alteration, those of n.ºs 8 and 9 included. -/
def Alteration.consultationRequiredAlways (a : Alteration) : Bool :=
  a.isLoteamento &&
    (a.regulationRequiresConsultation ||
      consMandatory a.area a.fogos a.newPopulation a.settlementPopulation)

/-- Source: DL 555/1999 [corpo] art. 27 n.ºs 2, 8, 9 (vigor 2026-10-01). The same, without the
alterations approved by simple deliberation, «com dispensa de quaisquer outras formalidades». -/
def Alteration.consultationRequired (a : Alteration) : Bool :=
  !a.bySimpleDeliberation && a.consultationRequiredAlways

/-- Source: DL 555/1999 [corpo] art. 27 n.º 3 (vigor 2026-10-01). The alteration of a loteamento licence cannot be approved if
holders of the majority of the area of the lots oppose in writing (not applicable to the alterations of n.º 11). -/
def Alteration.blockedByOpposition (a : Alteration) : Bool :=
  a.isLoteamento && !a.onlyDeadlineOrCaution && decide (a.totalLotArea < 2 * a.opposingArea)

/-- Source: DL 555/1999 [corpo] art. 27 n.º 3 (vigor 2026-10-01). The holders are notified to pronounce within 10 days. -/
def oppositionResponseTimely (days : Nat) : Bool := decide (days ≤ 10)

/-- Source: DL 555/1999 [corpo] art. 27 n.º 5 (vigor 2026-10-01). The consultation of external entities is dispensed if the
request conforms to the factual and legal premises of the opinions already issued. -/
def externalConsultationRequired (conformsToPremises : Bool) : Bool := !conformsToPremises

/-- Variation of `old` into `new` is at most `pct` per cent of `old`. -/
def varWithin (old new pct : Nat) : Bool :=
  decide ((if old ≤ new then new - old else old - new) * 100 ≤ pct * old)

/-- Source: DL 555/1999 [corpo] art. 27 n.º 8 (vigor 2026-10-01). Alterations of a loteamento licence, with or without change of the
number of lots, that vary the implantation areas, construction areas or number of dwellings by up to 3 % (each), respecting
the parameters or uses of the plan, are approved by simple deliberation of the câmara. Arguments are old and new values. -/
def simpleDeliberation8 (implantation construction fogos : Nat × Nat) (respectsPlan : Bool) : Bool :=
  varWithin implantation.1 implantation.2 3 && varWithin construction.1 construction.2 3 &&
    varWithin fogos.1 fogos.2 3 && respectsPlan

/-- Source: DL 555/1999 [corpo] art. 27 n.º 9 (vigor 2026-10-01). For controlled-cost housing, alterations that increase the
number of dwellings by up to 10 % per lot, without changing the gross construction area, the volumetry or the implantation
area, with compatible infrastructures and respecting plans and law, are approved by simple deliberation. Per lot: (old, new
dwellings). -/
def simpleDeliberation9 (controlledCost : Bool) (lots : List (Nat × Nat)) (grossAreaUnchanged volumetryUnchanged
    implantationUnchanged infrastructuresCompatible respectsPlansAndLaw : Bool) : Bool :=
  controlledCost && lots.all (fun l => decide (l.1 ≤ l.2) && varWithin l.1 l.2 10) && grossAreaUnchanged &&
    volumetryUnchanged && implantationUnchanged && infrastructuresCompatible && respectsPlansAndLaw

/-- Result of the deliberation of n.º 10. -/
inductive Decision | pending | tacitApproval | expressDecision
  deriving DecidableEq

/-- Source: DL 555/1999 [corpo] art. 27 n.º 10 (vigor 2026-10-01). The deliberation of n.ºs 8 and 9
is taken «no prazo de 30 dias, sob pena de deferimento tácito». `deliberation` is the day of the
period on which it was taken, if it was, and `elapsed` the day on which the result is asked. -/
def decision (deliberation : Option Nat) (elapsed : Nat) : Decision :=
  let inTime := match deliberation with
    | some d => decide (d ≤ 30) && decide (d ≤ elapsed)
    | none => false
  if inTime then .expressDecision else if 30 < elapsed then .tacitApproval else .pending

/-- A deliberation after the 30 days does not undo the tacit approval. -/
theorem late_deliberation_does_not_undo (d elapsed : Nat) (hd : 30 < d) (he : 30 < elapsed) :
    decision (some d) elapsed = .tacitApproval := by
  have h : ¬ d ≤ 30 := by omega
  simp [decision, h, he]

/-- Source: DL 555/1999 [corpo] art. 27 n.º 11 (vigor 2026-10-01). Alterations of the completion period or of the caução
are excepted from n.ºs 3 to 6 (opposition, procedure, consultation, documents). -/
def exceptedFromN3toN6 (a : Alteration) : Bool := a.onlyDeadlineOrCaution

/-- A change of one dwelling by simple deliberation under n.º 8 needs at least 34 dwellings. -/
theorem simple8_needs_34_fogos (impl constr : Nat × Nat) (old new : Nat) (hne : old ≠ new) (p : Bool)
    (h : simpleDeliberation8 impl constr (old, new) p = true) : 34 ≤ old := by
  simp [simpleDeliberation8, varWithin] at h
  obtain ⟨⟨⟨_, _⟩, h3⟩, _⟩ := h
  split at h3 <;> omega

/-- A lot gets one more dwelling by simple deliberation under n.º 9 only with 10 or more dwellings. -/
theorem simple9_needs_10_fogos (c : Bool) (old new : Nat) (rest : List (Nat × Nat)) (a b d e f : Bool)
    (hne : old ≠ new) (h : simpleDeliberation9 c ((old, new) :: rest) a b d e f = true) : 10 ≤ old := by
  simp [simpleDeliberation9, varWithin] at h
  obtain ⟨⟨⟨⟨⟨⟨_, ⟨h1, h2⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩ := h
  split at h2 <;> omega

/-! ## Article 34 — Âmbito da comunicação prévia -/

/-- Source: DL 555/1999 [corpo] art. 34 n.º 2 (vigor 2026-10-01). A correctly instructed communication allows the applicant to
carry out the operation after paying the fees and charges and communicating the start of works, with no permissive act. -/
def mayExecuteAfterCommunication (correctlyInstructed feesPaid startCommunicated : Bool) : Bool :=
  correctlyInstructed && feesPaid && startCommunicated

/-- Source: DL 555/1999 [corpo] art. 34 n.º 3 (vigor 2026-10-01). The payment may be self-assessed, and the deadline for it
cannot be less than 60 days from the submission of the communication. -/
def paymentDeadlineLawful (limitDays : Nat) : Bool := decide (60 ≤ limitDays)

/-- Source: DL 555/1999 [corpo] art. 34 n.º 5 (vigor 2026-10-01). Where external consultations are mandatory, the
communication may be made if they were already made in a prior information, a detail plan or a loteamento approval, or if
the applicant instructs it with consultations he promoted. -/
def communicationAllowed (consultationsMandatory doneEarlier promotedByApplicant : Bool) : Bool :=
  !consultationsMandatory || doneEarlier || promotedByApplicant

/-! ## Article 35 — Regime da comunicação prévia -/

/-- Source: DL 555/1999 [corpo] art. 35 n.º 8 (vigor 2026-10-01). In successive control the câmara must notify the ineptitude
of the communication when the legal and regulatory norms were not complied with, or the mandatory opinion of the external
entities was not obtained, or the communication does not conform with it. -/
def mustDeclareInept (normsNotComplied mandatoryOpinionMissing nonConformingOpinion : Bool) : Bool :=
  normsNotComplied || mandatoryOpinionMissing || nonConformingOpinion

/-- Source: DL 555/1999 [corpo] art. 35 n.º 9 (vigor 2026-10-01). The applicant may be notified, once only, to supply within 10
days a missing project or element or information; if he does not, the communication is considered inept. `daysToSupply` is
the time he took, `none` if he never did. -/
def ineptAfterNotice (daysToSupply : Option Nat) : Bool :=
  match daysToSupply with | none => true | some d => decide (10 < d)

/-- Latest of two dates. -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DL 555/1999 [corpo] art. 35 n.º 10 (vigor 2026-10-01). The successive control lapses one year from payment of the fees,
or on the date the building starts to be used if that is later. -/
def lapseDate (payment useStart : Date) : Date := maxDate (addMonths payment 12) useStart

/-- Alternative reading of n.º 10: the year runs from the later of the two dates. -/
def lapseDateAlt (payment useStart : Date) : Date := addMonths (maxDate payment useStart) 12

theorem lapse_readings_differ :
    lapseDate ⟨2025, 1, 10⟩ ⟨2025, 6, 1⟩ = ⟨2026, 1, 10⟩ ∧ lapseDateAlt ⟨2025, 1, 10⟩ ⟨2025, 6, 1⟩ = ⟨2026, 6, 1⟩ := by
  decide

/-- If use starts before payment the two readings agree: both end on the anniversary of the payment. -/
theorem lapse_agree_early (payment useStart : Date) (h : useStart < payment) :
    lapseDateAlt payment useStart = addMonths payment 12 := by
  have : ¬ payment ≤ useStart := by
    intro h2
    have h1 : useStart.key < payment.key := h
    have h3 : payment.key ≤ useStart.key := h2
    omega
  simp [lapseDateAlt, maxDate, this]

/-- Source: DL 555/1999 [corpo] art. 35 n.º 11 (vigor 2026-10-01). After the lapse, the administrative inspection of the
conformity of the work with the projects remains possible at any time. -/
def inspectionAllowed (_controlLapsed : Bool) : Bool := true

/-! ## Article 40-A — Acompanhamento policial -/

/-- Source: DL 555/1999 [corpo] art. 40-A n.º 1 (vigor 2026-10-01). Police accompaniment may be required only when it is indispensable
for traffic management or the safety of persons and goods in cases of closure of the public road (unless special
legislation provides otherwise). -/
def policeEscortMayBeRequired (roadClosed indispensable specialLawRequires : Bool) : Bool :=
  specialLawRequires || (roadClosed && indispensable)

/-- Source: DL 555/1999 [corpo] art. 40-A n.ºs 2, 3 (vigor 2026-10-01). The closure is communicated at least 10 days in advance
(or the different period of special legislation); the municipal service replies on the need within 5 days. -/
def closureNoticeOk (daysBefore : Nat) (specialLawDays : Option Nat) : Bool :=
  match specialLawDays with | none => decide (10 ≤ daysBefore) | some n => decide (n ≤ daysBefore)

/-- Source: DL 555/1999 [corpo] art. 40-A n.º 2 (vigor 2026-10-01). The reply is due within 5 days of the communication. -/
def replyTimely (daysSinceNotice : Nat) : Bool := decide (daysSinceNotice ≤ 5)

/-- With the general 10-day notice, a timely reply reaches the applicant at least 5 days before the closure. -/
theorem reply_at_least_5_days_before (before sinceNotice : Nat) (h1 : closureNoticeOk before none = true)
    (h2 : replyTimely sinceNotice = true) : sinceNotice + 5 ≤ before := by
  simp [closureNoticeOk, replyTimely] at h1 h2; omega

/-! ## Article 43 — Áreas para espaços verdes e de utilização coletiva, infraestruturas, equipamentos e habitação -/

/-- The kinds of area of n.º 1. -/
inductive AreaKind | green | roads | equipment | housing
  deriving DecidableEq

/-- Source: DL 555/1999 [corpo] art. 43 n.º 5 (vigor 1900-01-01). A lot or parcel is "destinada a habitação de custos controlados
ou arrendamento acessível" when at least 700/1000 of its construction area is so assigned. -/
def affordableLot (affordableGfa totalGfa : Nat) : Bool := decide (700 * totalGfa ≤ 1000 * affordableGfa) && decide (0 < totalGfa)

/-- A lot or parcel: area, construction area, construction area assigned to affordable housing. -/
structure Lot where
  area : Nat
  gfa : Nat
  affordableGfa : Nat

/-- Source: DL 555/1999 [corpo] art. 43 n.º 5 (vigor 1900-01-01). The housing area counted for the parameter is the area of the
lots that qualify. -/
def housingArea (lots : List Lot) : Nat :=
  (lots.filter (fun l => affordableLot l.affordableGfa l.gfa)).foldl (fun acc l => acc + l.area) 0

/-- Source: DL 555/1999 [corpo] art. 43 n.ºs 2, 3 (vigor 1900-01-01). The loteamento respects the parameters of the plan for each
kind of area counting both the private parcels and those ceded to the câmara. -/
def respectsParameters (required privateArea cededArea : AreaKind → Nat) : Bool :=
  [AreaKind.green, .roads, .equipment, .housing].all (fun k => decide (required k ≤ privateArea k + cededArea k))

theorem affordable_boundary : affordableLot 700 1000 = true ∧ affordableLot 699 1000 = false := by decide

theorem parameters_mono_ceded (req p c c' : AreaKind → Nat) (h : ∀ k, c k ≤ c' k)
    (hr : respectsParameters req p c = true) : respectsParameters req p c' = true := by
  simp only [respectsParameters, List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq] at hr ⊢
  obtain ⟨h1, h2, h3, h4⟩ := hr
  have := h .green; have := h .roads; have := h .equipment; have := h .housing
  exact ⟨by omega, by omega, by omega, by omega⟩

/-! ## Article 44 — Cedências -/

/-- The situations of n.º 5. -/
structure NoCessionFacts where
  /-- The property is already served by the infrastructures. -/
  servedByInfrastructure : Bool
  /-- The location of public equipment or green space on the property is not justified. -/
  locationNotJustified : Bool
  /-- There are no parcels for affordable housing that meet the admissibility requirements of n.º 4. -/
  noAdmissibleHousingParcels : Bool
  /-- The cases of article 43 n.º 4 (private green spaces, infrastructures and equipment). -/
  privateCommonParts : Bool

/-- Source: DL 555/1999 [corpo] art. 44 n.º 5 (vigor 1900-01-01). Literal reading: if any of the situations occurs, there is no
cession "para esses fins" (every purpose of n.º 1), and the owner pays a compensation. -/
def noCessionLiteral (f : NoCessionFacts) : Bool :=
  f.servedByInfrastructure || f.locationNotJustified || f.noAdmissibleHousingParcels || f.privateCommonParts

/-- Source: DL 555/1999 [corpo] art. 44 n.º 5 (vigor 1900-01-01). Purpose-by-purpose reading: the
service by the infrastructures of article 2 h) frees the roads and the green spaces, which it names;
the lack of justification, the green spaces and equipment; the lack of admissible parcels, the
affordable housing; private common parts, the green spaces, infrastructures and equipment. -/
def noCessionNarrow (f : NoCessionFacts) : AreaKind → Bool
  | .green => f.servedByInfrastructure || f.locationNotJustified || f.privateCommonParts
  | .roads => f.servedByInfrastructure || f.privateCommonParts
  | .equipment => f.locationNotJustified || f.privateCommonParts
  | .housing => f.noAdmissibleHousingParcels

/-- Source: DL 555/1999 [corpo] art. 44 n.º 5, art. 43 n.º 5 (vigor 1900-01-01). The owner is bound
to pay a compensation, in cash or in kind, for each purpose for which a cession is not made for
these reasons (narrow reading). For the housing, n.º 5 is not applicable «caso seja cumprido o
respetivo parâmetro de dimensionamento» (`housingParameterMet`), so nothing is due. -/
def compensationOwed (f : NoCessionFacts) (housingParameterMet : Bool) (k : AreaKind) : Bool :=
  noCessionNarrow f k && !(decide (k = .housing) && housingParameterMet)

/-- The compensation for the lack of housing parcels is due only if the parameter of the plan is
missed; for the other purposes that parameter does not count. -/
theorem housing_compensation_needs_missed_parameter (f : NoCessionFacts) (met : Bool) :
    (compensationOwed f met .housing = true ↔ f.noAdmissibleHousingParcels = true ∧ met = false) ∧
    ∀ k, k ≠ .housing → compensationOwed f met k = noCessionNarrow f k := by
  constructor
  · simp [compensationOwed, noCessionNarrow]
  · intro k hk
    simp [compensationOwed, hk]

theorem narrow_implies_literal (f : NoCessionFacts) (k : AreaKind) :
    noCessionNarrow f k = true → noCessionLiteral f = true := by
  obtain ⟨a, b, c, d⟩ := f
  cases k <;> cases a <;> cases b <;> cases c <;> cases d <;> simp [noCessionNarrow, noCessionLiteral]

/-- A property already served by infrastructures is freed from housing cession on the literal reading only. -/
theorem no_cession_readings_differ :
    ∃ f : NoCessionFacts, noCessionLiteral f = true ∧ noCessionNarrow f .housing = false :=
  ⟨⟨true, false, false, false⟩, rfl, rfl⟩

/-- The kind of title of the operation. -/
inductive TitleKind
  /-- Licence granted expressly. -/
  | expressLicence
  /-- Tacit grant of the licence. -/
  | tacitLicence
  /-- Comunicação prévia. -/
  | communication
  /-- Comunicação prévia com prazo. -/
  | communicationWithDeadline
  /-- Exempt operation. -/
  | exempt
  deriving DecidableEq

/-- Source: DL 555/1999 [corpo] art. 44 n.º 3 (vigor 1900-01-01). The ceded parcels join the municipal domain on payment of the fees
after an express grant; in the other cases the cession is formalised by deed within 20 days after the tacit grant, the receipt
of the communication or the end of the period of article 64, or, for exempt operations, before the information on the start
of works. `event` is the day of that event (grant, receipt, end of period or the information) and `deedDay` the day of the deed. -/
def cessionFormalisedInTime (t : TitleKind) (event deedDay : Nat) : Bool :=
  match t with
  | .expressLicence => true
  | .tacitLicence | .communication | .communicationWithDeadline =>
      decide (event ≤ deedDay) && decide (deedDay ≤ event + 20)
  | .exempt => decide (deedDay < event)

/-- Source: DL 555/1999 [corpo] art. 44 n.º 2 (vigor 1900-01-01). The ceded areas are marked on the plan delivered with the
request, the communication, the request for opinion, or, for exempt operations, with the information on the start of works. -/
def cessionAreasMarked (markedOnPlan : Bool) : Bool := markedOnPlan

/-- Source: DL 555/1999 [corpo] art. 44 n.º 6 (vigor 1900-01-01). An operation that a municipal regulation classifies as of
relevant impact is subject to the same cessions and compensations as a loteamento. -/
def subjectToCessions (isLoteamento relevantImpactByRegulation : Bool) : Bool := isLoteamento || relevantImpactByRegulation

/-- Source: DL 555/1999 [corpo] art. 44 n.º 8 (vigor 1900-01-01). Unless a plan expressly provides otherwise, the edificability of
the parcels ceded for affordable housing does not prejudice that of the operation that originated the cession. -/
def originEdificabilityMayBePrejudiced (planExpresslyProvidesOtherwise : Bool) : Bool := planExpresslyProvidesOtherwise

/-- The two domains of the municipality of n.º 3. -/
inductive MunicipalDomain | publicDomain | privateDomain
  deriving DecidableEq

/-- Source: DL 555/1999 [corpo] art. 44 n.ºs 3, 4 (vigor 1900-01-01). All the ceded parcels join the
domain of the municipality. The câmara defines which go to the public and which to the private
domain (`assigned`), but those for affordable housing go to the private domain by law. -/
def cededDomain (assigned : AreaKind → MunicipalDomain) : AreaKind → MunicipalDomain
  | .housing => .privateDomain
  | k => assigned k

end Law.Acts.DL_555_1999.P001
