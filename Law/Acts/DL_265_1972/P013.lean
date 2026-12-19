import Law.Common
import Law.Prazos.Counting

/-!
# DL 265/1972 (Regulamento Geral das Capitanias): articles 51 to 200 (batch 013)

## Articles formalized
* 51: lapse (caducidade) of the authorisation to build or modify a merchant vessel (four grounds, the
  force-majeure justification of n.º 3).
* 55: vessels whose construction or modification needs no ministerial authorisation (módulo ≤ 100).
* 68: who appoints the tonnage experts (rule I, rule II / special procedure, local-boat exception ≤ 14 m).
* 70: módulo = product of the three dimensões de sinal; the 65 mm offset over an inner lining; the "other
  construction systems" case left to the D. M. M.
* 77: vessels exempt from registration (300 m from the low-water line).
* 78: first definitive registration: eligibility (nationality), the documents that must instruct the request, the
  notarial-recognition exemption (n.º 3), the deed rule above 50000$00 (n.º 4), recreational craft excluded (n.º 7).
* 90: causes of deregistration, the two-year presumption of loss, unseaworthiness not a cause by itself, the five-day
  consular communication.
* 93, 94, 95, 97: demolition / dismantling procedure (2-day order, 15-day opposition, 30-day dilação for uncertain
  parties, prepaid costs, 15-day deposit or archive, no deposit and 30-day no-disposal for dismantling, the
  simplified regime ≤ 10 t without mechanical propulsion).
* 100: deregistration for lack of news (two years, edital 30 + 15 days, effect at the closing date of the auto).
* 103: 30-day period to request any registration update, ex-officio action at the owner's expense.
* 104: five-day communication of registrations and the list of recipients.
* 121: ship's papers (n.º 1, 2, 6) and the legal texts to be carried (n.º 3, 4).
* 128, 129: certificado de navegabilidade (who needs it, the 90-day cap on provisional certificates, the special
  certificate for local boats going to repair elsewhere).
* 131, 132: international load-line / freeboard-exemption certificates and the national load-line certificate.
* 159: registration surveys (when required, the exemption of n.º 5 and the owner's right of n.º 6).
* 175: vessels moored to buoys or at anchor (one vessel in tow, tow < 14 m, duty to cast off).
* 194, 199, 200: lost anchors (8-day written report, State property if unreported, finder's third, 90-day payment,
  State pays the finder within 60 days).

## Modelling choices and readings
* Dates are `Law.Date`; periods in days use `Date.addDays`, periods in months / years `Law.Prazos.addMonths`
  (CC 279 c)). Day counts start on the triggering date (start day excluded as in CC 279 b)).
* Lengths are integers in centimetres, tonnages (arqueação bruta) in hundredths of a tonne (`CentiT`), money in
  escudos as written (50000$00 is kept unconverted).
* Facts left to judgment ("força maior", "casos excepcionais", "que razoàvelmente possam suportar", "quando
  necessário", "pequenas embarcações") are `Bool` inputs.
* 51 n.º 3: "A inobservância dos prazos ... poderá ser justificada": justification is an input and only covers the
  time-limit grounds a), b), d); ground c) (unauthorised postponement) is not a prazo.
* 55: "embarcações de pesca sem motor ou de outras embarcações mercantes, desde que o produto ... ≤ 100": we read the
  módulo condition as governing both kinds (`art55_exempt`); the other reading (unpowered fishing vessels exempt
  whatever their size) differs exactly for unpowered fishing vessels with módulo > 100 (`art55_readings_differ`).
  The módulo is the product of the dimensões de sinal of art. 70 (in m³; we compare in cm³).
* 77: the "até 300 m da linha de baixa-mar" clause is read as qualifying only the beach craft it follows.
* 78 n.º 4: escritura is required above 50000$00 and an authenticated document allowed below; exactly 50000$00 is
  named by neither clause (`art78_boundary_unnamed`). Since only the "superior" clause restricts, we read the boundary
  as allowing an authenticated document. A one-point drafting slip, noted, not a finding.
* 93 n.º 2: the 30-day dilação ("estes e aquele com a dilação de trinta dias") applies to citation by edital and
  anúncios (uncertain parties); the 15-day opposition period of n.º 1 then runs.
* 100 vs 90 d): art. 100 opens the inquiry after "dois anos" without news, art. 90 d) requires "mais de dois anos";
  the edital alone takes 45 days, so the deregistration always falls strictly after two years
  (`art100_abate_after_two_years`): the two articles fit.
