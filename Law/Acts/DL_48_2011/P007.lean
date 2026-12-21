import Law.Common

/-!
# DL 48/2011 («Licenciamento zero»): occupation of public space, fees, sanctions, furniture rules (anexo IV),
# opening hours (anexo V)

## Articles formalized
* Decreto: 12 (mera comunicação prévia vs autorização, content of the communication and of the request, 60-day update
  duty, dispensation of other permits, removal for public interest), 15 (20-day decision, tacit approval), 18 (fees
  published by the municipality, no fee if not published, automatic liquidation and its 5-day exceptions),
  28 (coima frames a)–e), 10-day cure, negligence), 30 (accessory sanctions, 2-year cap).
* Anexo IV: 5 (toldo/sanefa), 6 (esplanada aberta), 8 (estrados), 9 (guarda-vento), 10 (vitrina), 11 (expositor),
  12 (arca/máquina de gelados), 13 (brinquedo mecânico), 16 (suporte publicitário), 18 (sound advertising),
  19 (chapas, placas, tabuletas), 20 (bandeirolas), 22 (luminous advertisements).
* Anexo V: 1 (opening hours), 4 (120-day duty of municipalities, transitional regime), 5 (coimas, closure 3 months–2 years).

## Modelling choices and readings
* Lengths are whole centimetres (`Nat`); every measure in these articles is a whole number of cm. Times of day are
  minutes after midnight (0..1439). Slopes are in per mille. Money in cents (`Law.Common`).
* Day periods are nominal (last day = trigger + n, `Date.addDays`); the general counting rules (working days, CPA) are
  not applied. Municipal criteria (art. 11, «sem prejuízo dos critérios definidos pelo município») and the general
  principles of anexo IV art. 2 are a single `Bool` input wherever the text reserves them.
* Facts left to judgment («adequados à estética», «tanto quanto possível», «gravidade da infracção e culpa»,
  «interesse público devidamente fundamentado») are named `Bool` inputs.
* Decreto 12 n.º 1 e): i) and ii) are alternatives («ou»).
* Decreto 28 d) vs e): «não atualização» is the update never made (evaluated at a given date after the 60 days);
  «cumprimento fora do prazo» is an update made after day 60 (`updateStatus`).
* Anexo IV 8 n.º 4, «não podem exceder a cota máxima da soleira … ou 0,25 m»: main reading is that neither limit may
  be exceeded (min); the alternative (either limit suffices, max) is kept and `estrado_leituras` gives the cases where
  they differ (soleira ≠ 25 cm).
* Anexo IV 9 n.º 2 e): the 0,05 m gap and the absence of «ressaltos superiores a 0,02 m» are both required.
* Anexo IV 22 n.º 1 c) is a special case of b) for advertisements whose projection is at most 0,15 m.
* Anexo V 1 n.º 5 exempts only from the limits of n.ºs 1 and 2. A convenience store is read as a shop under n.º 1 whose
  closing is extended by n.º 3, so it is exempt in a station; clubs etc. (n.º 4) are never exempt. Opening at 6 h
  (n.º 1) is read as applying to all categories; n.ºs 2–4 only extend the closing time.
* Anexo V 4: «presente diploma» is the act republished as anexo V; its date of entry into force is a parameter. The
  rule is transitional and probably spent, but its dates are not in the batch text, so it is encoded, not triaged.
* Anexo V 5 n.º 2 a) points to «artigo 4.º-A», which is not in this batch; the offence is taken as stated.

## Findings
* Anexo IV 5 n.º 1 a)/b) give the clearance for a toldo on a footway «de largura superior a 2 m»
  (0,80 m) and «inferior a 2 m» (0,40 m); a footway of exactly 2 m has no clearance rule
  (`toldo_lacuna_2m`). Anexo IV 16 n.º 1 a)/b) repeat the pattern at 1,20 m for advertising supports
  (`suporte_lacuna_120`); n.º 2 only covers ≤ 1 m. Both words leave out the exact width, and the
  annex says «igual ou superior» when it means to include it (e.g. 11 n.º 2). The annex applies only
  where the municipality neither sets its own criteria nor forbids the use (decreto 11 n.º 4).

## Notes (not findings)
* Decreto 12 n.ºs 5 and 3: the request for authorisation needs a)–e) of n.º 3 but not the f) declaration, so the false
  declaration offence of 28 n.º 1 a) cannot arise on that route; consistent with the design, not an error.
* Guarda-vento dimensions stack exactly to its height cap: 0,05 + 0,60 + 1,35 = 2 m.
* Decreto 12 n.º 6, 28 n.º 1 f) and n.º 3, anexo V 1 n.ºs 6–7, 5 n.ºs 1 and 3 are revoked.

## Left out
Mere duties of conservation and cleaning (anexo IV 5 n.º 3, 6 n.º 2: 3 m strip is encoded only as a number), the form of
estrados (8 n.º 2, «preferencialmente»), competence rules (28 n.º 4, anexo V 5 n.ºs 4–5) beyond naming them.
-/