* 121 n.º 4 a): "De tráfego e pesca locais e de navegação costeira nacional de arqueação bruta inferior a 20 t":
  we read "< 20 t" as qualifying only coastal national navigation; the other reading also requires it of local
  traffic and fishing (`art121_readings_differ`).
* 132 b) says "tonelagem bruta", the rest of the act "arqueação bruta": treated as the same quantity.
* 199 n.º 1: "um terço do seu valor, depois de deduzidas as despesas feitas" is read as one third of
  (value − expenses) (`finderShare3`); the reading "one third of the value, minus expenses" gives the finder less by
  twice the expenses (`art199_readings_differ`). Amounts are kept multiplied by 3 to stay exact.
* 200 n.º 1: the 90-day payment period has no stated trigger; it runs from a caller-given date (the notice to the
  owner of the amount due).

## Findings
None.

## Left out
Purely organisational content inside the articles: who communicates what to whom (51 n.º 2, 104 recipients beyond
the list), the content of the registration auto (78 n.º 1), foreign documents and archiving (78 n.º 5-6), the
geometric definitions of the measuring points (70 n.º 3, used only through the 65 mm offset), the content of survey
reports (159 n.º 4), the portaria powers (121 n.º 7, 129 n.º 5), the description items of the anchor report
(194 n.º 2) and the order of the court procedure (94 n.º 3-4).
-/

namespace Law.Acts.DL_265_1972.P013

open Law

/-- Tonnage in hundredths of a tonne (10 t = 1000). -/
abbrev CentiT := Nat

/-- `a` is on or before `b`. -/
def onOrBefore (a b : Date) : Bool := a.toDays ≤ b.toDays

/-- `a` is strictly after `b`. -/
def after (a b : Date) : Bool := b.toDays < a.toDays

/-! ## Article 51 — lapse of the construction / modification authorisation -/

/-- Facts relevant to the lapse of an authorisation. -/
structure Art51Facts where
  /-- notification of the authorisation order -/
  notification : Date
  /-- date the contract was presented for registration, if it was -/
  contractPresented : Option Date
  /-- the contract carries the delivery date, a penalty clause for late delivery and an archive copy -/
  contractComplete : Bool
  /-- date the keel was laid (or the equivalent phase / start of modification), if it was -/
  keelLaid : Option Date
  /-- the parties agreed to postpone delivery without prior authorisation of the harbour office -/
  unauthorisedPostponement : Bool
  /-- delivery date fixed in the contract or by an authorised extension -/
  deliveryDate : Date
  /-- actual delivery, if it took place -/
  delivered : Option Date
  /-- the harbour office accepts force majeure as justification (n.º 3) -/
  forceMajeureJustified : Bool

/-- Source: DL 265/1972 [decreto] art. 51 n.º 1 a) (vigor 1900-01-01). Lapse if the complete contract is not
presented for registration within six months of the notification. -/
def art51_a (f : Art51Facts) (today : Date) : Bool :=
  let dl := Law.Prazos.addMonths f.notification 6
  let ok := match f.contractPresented with
    | some r => onOrBefore r dl && f.contractComplete
    | none => false
  !ok && after today dl

/-- Source: DL 265/1972 [decreto] art. 51 n.º 1 b) (vigor 1900-01-01). Lapse if the keel is not laid within twelve
months of the contract's registration. -/
def art51_b (f : Art51Facts) (today : Date) : Bool :=
  match f.contractPresented with
  | none => false
  | some r =>
    let dl := Law.Prazos.addMonths r 12
    let ok := match f.keelLaid with
      | some k => onOrBefore k dl
      | none => false
    !ok && after today dl

/-- Source: DL 265/1972 [decreto] art. 51 n.º 1 d) (vigor 1900-01-01). Lapse if delivery has not happened six
months after the contractual (or authorised extended) delivery date. -/
def art51_d (f : Art51Facts) (today : Date) : Bool :=
  let dl := Law.Prazos.addMonths f.deliveryDate 6
  let ok := match f.delivered with
    | some d => onOrBefore d dl
    | none => false
  !ok && after today dl

/-- Source: DL 265/1972 [decreto] art. 51 n.º 1 c), n.º 3 (vigor 1900-01-01). The authorisation has lapsed:
unauthorised postponement (c), or a missed time limit (a, b, d) not justified by force majeure (n.º 3). -/
def art51_lapsed (f : Art51Facts) (today : Date) : Bool :=
  f.unauthorisedPostponement ||
    (!f.forceMajeureJustified && (art51_a f today || art51_b f today || art51_d f today))