namespace Law.Acts.DL_48_2011.P007

open Law

/-! ## Decreto art. 12 — mera comunicação prévia vs autorização -/

/-- Kinds of urban furniture named in decreto art. 12 n.º 1. -/
inductive Furniture
  | toldo | floreira | vitrina | expositor | arca | brinquedo | contentor
  | esplanada | guardaVento | estrado | suporte
  deriving DecidableEq, Repr

/-- Facts about the placement of a piece of furniture relevant to decreto art. 12 n.º 1. Lengths in cm. -/
structure Placement where
  atFacade : Bool               -- «junto à fachada do estabelecimento»
  contiguousToFacade : Bool     -- «em área contígua à fachada»
  transversalCm : Nat           -- transversal occupation / width of the item
  facadeWidthCm : Nat
  nextToEsplanada : Bool
  perpendicularToFacade : Bool
  advanceCm : Nat
  esplanadaAdvanceCm : Nat
  supportsEsplanada : Bool
  withinEsplanadaSize : Bool    -- «não exceder a sua dimensão»
  messageOnFacadeOrListedFurniture : Bool
  deriving Repr

/-- Source: DL 48/2011 [decreto] art. 12 n.º 1 (vigor 2015-03-01). The limits under which the declaration of
art. 10 n.º 1 follows the mera comunicação prévia regime, per kind of furniture. -/
def withinArt12Limits : Furniture → Placement → Bool
  | .toldo, p | .floreira, p | .vitrina, p | .expositor, p | .arca, p | .brinquedo, p | .contentor, p =>
      p.atFacade
  | .esplanada, p => p.contiguousToFacade && decide (p.transversalCm ≤ p.facadeWidthCm)
  | .guardaVento, p =>
      p.nextToEsplanada && p.perpendicularToFacade && decide (p.advanceCm ≤ p.esplanadaAdvanceCm)
  | .estrado, p => p.supportsEsplanada && p.withinEsplanadaSize
  | .suporte, p =>
      (p.contiguousToFacade && decide (p.transversalCm ≤ p.facadeWidthCm)) || p.messageOnFacadeOrListedFurniture

inductive Regime | meraComunicacaoPrevia | autorizacao
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [decreto] art. 12 n.º 4 (vigor 2015-03-01). Outside the n.º 1 limits the occupation needs
authorisation; within them, mera comunicação prévia (n.º 1). Municipal criteria (art. 11) apply in both. -/
def regime (f : Furniture) (p : Placement) : Regime :=
  if withinArt12Limits f p then .meraComunicacaoPrevia else .autorizacao

/-- Content elements of n.º 3 a)–f). -/
structure ComunicacaoContent where
  titularIdNif : Bool      -- a)
  sedeAddress : Bool       -- b)
  establishmentAddressName : Bool -- c)
  purpose : Bool           -- d)
  furnitureFeatures : Bool -- e)
  complianceDeclaration : Bool -- f)
  portariaElements : Bool  -- other elements required by portaria
  deriving Repr

/-- Source: DL 48/2011 [decreto] art. 12 n.º 3 (vigor 2015-03-01). The mera comunicação prévia contains a)–f) and
the elements of the portaria. -/
def comunicacaoComplete (c : ComunicacaoContent) : Bool :=
  c.titularIdNif && c.sedeAddress && c.establishmentAddressName && c.purpose && c.furnitureFeatures
    && c.complianceDeclaration && c.portariaElements

/-- Source: DL 48/2011 [decreto] art. 12 n.º 5 (vigor 2015-03-01). The authorisation request: filed at the «Balcão
do empreendedor», with n.º 3 a)–e) (not f), fees paid, the non-compliant equipment identified and justified. -/
def pedidoAutorizacaoComplete (c : ComunicacaoContent) (viaBalcao feesPaid equipmentIdentified justified : Bool) :
    Bool :=
  viaBalcao && c.titularIdNif && c.sedeAddress && c.establishmentAddressName && c.purpose && c.furnitureFeatures
    && c.portariaElements && feesPaid && equipmentIdentified && justified

/-- Source: DL 48/2011 [decreto] art. 12 n.º 2 (vigor 2015-03-01). Under mera comunicação prévia the interested
party may occupy the space immediately after paying the fees due. -/
def mayOccupyImmediately (communicated : Bool) (feesDue feesPaid : Bool) : Bool :=
  communicated && (!feesDue || feesPaid)

/-- Source: DL 48/2011 [decreto] art. 12 n.º 8 (vigor 2015-03-01). A mera comunicação prévia under art. 10 dispenses
any other permissive act (authorisation, concession) for the occupation, subject to the municipal criteria. -/
def otherPermitsNeeded (meraComunicacaoDone municipalCriteriaMet : Bool) : Bool :=
  !(meraComunicacaoDone && municipalCriteriaMet)