/-- Force majeure never saves an authorisation lapsed by an unauthorised postponement. -/
theorem art51_postponement_unjustifiable (f : Art51Facts) (t : Date)
    (h : f.unauthorisedPostponement = true) : art51_lapsed f t = true := by
  simp [art51_lapsed, h]

theorem art51_a_persists (f : Art51Facts) (t t' : Date) (ht : t.toDays ≤ t'.toDays)
    (h : art51_a f t = true) : art51_a f t' = true := by
  unfold art51_a after at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1, by omega⟩

theorem art51_b_persists (f : Art51Facts) (t t' : Date) (ht : t.toDays ≤ t'.toDays)
    (h : art51_b f t = true) : art51_b f t' = true := by
  unfold art51_b after at *
  cases hc : f.contractPresented with
  | none => simp [hc] at h
  | some r =>
    simp only [hc, Bool.and_eq_true, decide_eq_true_eq] at *
    exact ⟨h.1, by omega⟩

theorem art51_d_persists (f : Art51Facts) (t t' : Date) (ht : t.toDays ≤ t'.toDays)
    (h : art51_d f t = true) : art51_d f t' = true := by
  unfold art51_d after at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨h.1, by omega⟩

/-- A lapse, once reached, persists on every later day. -/
theorem art51_lapse_persists (f : Art51Facts) (t t' : Date) (ht : t.toDays ≤ t'.toDays)
    (h : art51_lapsed f t = true) : art51_lapsed f t' = true := by
  unfold art51_lapsed at *
  simp only [Bool.or_eq_true, Bool.and_eq_true] at *
  rcases h with h | ⟨hj, (h | h) | h⟩
  · exact Or.inl h
  · exact Or.inr ⟨hj, Or.inl (Or.inl (art51_a_persists f t t' ht h))⟩
  · exact Or.inr ⟨hj, Or.inl (Or.inr (art51_b_persists f t t' ht h))⟩
  · exact Or.inr ⟨hj, Or.inr (art51_d_persists f t t' ht h)⟩

/-! ## Articles 55 and 70 — dimensões de sinal and módulo -/

/-- Source: DL 265/1972 [decreto] art. 70 n.º 1 b), n.º 2 (vigor 1900-01-01). Módulo: product of the comprimento,
boca and pontal de sinal (here in cm³ from dimensions in cm). -/
def moduloCm3 (comprimentoCm bocaCm pontalCm : Nat) : Nat := comprimentoCm * bocaCm * pontalCm

/-- Construction system at midship (art. 70 n.º 3 c)). -/
inductive ConstructionSystem | transverse | longitudinal | other
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 70 n.º 3 c) 1) b) 3), 2) b) 3), 3) (vigor 1900-01-01). Height (mm) of the
lower reference above the inner face of the bottom lining: 65 mm whatever the lining's thickness when there is an
inner lining (cobro / forro interior), 0 otherwise; `none` for other systems (the D. M. M. decides case by case). -/
def pontalLowerOffsetMm (sys : ConstructionSystem) (innerLining : Bool) : Option Nat :=
  match sys with
  | .other => none
  | _ => some (if innerLining then 65 else 0)

/-- 100 m³ in cm³. -/
def art55_limitCm3 : Nat := 100 * 100 * 100 * 100

/-- Source: DL 265/1972 [decreto] art. 55 (vigor 1900-01-01). No ministerial authorisation needed for building or
modifying, in metropolitan yards, an unpowered fishing vessel or another merchant vessel with módulo ≤ 100 (read:
the módulo condition governs both kinds). -/
def art55_exempt (metropolitanYard unpoweredFishing otherMerchant : Bool) (moduloCm3 : Nat) : Bool :=
  metropolitanYard && (unpoweredFishing || otherMerchant) && decide (moduloCm3 ≤ art55_limitCm3)

/-- Source: DL 265/1972 [decreto] art. 55 (vigor 1900-01-01). Alternative reading: unpowered fishing vessels exempt
whatever their módulo. -/
def art55_exemptAlt (metropolitanYard unpoweredFishing otherMerchant : Bool) (moduloCm3 : Nat) : Bool :=
  metropolitanYard && (unpoweredFishing || (otherMerchant && decide (moduloCm3 ≤ art55_limitCm3)))

/-- The two readings of art. 55 differ exactly for unpowered fishing vessels with módulo above 100. -/
theorem art55_readings_differ (y u o : Bool) (m : Nat) :
    art55_exempt y u o m ≠ art55_exemptAlt y u o m ↔ (y = true ∧ u = true ∧ art55_limitCm3 < m) := by
  unfold art55_exempt art55_exemptAlt
  cases y <;> cases u <;> cases o <;> by_cases h : m ≤ art55_limitCm3 <;> simp [h] <;> omega