/-- Source: DL 48/2011 [decreto] art. 12 n.º 9 (vigor 2015-03-01). The municipality may order removal, even of
authorised furniture, on duly reasoned public-interest grounds. -/
def removalMayBeOrdered (publicInterestReasoned : Bool) : Bool := publicInterestReasoned

/-- Status of the duty to update the data. -/
inductive UpdateStatus | onTime | late | pending | notUpdated
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [decreto] art. 12 n.º 7 (vigor 2015-03-01). The data must be updated via the «Balcão» within
at most 60 days after any change. `asOf` is the date of assessment. -/
def updateStatus (change : Date) (updated : Option Date) (asOf : Date) : UpdateStatus :=
  match updated with
  | some u => if u ≤ change.addDays 60 then .onTime else .late
  | none => if asOf ≤ change.addDays 60 then .pending else .notUpdated

/-! ## Decreto art. 15 — decision on the authorisation request -/

inductive Decision | deferido | indeferido | tacitamenteDeferido | pendente
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [decreto] art. 15 n.º 1 (vigor 2015-03-01). The câmara decides within 20 days of receipt; a
refusal must list the non-conformities. Source: DL 48/2011 [decreto] art. 15 n.º 2 (vigor 2015-03-01). Silence
within the period is tacit approval. `decision` is the express decision (true = deferimento) with its date. -/
def outcome15 (receipt : Date) (decision : Option (Bool × Date)) (asOf : Date) : Decision :=
  let deadline := receipt.addDays 20
  match decision with
  | some (ok, d) =>
      if d ≤ deadline then (if ok then .deferido else .indeferido) else .tacitamenteDeferido
  | none => if asOf ≤ deadline then .pendente else .tacitamenteDeferido

/-- Source: DL 48/2011 [decreto] art. 15 n.º 1 (vigor 2015-03-01). A refusal is valid only if it identifies the
non-conformities whose compliance is not dispensed. -/
def refusalWellFormed (listsNonConformities : Bool) : Bool := listsNonConformities

/-! ## Decreto art. 18 — fees -/

/-- Source: DL 48/2011 [decreto] art. 18 n.º 3 (vigor 1900-01-01). No fee is due if the municipality has not
entered the fees (or their formula) in the «Balcão do empreendedor» (n.º 1). -/
def feeDue (municipalityPublished : Bool) : Bool := municipalityPublished

inductive FeeKind | urbanistica | espacoPublicoNaoAutomatica | outra
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Liquidation is automatic, except for urbanistic
fees and public-space fees not automatically computed, for which the municipality may provide the payment elements
within 5 days of the communication or request. Returns `none` for automatic liquidation, else the last day. -/
def paymentElementsDeadline (k : FeeKind) (communication : Date) : Option Date :=
  match k with
  | .outra => none
  | _ => some (communication.addDays 5)

/-- Decreto 12 n.º 2 with 18 n.º 3: where the municipality has not published its fees, a mere communication alone
allows immediate occupation. -/
theorem occupation_without_published_fees (feesPaid : Bool) :
    mayOccupyImmediately true (feeDue false) feesPaid = true := by
  cases feesPaid <;> rfl

/-! ## Decreto art. 28 — coimas -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- The offences of art. 28 n.º 1 a)–e). -/
inductive Offence28
  | falsaDeclaracao      -- a)
  | semComunicacao       -- b)
  | elementoEmFalta      -- c)
  | naoAtualizacao       -- d)
  | atualizacaoTardia    -- e)
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [decreto] art. 28 n.º 1 (vigor 2015-03-01). Coima frames a)–e), natural / legal person. -/
def frame28 : Offence28 → Person → Frame
  | .falsaDeclaracao, .singular => ⟨100000, 700000⟩
  | .falsaDeclaracao, .coletiva => ⟨300000, 2500000⟩
  | .semComunicacao, .singular => ⟨70000, 500000⟩
  | .semComunicacao, .coletiva => ⟨200000, 1500000⟩
  | .elementoEmFalta, .singular => ⟨40000, 200000⟩
  | .elementoEmFalta, .coletiva => ⟨100000, 500000⟩
  | .naoAtualizacao, .singular => ⟨30000, 150000⟩
  | .naoAtualizacao, .coletiva => ⟨80000, 400000⟩
  | .atualizacaoTardia, .singular => ⟨10000, 50000⟩
  | .atualizacaoTardia, .coletiva => ⟨40000, 200000⟩

/-- Source: DL 48/2011 [decreto] art. 28 n.º 2 (vigor 2015-03-01). Negligence is always punishable (general terms). -/
def negligencePunishable : Bool := true

/-- Source: DL 48/2011 [decreto] art. 28 n.º 1 c) (vigor 2015-03-01). A missing essential element of the
communication is an offence only if not supplied within 10 days of the electronic notification. -/
def missingElementOffence (notified : Date) (supplied : Option Date) (asOf : Date) : Bool :=
  match supplied with
  | some s => decide (notified.addDays 10 < s)
  | none => decide (notified.addDays 10 < asOf)