/-- A 10 m × 3 m × 3,3 m hull (módulo 99 m³) is exempt, a 10 m × 3 m × 3,4 m one (102 m³) is not. -/
example : art55_exempt true false true (moduloCm3 1000 300 330) = true ∧
    art55_exempt true false true (moduloCm3 1000 300 340) = false := by decide

/-! ## Article 68 — tonnage experts -/

/-- Tonnage measurement procedure. -/
inductive TonnageRule | ruleI | ruleII | special
  deriving DecidableEq, Repr

/-- Who appoints / performs the measurement. -/
inductive Appointer | navalEngineer | dmmDesignated | dmmExperts | authorisedOther | harbourMaster
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 68 a), b) (vigor 1900-01-01). Rule I: a naval engineer, or an expert named by
the D. M. M. when none is available. Rule II / special procedure: D. M. M. experts, save exceptional cases authorised
by the director-general, except local traffic / local fishing / local auxiliary boats that carry no passengers,
have no motor and a comprimento de sinal not above 14 m, measured by experts named by the harbour master. -/
def art68_appointer (rule : TonnageRule) (engineerAvailable exceptionalAuthorised localClass passenger motor : Bool)
    (comprimentoCm : Nat) : Appointer :=
  match rule with
  | .ruleI => if engineerAvailable then .navalEngineer else .dmmDesignated
  | _ =>
    if localClass && !passenger && !motor && decide (comprimentoCm ≤ 1400) then .harbourMaster
    else if exceptionalAuthorised then .authorisedOther else .dmmExperts

/-! ## Article 77 — vessels exempt from registration -/

/-- Kinds of craft named in art. 77. -/
inductive SmallCraft | shipsBoat | fishingAuxiliary | beachCraft | other
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 77 (vigor 1900-01-01). Exempt from registration (but subject to the maritime
authority's licence): ship's boats (even lifeboats), small fishing auxiliaries, and small beach craft with neither
motor nor sail used within 300 m of the low-water line. -/
def art77_exempt (k : SmallCraft) (small motor sail : Bool) (maxDistanceM : Nat) : Bool :=
  match k with
  | .shipsBoat => true
  | .fishingAuxiliary => small
  | .beachCraft => small && !motor && !sail && decide (maxDistanceM ≤ 300)
  | .other => false

/-! ## Article 78 — first definitive registration -/

/-- Source: DL 265/1972 [decreto] art. 78 n.º 2 a) (vigor 2000-09-03). The applicant must be Portuguese or a national
of an EU / EEA State. -/
def art78_eligible (portuguese euEea : Bool) : Bool := portuguese || euEea

/-- Documents instructing the request (n.º 2 a)-i)). -/
structure Art78Docs where
  nationality : Bool
  ministerialAuthorisation : Bool
  acquisitionTitle : Bool
  constructionLicence : Bool
  tonnageCertificate : Bool
  callSign : Bool
  surveyCertificate : Bool
  companyDeed : Bool
  customsPaid : Bool

/-- Source: DL 265/1972 [decreto] art. 78 n.º 2 (vigor 2000-09-03). The request is fully instructed: the
unconditional documents, plus b) when the authorisation was required, f) when a call sign was assigned, h) when the
applicant is a company, i) when the vessel was imported or apprehended. -/
def art78_instructed (d : Art78Docs) (authNeeded callSignAssigned company imported : Bool) : Bool :=
  d.nationality && d.acquisitionTitle && d.constructionLicence && d.tonnageCertificate && d.surveyCertificate &&
  (!authNeeded || d.ministerialAuthorisation) && (!callSignAssigned || d.callSign) &&
  (!company || d.companyDeed) && (!imported || d.customsPaid)

/-- Source: DL 265/1972 [decreto] art. 78 n.º 3 (vigor 2000-09-03). Notarial recognition of the signature is needed
unless the applicant files in person and is known to the head of office or shows an identity card. -/
def art78_needsRecognition (inPerson knownOrId : Bool) : Bool := !(inPerson && knownOrId)

/-- Proof of acquisition accepted. -/
inductive AcquisitionProof | deedCertificate | authenticatedDocument
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 78 n.º 4 (vigor 2000-09-03). Above 50000$00 only a certificate of the public
deed; otherwise (below, and the unnamed boundary) also an authenticated document. -/
def art78_proofAccepted (valueEscudos : Nat) (p : AcquisitionProof) : Bool :=
  match p with
  | .deedCertificate => true
  | .authenticatedDocument => decide (valueEscudos ≤ 50000)

/-- 50000$00 itself is neither "superior" nor "inferior": neither clause of n.º 4 names it. -/
theorem art78_boundary_unnamed : ¬ (50000 > 50000) ∧ ¬ (50000 < 50000) := by decide

/-- Source: DL 265/1972 [decreto] art. 78 n.º 7 (vigor 2000-09-03). The article does not govern recreational craft. -/
def art78_applies (recreational : Bool) : Bool := !recreational

/-! ## Article 90 — deregistration -/

/-- Events affecting a vessel. -/
inductive Event | demolition | dismantling | shipwreck | noNews | lossOfNationality | unseaworthiness
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 90 n.º 1 d) (vigor 1900-01-01). Loss is presumed after more than two years
without news, counted from departure from the port of registry or from the last news. -/
def art90_presumedLost (lastNews today : Date) : Bool := after today (Law.Prazos.addMonths lastNews 24)

/-- Source: DL 265/1972 [decreto] art. 90 n.º 1, n.º 2 (vigor 1900-01-01). Causes of deregistration; the
no-news cause needs the presumption of al. d); unseaworthiness alone is not a cause. -/
def art90_cause (e : Event) (presumedLost : Bool) : Bool :=
  match e with
  | .noNews => presumedLost
  | .unseaworthiness => false
  | _ => true

/-- Source: DL 265/1972 [decreto] art. 90 n.º 3 (vigor 1900-01-01). Consular authorities report within five days. -/
def art90_consularDeadline (fact : Date) : Date := fact.addDays 5

/-! ## Articles 93, 94, 95, 97 — demolition and dismantling -/

/-- Source: DL 265/1972 [decreto] art. 93 n.º 1 (vigor 1900-01-01). The citation is ordered within two days of
receiving the file / the survey. -/
def art93_orderDeadline (received : Date) : Date := received.addDays 2

/-- Source: DL 265/1972 [decreto] art. 93 n.º 1, n.º 2 (vigor 1900-01-01). Last day for opposition: 15 days after
citation, preceded by a 30-day dilação for uncertain parties cited by edital / anúncios. -/
def art93_oppositionDeadline (citation : Date) (uncertain : Bool) : Date :=
  citation.addDays ((if uncertain then 30 else 0) + 15)

/-- Source: DL 265/1972 [decreto] art. 93 n.º 3 (vigor 1900-01-01). The file proceeds only if the requester has
secured the citation costs. -/
def art93_proceeds (costsSecured : Bool) : Bool := costsSecured

/-- Outcome of the demolition file at art. 94. -/
inductive Art94Outcome | notDemolished | archived | sentToCourt
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 94 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). If the request is granted, the
owner must deposit the valuation within 15 days of notice, or the file is archived; with the deposit the file goes
to the court. -/
def art94_outcome (granted : Bool) (notice : Date) (deposit : Option Date) : Art94Outcome :=
  if !granted then .notDemolished
  else match deposit with
    | some d => if onOrBefore d (notice.addDays 15) then .sentToCourt else .archived
    | none => .archived

/-- Source: DL 265/1972 [decreto] art. 95 n.º 1, n.º 2 (vigor 1995-02-13). Dismantling (or demolition of a fishing
vessel under DL 189/94 authorised by the minister): no deposit; the owner may not dispose of the dismantled set
within 30 days of the end of dismantling. -/
def art95_mayDispose (endOfDismantling today : Date) : Bool :=
  after today (endOfDismantling.addDays 30)

/-- Source: DL 265/1972 [decreto] art. 95 n.º 1, n.º 2 (vigor 1995-02-13). Whether the deposit of art. 94 n.º 2 is
due: not for dismantling nor for the equiparated authorised fishing-vessel demolition. -/
def art95_depositDue (dismantling equiparatedFishingDemolition : Bool) : Bool :=
  !(dismantling || equiparatedFishingDemolition)

/-- Source: DL 265/1972 [decreto] art. 97 (vigor 1900-01-01). Simplified regime (no art. 93/94 formalities, auto
replaced by a simple order) for vessels without mechanical propulsion and with gross tonnage ≤ 10 t. -/
def art97_simplified (mechanical : Bool) (gt : CentiT) : Bool := !mechanical && decide (gt ≤ 1000)

/-! ## Article 100 — deregistration for lack of news -/