/-- Source: DL 48/2011 [decreto] art. 28 n.º 1 d) (vigor 2015-03-01). Links the update duty of art. 12 n.º 7 to
offences d) (never updated) and e) (late update). -/
def updateOffence : UpdateStatus → Option Offence28
  | .onTime | .pending => none
  | .late => some .atualizacaoTardia
  | .notUpdated => some .naoAtualizacao

/-- The frames of art. 28 n.º 1 are strictly graded a) > b) > c) > d) > e), at both ends, for both kinds of
person; late update is always punished less than no update. -/
theorem frames28_graded : ∀ p : Person,
    let f := fun o => frame28 o p
    (f .semComunicacao).max < (f .falsaDeclaracao).max ∧ (f .elementoEmFalta).max < (f .semComunicacao).max ∧
    (f .naoAtualizacao).max < (f .elementoEmFalta).max ∧ (f .atualizacaoTardia).max < (f .naoAtualizacao).max ∧
    (f .semComunicacao).min < (f .falsaDeclaracao).min ∧ (f .elementoEmFalta).min < (f .semComunicacao).min ∧
    (f .naoAtualizacao).min < (f .elementoEmFalta).min ∧ (f .atualizacaoTardia).min < (f .naoAtualizacao).min := by
  intro p; cases p <;> decide

/-! ## Decreto art. 30 — accessory sanctions -/

inductive Accessory | interdicaoAtividade | encerramento
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Conditions for each accessory sanction, on top
of a coima and of a judgment on gravity and fault. Source: DL 48/2011 [decreto] art. 30 n.º 2 (vigor 1900-01-01).
Duration at most two years (24 months). -/
def accessoryAllowed (s : Accessory) (gravityFaultJustify flagrantAbuseOrManifestViolation
    committedBecauseOfOperation : Bool) (months : Nat) : Bool :=
  gravityFaultJustify && decide (months ≤ 24) &&
    match s with
    | .interdicaoAtividade => flagrantAbuseOrManifestViolation
    | .encerramento => committedBecauseOfOperation

/-! ## Anexo IV — installation conditions -/

/-- Source: DL 48/2011 [anexo4] art. 5 n.º 1 a) (vigor 1900-01-01). Minimum free space (cm) from the outer edge of
the footway for a toldo: 80 cm on footways wider than 2 m, 40 cm on narrower ones (b); none stated at exactly 2 m. -/
def toldoClearance (footwayCm : Nat) : Option Nat :=
  if footwayCm > 200 then some 80 else if footwayCm < 200 then some 40 else none

structure Toldo where
  footwayCm : Nat
  freeSpaceCm : Nat
  heightCm : Nat               -- distance from the ground
  belowCeilingOfShop : Bool
  advanceCm : Nat
  withinLateralLimits : Bool
  sanefaLowerEdgeCm : Nat
  overlapsArchitecturalElements : Bool
  usedToHangObjects : Bool
  deriving Repr

/-- Source: DL 48/2011 [anexo4] art. 5 n.º 1 (vigor 1900-01-01). Conditions a)–g) for a toldo and sanefa;
n.º 2 forbids hanging objects. At a 2 m footway the clearance condition has no content (taken as met). -/
def toldoOk (t : Toldo) : Bool :=
  (match toldoClearance t.footwayCm with | some c => decide (c ≤ t.freeSpaceCm) | none => true)
    && decide (250 ≤ t.heightCm) && t.belowCeilingOfShop && decide (t.advanceCm ≤ 300) && t.withinLateralLimits
    && decide (250 ≤ t.sanefaLowerEdgeCm) && !t.overlapsArchitecturalElements && !t.usedToHangObjects

/-- Finding: no clearance rule for a toldo on a footway of exactly 2 m; every other width has one. -/
theorem toldo_lacuna_2m : toldoClearance 200 = none ∧ ∀ w, w ≠ 200 → (toldoClearance w).isSome := by
  refine ⟨rfl, fun w h => ?_⟩
  unfold toldoClearance
  by_cases h1 : w > 200
  · simp [h1]
  · have h2 : w < 200 := by omega
    simp [h1, h2]

structure Esplanada where
  contiguous : Bool
  transversalCm : Nat
  facadeWidthCm : Nat
  doorFreeCm : Nat
  altersSurface : Bool
  estradoUnderArt8 : Bool
  occupiedCm : Nat          -- width of footway occupied
  footwayCm : Nat
  corridorCm : Nat          -- pedestrian corridor, measured as f) i)/ii) prescribe
  deriving Repr