/-- Source: DL 265/1972 [decreto] art. 100 n.º 1 (vigor 1900-01-01). The inquiry is due once two years have passed
without news. -/
def art100_inquiryDue (lastNews today : Date) : Bool :=
  onOrBefore (Law.Prazos.addMonths lastNews 24) today

/-- Source: DL 265/1972 [decreto] art. 100 n.º 2 (vigor 1900-01-01). End of the evidence window: 30-day dilação of
the edital plus 15 days. -/
def art100_windowEnd (edital : Date) : Date := edital.addDays (30 + 15)

/-- Source: DL 265/1972 [decreto] art. 100 n.º 3 (vigor 1900-01-01). The auto may close only after the window;
deregistration takes effect at the closing date of the auto. -/
def art100_abateDate (edital autoClosing : Date) : Option Date :=
  if edital.toDays + (30 + 15) < autoClosing.toDays then some autoClosing else none

/-- Art. 100 always deregisters strictly after the "mais de dois anos" of art. 90 d): the inquiry opens no earlier
than two years, and the auto closes more than 45 days after the edital. -/
theorem art100_abate_after_two_years (lastNews opening edital closing d : Date)
    (h1 : art100_inquiryDue lastNews opening = true) (h2 : opening.toDays ≤ edital.toDays)
    (h3 : art100_abateDate edital closing = some d) :
    art90_presumedLost lastNews d = true := by
  unfold art100_abateDate at h3
  unfold art100_inquiryDue onOrBefore at h1
  unfold art90_presumedLost after
  split at h3
  · cases h3
    rename_i hc
    simp only [decide_eq_true_eq] at h1 ⊢
    omega
  · cases h3

/-! ## Article 103 — updating registrations -/

/-- Source: DL 265/1972 [decreto] art. 103 n.º 1, n.º 2 (vigor 1900-01-01). Updates are requested within 30 days of
the fact; otherwise the authority acts ex officio at the owner's expense (and the default is punishable). -/
def art103_late (fact request : Date) : Bool := after request (fact.addDays 30)

/-! ## Article 104 — communication of registrations -/

/-- Source: DL 265/1972 [decreto] art. 104 (vigor 1900-01-01). Registrations of mechanically propelled vessels and of
unpropelled ones with gross tonnage ≥ 10 t are communicated within five days. -/
def art104_mustCommunicate (mechanical : Bool) (gt : CentiT) : Bool := mechanical || decide (1000 ≤ gt)

/-- Recipients of art. 104. -/
inductive Recipient | dmm | dpdm | dsecOrIh | gabEstudos | jnmmOrJnfp
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 104 a)-e) (vigor 1900-01-01). Recipients: always D. M. M., the Gabinete de
Estudos and J. N. M. M. / J. N. F. P.; D. P. D. M. for fishing vessels; D. S. E. C. / I. H. when the vessel has
equipment under their inspection. -/
def art104_recipients (fishing supervisedEquipment : Bool) : List Recipient :=
  [Recipient.dmm] ++ (if fishing then [Recipient.dpdm] else []) ++
  (if supervisedEquipment then [Recipient.dsecOrIh] else []) ++ [Recipient.gabEstudos, Recipient.jnmmOrJnfp]

/-! ## Article 121 — ship's papers and legal texts on board -/

/-- Classes used in art. 121 n.º 4. -/
inductive VClass | localTraffic | localFishing | coastalNational | coastalFishing | tugOrAuxiliary | other
  deriving DecidableEq, Repr

/-- Legal texts of n.º 3. -/
inductive Diploma | ccRrc | cpdmm | rim | cis | rgc
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 121 n.º 3, n.º 4 (vigor 2007-04-26). Whether a legal text must be carried:
none for local traffic and fishing and for coastal national navigation below 20 t (reading: "< 20 t" qualifies
coastal navigation only); coastal fishing only the C. I. S. if trawling; tugs and auxiliaries only the C. I. S. -/
def art121_mustCarry (c : VClass) (gt : CentiT) (trawler : Bool) (dip : Diploma) : Bool :=
  match c with
  | .localTraffic | .localFishing => false
  | .coastalNational => decide (2000 ≤ gt)
  | .coastalFishing => trawler && dip == .cis
  | .tugOrAuxiliary => dip == .cis
  | .other => true