/-- Source: DL 48/2011 [anexo4] art. 6 n.º 1 (vigor 1900-01-01). Conditions a)–f) for an open esplanada:
contiguous, within façade width, 0,90 m at the door, surface unaltered (save estrados, art. 8), at most 50 % of the
footway, pedestrian corridor of at least 2 m. -/
def esplanadaOk (e : Esplanada) : Bool :=
  e.contiguous && decide (e.transversalCm ≤ e.facadeWidthCm) && decide (90 ≤ e.doorFreeCm)
    && (!e.altersSurface || e.estradoUnderArt8) && decide (2 * e.occupiedCm ≤ e.footwayCm)
    && decide (200 ≤ e.corridorCm)

/-- Source: DL 48/2011 [anexo4] art. 6 n.º 2 (vigor 1900-01-01). The operator is responsible for cleaning the
occupied part and the adjoining 3 m strip (cm). -/
def cleaningStripCm : Nat := 300

/-- On a footway without caldeiras (corridor measured from the outer edge, so occupation + corridor ≤ footway), an
esplanada complying with anexo IV art. 6 needs a footway of at least 2 m plus what it occupies, and the 2 m corridor
is the binding limit whenever the footway is narrower than 4 m. -/
theorem esplanada_footway (e : Esplanada) (hgeo : e.occupiedCm + e.corridorCm ≤ e.footwayCm)
    (h : esplanadaOk e = true) : 200 + e.occupiedCm ≤ e.footwayCm ∧ (e.footwayCm < 400 → 2 * e.occupiedCm < e.footwayCm) := by
  simp [esplanadaOk] at h
  omega

/-- An esplanada meeting anexo IV 6 n.º 1 a) and b) is within the decreto 12 n.º 1 b) limits. -/
theorem esplanada_anexo_implies_comunicacao (e : Esplanada) (p : Placement)
    (h : esplanadaOk e = true) (hc : p.contiguousToFacade = e.contiguous) (ht : p.transversalCm = e.transversalCm)
    (hw : p.facadeWidthCm = e.facadeWidthCm) : regime .esplanada p = .meraComunicacaoPrevia := by
  simp [esplanadaOk] at h
  simp [regime, withinArt12Limits, hc, ht, hw, h]

/-- Source: DL 48/2011 [anexo4] art. 8 n.º 1 (vigor 1900-01-01). Estrados are allowed only as support to an
esplanada whose pavement slope exceeds 5 % (slope in per mille). -/
def estradoAllowed (supportsEsplanada : Bool) (slopePermille : Nat) : Bool :=
  supportsEsplanada && decide (slopePermille > 50)

/-- Source: DL 48/2011 [anexo4] art. 8 n.º 4 (vigor 1900-01-01). Height cap: main reading, neither the door sill
level nor 0,25 m may be exceeded. -/
def estradoHeightOk (heightCm sillCm : Nat) : Bool := decide (heightCm ≤ sillCm) && decide (heightCm ≤ 25)

/-- Source: DL 48/2011 [anexo4] art. 8 n.º 4 (vigor 1900-01-01). Alternative reading: either limit suffices. -/
def estradoHeightOkAlt (heightCm sillCm : Nat) : Bool := decide (heightCm ≤ sillCm) || decide (heightCm ≤ 25)

/-- Source: DL 48/2011 [anexo4] art. 8 n.º 2 (vigor 1900-01-01). Estrados must be removable; n.º 3 and n.º 5
require accessibility and pedestrian safety (judgment inputs); n.º 1 and n.º 4 as above. -/
def estradoOk (supportsEsplanada : Bool) (slopePermille heightCm sillCm : Nat)
    (removable accessible pedestrianSafety : Bool) : Bool :=
  estradoAllowed supportsEsplanada slopePermille && removable && accessible && pedestrianSafety
    && estradoHeightOk heightCm sillCm

/-- The two readings of anexo IV 8 n.º 4 differ exactly when the height lies between the sill and 25 cm. -/
theorem estrado_leituras (h s : Nat) :
    estradoHeightOk h s ≠ estradoHeightOkAlt h s ↔ (s < h ∧ h ≤ 25) ∨ (25 < h ∧ h ≤ s) := by
  unfold estradoHeightOk estradoHeightOkAlt
  by_cases a : h ≤ s <;> by_cases b : h ≤ 25 <;> simp [a, b] <;> omega

structure GuardaVento where
  removable : Bool
  onlyDuringOpeningHours : Bool
  nextToEsplanada : Bool
  perpendicular : Bool
  noHarmToVisibilitySafetyTrees : Bool
  heightCm : Nat
  advanceCm : Nat
  esplanadaAdvanceCm : Nat
  gapToPavementCm : Nat
  maxBumpCm : Nat
  glassUnbreakableClear : Bool
  glassHeightCm : Nat
  glassWidthCm : Nat
  opaqueCm : Nat          -- height of opaque part (0 if none)
  distToShopsCm : Nat
  distToFurnitureCm : Nat
  deriving Repr

/-- Source: DL 48/2011 [anexo4] art. 9 n.º 2 (vigor 1900-01-01). Conditions for a guarda-vento: removable and only
during opening hours (n.º 1); a)–g) of n.º 2; distances of n.º 3 (0,80 m to shops, 2 m to other furniture). -/
def guardaVentoOk (g : GuardaVento) : Bool :=
  g.removable && g.onlyDuringOpeningHours && g.nextToEsplanada && g.perpendicular && g.noHarmToVisibilitySafetyTrees
    && decide (g.heightCm ≤ 200) && decide (g.advanceCm ≤ 350) && decide (g.advanceCm ≤ g.esplanadaAdvanceCm)
    && decide (5 ≤ g.gapToPavementCm) && decide (g.maxBumpCm ≤ 2) && g.glassUnbreakableClear
    && decide (g.glassHeightCm ≤ 135) && decide (g.glassWidthCm ≤ 100) && decide (g.opaqueCm ≤ 60)
    && decide (80 ≤ g.distToShopsCm) && decide (200 ≤ g.distToFurnitureCm)

/-- A guarda-vento complying with anexo IV 9 is within the decreto 12 n.º 1 c) limits (mera comunicação prévia). -/
theorem guardaVento_anexo_implies_comunicacao (g : GuardaVento) (p : Placement) (h : guardaVentoOk g = true)
    (h1 : p.nextToEsplanada = g.nextToEsplanada) (h2 : p.perpendicularToFacade = g.perpendicular)
    (h3 : p.advanceCm = g.advanceCm) (h4 : p.esplanadaAdvanceCm = g.esplanadaAdvanceCm) :
    regime .guardaVento p = .meraComunicacaoPrevia := by
  simp [guardaVentoOk] at h
  simp [regime, withinArt12Limits, h1, h2, h3, h4, h]

/-- Source: DL 48/2011 [anexo4] art. 10 (vigor 1900-01-01). Vitrina: no overlap with architectural elements, at
least 1,40 m above ground, projection at most 0,15 m. -/
def vitrinaOk (overlapsArchitectural : Bool) (heightCm projectionCm : Nat) : Bool :=
  !overlapsArchitectural && decide (140 ≤ heightCm) && decide (projectionCm ≤ 15)

/-- Source: DL 48/2011 [anexo4] art. 11 n.º 2 (vigor 1900-01-01). Expositor: one per establishment, only during
opening hours (n.º 1); footway of at least 2 m; contiguous; 1,50 m corridor; no harm to access; height ≤ 1,50 m;
lower clearance ≥ 0,20 m, or ≥ 0,40 m for food. -/
def expositorOk (countForEstablishment : Nat) (onlyOpeningHours : Bool) (footwayCm : Nat) (contiguous : Bool)
    (corridorCm : Nat) (blocksAccess : Bool) (heightCm clearanceCm : Nat) (food : Bool) : Bool :=
  decide (countForEstablishment ≤ 1) && onlyOpeningHours && decide (200 ≤ footwayCm) && contiguous
    && decide (150 ≤ corridorCm) && !blocksAccess && decide (heightCm ≤ 150)
    && decide ((if food then 40 else 20) ≤ clearanceCm)

/-- Source: DL 48/2011 [anexo4] art. 12 n.º 1 (vigor 1900-01-01). Arca/máquina de gelados: contiguous to the
façade, advance ≤ 1 m, free corridor ≥ 1,50 m. -/
def arcaOk (contiguous : Bool) (advanceCm corridorCm : Nat) : Bool :=
  contiguous && decide (advanceCm ≤ 100) && decide (150 ≤ corridorCm)

/-- Source: DL 48/2011 [anexo4] art. 13 n.º 1 (vigor 1900-01-01). Brinquedo mecânico: one per establishment,
only as support to it; Source: DL 48/2011 [anexo4] art. 13 n.º 2 (vigor 1900-01-01). same placement as an arca. -/
def brinquedoOk (countForEstablishment : Nat) (supportOnly contiguous : Bool) (advanceCm corridorCm : Nat) : Bool :=
  decide (countForEstablishment ≤ 1) && supportOnly && arcaOk contiguous advanceCm corridorCm

/-- Source: DL 48/2011 [anexo4] art. 16 n.º 1 (vigor 1900-01-01). Advertising support: free space 0,80 m on
footways wider than 1,20 m, 0,40 m on narrower ones; n.º 2: none at all on footways of 1 m or less (`none` = not
allowed / no rule). Returns `some c` for the required clearance. -/
def suporteClearance (footwayCm : Nat) : Option Nat :=
  if footwayCm ≤ 100 then none
  else if footwayCm > 120 then some 80 else if footwayCm < 120 then some 40 else none

/-- Source: DL 48/2011 [anexo4] art. 16 n.º 2 (vigor 1900-01-01). Advertising is forbidden on footways ≤ 1 m. -/
def suporteForbidden (footwayCm : Nat) : Bool := decide (footwayCm ≤ 100)