/-- Source: DL 265/1972 [decreto] art. 121 n.º 4 a) (vigor 2007-04-26). Alternative reading: "< 20 t" qualifies
local traffic and fishing too. -/
def art121_mustCarryAlt (c : VClass) (gt : CentiT) (trawler : Bool) (dip : Diploma) : Bool :=
  match c with
  | .localTraffic | .localFishing | .coastalNational => decide (2000 ≤ gt)
  | _ => art121_mustCarry c gt trawler dip

/-- The readings of n.º 4 a) differ exactly for local traffic / fishing vessels of 20 t or more. -/
theorem art121_readings_differ (c : VClass) (gt : CentiT) (tr : Bool) (d : Diploma) :
    art121_mustCarry c gt tr d ≠ art121_mustCarryAlt c gt tr d ↔
      ((c = .localTraffic ∨ c = .localFishing) ∧ 2000 ≤ gt) := by
  cases c <;> by_cases h : 2000 ≤ gt <;> simp [art121_mustCarry, art121_mustCarryAlt, h]

/-- Ship's papers of n.º 1 and 2 (in force; b), h), i) revoked). -/
inductive Paper | title | crewList | navCert | solasCerts | loadLineCert | loadingInfo | rimDocs | gearTest
  | compass | navLog | engineLog | tonnageCert | passengerList | passengerCapacityCert | oilBook
  | maritimeClearance | departurePermit | sanitaryClearance | billsCharters | cargoManifest
  | fishingLicence | netCert
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 121 n.º 1, n.º 2, n.º 6 (vigor 2007-04-26). Whether a paper is required:
passenger papers (q, r) only if passengers were embarked, cargo papers (g, x) only if cargo was; fishing vessels also
need the fishing licence and, when applicable, the net certificate. -/
def art121_paperRequired (p : Paper) (passengers cargo fishing netsApplicable : Bool) : Bool :=
  match p with
  | .passengerList | .passengerCapacityCert => passengers
  | .loadingInfo | .billsCharters | .cargoManifest => cargo
  | .fishingLicence => fishing
  | .netCert => fishing && netsApplicable
  | _ => true

/-! ## Articles 128, 129 — certificado de navegabilidade -/

/-- Activity of the vessel for art. 128. -/
inductive Activity | commercePassenger | commerceCargo | localFishing | coastalFishing | other
  deriving DecidableEq, Repr

/-- Source: DL 265/1972 [decreto] art. 128 n.º 2, n.º 4 (vigor 1988-08-17). The certificate is required except for
commerce passenger vessels and cargo vessels ≥ 500 t holding SOLAS certificates, local fishing, and coastal fishing
without mechanical propulsion. -/
def art128_required (a : Activity) (solas mechanical : Bool) (gt : CentiT) : Bool :=
  match a with
  | .commercePassenger => !solas
  | .commerceCargo => !(solas && decide (50000 ≤ gt))
  | .localFishing => false
  | .coastalFishing => mechanical
  | .other => true

/-- A cargo vessel just under 500 t still needs the certificate even with all SOLAS certificates. -/
theorem art128_cargo_cliff : art128_required .commerceCargo true true 49999 = true ∧
    art128_required .commerceCargo true true 50000 = false := by decide

/-- Source: DL 265/1972 [decreto] art. 129 n.º 2 (vigor 1900-01-01). A provisional certificate issued for a vessel
abroad unable to renew (n.º 1 b)) is valid at most 90 days from the survey. -/
def art129_provisionalValid (survey expiry : Date) : Bool := onOrBefore expiry (survey.addDays 90)

/-- Source: DL 265/1972 [decreto] art. 129 n.º 4 (vigor 1900-01-01). Non-passenger local traffic and local fishing
vessels going to repair in another port need a special certificate. -/
def art129_specialNeeded (localTraffic localFishing passenger repairElsewhere : Bool) : Bool :=
  repairElsewhere && ((localTraffic && !passenger) || localFishing)

/-! ## Articles 131, 132 — load-line certificates -/

/-- Source: DL 265/1972 [decreto] art. 131 n.º 3 (vigor 1900-01-01). Exempt from the international certificates:
new vessels < 24 m, existing vessels < 150 t, fishing, recreational, and vessels exempted by the D. G. S. F. M. -/
def art131_exempt (new_ : Bool) (lengthCm : Nat) (gt : CentiT) (fishing recreational dgsfm : Bool) : Bool :=
  (new_ && decide (lengthCm < 2400)) || (!new_ && decide (gt < 15000)) || fishing || recreational || dgsfm