/-- Finding: at a footway of exactly 1,20 m an advertising support is neither forbidden nor given a clearance. -/
theorem suporte_lacuna_120 : suporteForbidden 120 = false ∧ suporteClearance 120 = none ∧
    ∀ w, w ≠ 120 → suporteForbidden w = false → (suporteClearance w).isSome := by
  refine ⟨rfl, rfl, fun w h hf => ?_⟩
  simp [suporteForbidden] at hf
  unfold suporteClearance
  have h0 : ¬ w ≤ 100 := by omega
  by_cases h1 : w > 120
  · simp [h0, h1]
  · have h2 : w < 120 := by omega
    simp [h0, h1, h2]

/-- Source: DL 48/2011 [anexo4] art. 18 n.º 2 (vigor 1900-01-01). Commercial sound advertising only between 9 h
and 20 h (minutes) and at least 300 m from schools during their hours, hospitals, cemeteries and places of worship. -/
def soundAdOk (minuteOfDay : Nat) (distSchoolM : Nat) (schoolOpen : Bool) (distHospitalCemeteryWorshipM : Nat) :
    Bool :=
  decide (540 ≤ minuteOfDay ∧ minuteOfDay ≤ 1200) && (!schoolOpen || decide (300 ≤ distSchoolM))
    && decide (300 ≤ distHospitalCemeteryWorshipM)

/-- Source: DL 48/2011 [anexo4] art. 19 n.º 2 (vigor 1900-01-01). Chapas: at or above the first-floor level;
n.º 1 aesthetics as a judgment input. -/
def chapaOk (aestheticAdequate : Bool) (heightCm firstFloorCm : Nat) : Bool :=
  aestheticAdequate && decide (firstFloorCm ≤ heightCm)

/-- Source: DL 48/2011 [anexo4] art. 19 n.º 3 (vigor 1900-01-01). Placas: not over railings or open parts of
balconies, not hiding decorative elements, only at ground floor (n.º 4), at most one per fraction (n.º 5, plates
forbidding posting not counted). -/
def placaOk (aestheticAdequate overRailings hidesDecoration groundFloor : Bool) (otherPlatesInFraction : Nat) :
    Bool :=
  aestheticAdequate && !overRailings && !hidesDecoration && groundFloor && decide (otherPlatesInFraction = 0)

/-- Source: DL 48/2011 [anexo4] art. 19 n.º 6 (vigor 1900-01-01). Tabuletas: lower edge ≥ 2,60 m; projection
≤ 1,50 m, or ≤ 0,20 m in streets without footways; at least 3 m between tabuletas. -/
def tabuletaOk (aestheticAdequate : Bool) (lowerEdgeCm projectionCm : Nat) (streetWithoutFootway : Bool)
    (distToNextCm : Nat) : Bool :=
  aestheticAdequate && decide (260 ≤ lowerEdgeCm)
    && decide (projectionCm ≤ (if streetWithoutFootway then 20 else 150)) && decide (300 ≤ distToNextCm)

/-- Source: DL 48/2011 [anexo4] art. 20 (vigor 1900-01-01). Bandeirolas: not in protection areas of localities;
oscillating, perpendicular to the nearest road, on the inner side of the pole; at most 0,60 m × 1 m; ≥ 2 m from the
nearest façade; ≥ 3 m above ground; ≥ 50 m between bandeirolas. -/
def bandeirolaOk (inProtectionArea oscillating perpendicularInner : Bool)
    (lengthCm heightCm distFacadeCm groundCm spacingCm : Nat) : Bool :=
  !inProtectionArea && oscillating && perpendicularInner && decide (lengthCm ≤ 60) && decide (heightCm ≤ 100)
    && decide (200 ≤ distFacadeCm) && decide (300 ≤ groundCm) && decide (5000 ≤ spacingCm)

/-- Source: DL 48/2011 [anexo4] art. 22 n.º 1 (vigor 1900-01-01). Luminous advertisements: on façade
projections; total projection ≤ 2 m; lower edge between 2,60 m and 4 m (b), or between 2 m and 4 m when the
projection is ≤ 0,15 m (c); n.º 2 structures hidden «tanto quanto possível» (judgment input). -/
def anuncioLuminosoOk (onProjections structuresHidden : Bool) (projectionCm lowerEdgeCm : Nat) : Bool :=
  onProjections && structuresHidden && decide (projectionCm ≤ 200)
    && decide ((if projectionCm ≤ 15 then 200 else 260) ≤ lowerEdgeCm) && decide (lowerEdgeCm ≤ 400)

/-- Any compliant advertisement stays compliant if its projection is reduced to 0,15 m or less: c) only widens b). -/
theorem anuncio_c_alarga_b (o s : Bool) (p p' e : Nat) (hp' : p' ≤ 15)
    (h : anuncioLuminosoOk o s p e = true) : anuncioLuminosoOk o s p' e = true := by
  unfold anuncioLuminosoOk at *
  have hp'' : (if p' ≤ 15 then 200 else 260) = 200 := if_pos hp'
  rw [hp'']
  by_cases hq : p ≤ 15
  · rw [if_pos hq] at h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    obtain ⟨⟨⟨⟨ho, hs⟩, h1⟩, h2⟩, h3⟩ := h
    exact ⟨⟨⟨⟨ho, hs⟩, by omega⟩, by omega⟩, h3⟩
  · rw [if_neg hq] at h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h ⊢
    obtain ⟨⟨⟨⟨ho, hs⟩, h1⟩, h2⟩, h3⟩ := h
    exact ⟨⟨⟨⟨ho, hs⟩, by omega⟩, by omega⟩, h3⟩

/-! ## Anexo V — opening hours -/

inductive ShopCategory
  | general        -- n.º 1: venda ao público e prestação de serviços
  | cafe           -- n.º 2: cafés, cervejarias, casas de chá, restaurantes, snack-bars, self-services
  | conveniencia   -- n.º 3: lojas de conveniência
  | nightlife      -- n.º 4: clubes, cabarets, boîtes, dancings, casas de fado e análogos
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [anexo5] art. 1 n.º 1 (vigor 1900-01-01). Latest closing, in minutes after the midnight
that starts the day (24 h for shops, 2 h next day for cafés (n.º 2) and convenience stores (n.º 3), 4 h for
nightlife (n.º 4)). -/
def closingMinute : ShopCategory → Nat
  | .general => 1440
  | .cafe | .conveniencia => 1560
  | .nightlife => 1680

/-- Source: DL 48/2011 [anexo5] art. 1 n.º 5 (vigor 1900-01-01). Establishments in transport stations and terminals
or in permanent fuel stations are exempt from the limits of n.ºs 1 and 2 (not of n.º 4). -/
def exemptFromLimits (c : ShopCategory) (inStationOrFuelStation : Bool) : Bool :=
  inStationOrFuelStation && c != .nightlife

/-- Source: DL 48/2011 [anexo5] art. 1 n.º 1 (vigor 1900-01-01). Whether the establishment may be open at minute
`t` (0..1439) of a day: from 6 h until its closing time (which may run into the next day), unless exempt (n.º 5);
municipal restrictions/extensions (art. 3) not modelled. -/
def mayBeOpen (c : ShopCategory) (inStation : Bool) (t : Nat) : Bool :=
  exemptFromLimits c inStation || decide (360 ≤ t) || decide (t + 1440 < closingMinute c)

/-- Every non-exempt establishment is closed between 4 h and 6 h. -/
theorem closed_4_to_6 (c : ShopCategory) (s : Bool) (t : Nat) (h1 : 240 ≤ t) (h2 : t < 360)
    (hx : exemptFromLimits c s = false) : mayBeOpen c s t = false := by
  cases c <;> simp [mayBeOpen, closingMinute, hx] <;> omega

/-- The categories are nested: whenever a shop may open, so may a café, and whenever a café may, so may a club. -/
theorem opening_nested (t : Nat) :
    (mayBeOpen .general false t = true → mayBeOpen .cafe false t = true) ∧
    (mayBeOpen .cafe false t = true → mayBeOpen .nightlife false t = true) := by
  simp [mayBeOpen, exemptFromLimits, closingMinute]
  omega

/-- Source: DL 48/2011 [anexo5] art. 4 n.º 1 (vigor 1900-01-01). Municipal bodies must draft or revise their
opening-hours regulations within at most 120 days of the entry into force of the diploma (date as parameter). -/
def municipalRegulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

/-- Source: DL 48/2011 [anexo5] art. 4 n.º 2 (vigor 1900-01-01). Until the municipal regulation is revised, a holder
complies by adapting to art. 1 or by keeping the previous regime and communicating it to the câmara. -/
def transitionalCompliant (adaptedToArt1 keptPrevious communicated : Bool) : Bool :=
  adaptedToArt1 || (keptPrevious && communicated)

inductive OffenceV5 | faltaComunicacaoOuMapa | foraDoHorario
  deriving DecidableEq, Repr

/-- Source: DL 48/2011 [anexo5] art. 5 n.º 2 (vigor 1900-01-01). Coima frames: a) missing communication of opening
hours or missing posted map; b) opening outside the hours. -/
def frameV5 : OffenceV5 → Person → Frame
  | .faltaComunicacaoOuMapa, .singular => ⟨15000, 45000⟩
  | .faltaComunicacaoOuMapa, .coletiva => ⟨45000, 150000⟩
  | .foraDoHorario, .singular => ⟨25000, 374000⟩
  | .foraDoHorario, .coletiva => ⟨250000, 2500000⟩

/-- Source: DL 48/2011 [anexo5] art. 5 n.º 6 (vigor 1900-01-01). On reincidence, and where fault and gravity
justify it, closure of the establishment for not less than 3 nor more than 24 months. -/
def closureV5Allowed (reincidence faultGravityJustify : Bool) (months : Nat) : Bool :=
  reincidence && faultGravityJustify && decide (3 ≤ months ∧ months ≤ 24)

end Law.Acts.DL_48_2011.P007