/-- Source: DL 265/1972 [decreto] art. 132 n.º 2 (vigor 1900-01-01). Exempt from the national load-line
certificate: vessels subject to the international certificates, local / coastal national cargo vessels ≤ 50 t,
local or coastal fishing, tugs and auxiliaries not carrying cargo, recreational, pilot boats, portaria exemptions. -/
def art132_exempt (internationalSubject localCoastalCargo : Bool) (gt : CentiT)
    (fishing tugAux carriesCargo recreational pilot portaria : Bool) : Bool :=
  internationalSubject || (localCoastalCargo && decide (gt ≤ 5000)) || fishing || (tugAux && !carriesCargo) ||
  recreational || pilot || portaria

/-- A new 20 m local cargo vessel of 60 t escapes the international certificate (131 n.º 3 a)) but not the
national one: no vessel falls between the two regimes merely by being small and new. -/
example : art131_exempt true 2000 6000 false false false = true ∧
    art132_exempt false true 6000 false false false false false false = false := by decide

/-! ## Article 159 — registration surveys -/

/-- Source: DL 265/1972 [decreto] art. 159 n.º 1, n.º 5, n.º 6 (vigor 1900-01-01). A registration survey takes place
before the first registration, on reclassification, or on transfer from an overseas office, unless the vessel is
unpowered, ≤ 10 t, built or modified in the metropole and meant for local traffic or fishing (then only if the
owner, disagreeing with the authority, requests it). -/
def art159_surveyRequired (trigger motor : Bool) (gt : CentiT) (metropole localUse ownerRequests : Bool) : Bool :=
  trigger && (!( !motor && decide (gt ≤ 1000) && metropole && localUse) || ownerRequests)

/-! ## Article 175 — moored or anchored vessels -/

/-- Source: DL 265/1972 [decreto] art. 175 n.º 1 (vigor 1900-01-01). A moored / anchored vessel may tow at most one
vessel astern, with a tow shorter than 14 m, and may not have more vessels alongside than its moorings can bear. -/
def art175_compliant (vesselsInTow towLengthCm : Nat) (alongsideBearable : Bool) : Bool :=
  decide (vesselsInTow ≤ 1) && (vesselsInTow == 0 || decide (towLengthCm < 1400)) && alongsideBearable

/-- Source: DL 265/1972 [decreto] art. 175 n.º 3, n.º 4 (vigor 1900-01-01). Duty to cast off urgently when validly
ordered (by the authority, or by the master in the presence of two witnesses), save force majeure. -/
def art175_mustCastOff (byAuthority : Bool) (witnesses : Nat) (forceMajeure : Bool) : Bool :=
  (byAuthority || decide (2 ≤ witnesses)) && !forceMajeure

/-! ## Articles 194, 199, 200 — lost anchors -/

/-- Source: DL 265/1972 [decreto] art. 194 n.º 1, n.º 4 (vigor 1900-01-01). The loss is reported in writing within
eight days; a found anchor whose loss was not so reported belongs to the State. -/
def art194_reportedInTime (loss report : Date) (inWriting : Bool) : Bool :=
  inWriting && onOrBefore report (loss.addDays 8)

/-- Source: DL 265/1972 [decreto] art. 199 n.º 1 (vigor 1900-01-01). Finder's share × 3: one third of the value
after deducting expenses (reading A). -/
def finderShare3 (value expenses : Int) : Int := value - expenses

/-- Source: DL 265/1972 [decreto] art. 199 n.º 1 (vigor 1900-01-01). Reading B × 3: one third of the value, minus the
expenses. -/
def finderShare3Alt (value expenses : Int) : Int := value - 3 * expenses

theorem art199_readings_differ (v e : Int) : finderShare3 v e - finderShare3Alt v e = 2 * e := by
  unfold finderShare3 finderShare3Alt; omega

/-- Source: DL 265/1972 [decreto] art. 199 n.º 2 (vigor 1900-01-01). Number of valuation experts: one, three if the
finder or the owner disagrees. -/
def art199_experts (disagreement : Bool) : Nat := if disagreement then 3 else 1

/-- Source: DL 265/1972 [decreto] art. 199 n.º 3, art. 200 n.º 1 (vigor 1900-01-01). The owner loses the anchor to
the State if he has not paid the finder's amount and expenses within 90 days. -/
def art200_forfeited (start today : Date) (paid : Bool) : Bool := !paid && after today (start.addDays 90)

/-- Source: DL 265/1972 [decreto] art. 200 n.º 1 (vigor 1900-01-01). On forfeiture the State pays the finder within
60 days. -/
def art200_stateDeadline (forfeiture : Date) : Date := forfeiture.addDays 60

end Law.Acts.DL_265_1972.P013
