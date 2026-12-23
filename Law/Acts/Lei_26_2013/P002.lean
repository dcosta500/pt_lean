import Law.Common
import Law.Prazos.Counting

/-!
# Lei 26/2013 (uso sustentável dos produtos fitofarmacêuticos), batch 002: aerial application, risk indicators, national
# action plans, enforcement competence, offences and fine distribution

## Articles formalized (source: `Lei 26/2013 [decreto]`, consolidated text in `data/dre.sqlite3`)
Art. 39 (aerial-application request: lodging, tacit authorisation, emergency route), 42 (operator and pilot requirements,
10-year habilitation and renewal window, transitional rule), 46 (risk-mitigation measures), 47 (aerial-application records
and their retention), 50 n.º 4 (reporting deadline for risk indicators), 51 n.ºs 2 and 10 (integrated-protection date and
5-year review of the PAN), 54 (who instructs and who decides), 55 (classification of economic offences), 58 (environmental
offences: publicity and distribution of fines), 59 (aeronautical offences), 65 (duty to stop activity).

## Triaged (see `results/triage/Lei_26_2013_002.jsonl`)
Art. 57 (fine proceeds follow the RJCE: reference only) and art. 69 (transitional references to other portarias and a
duty on the legislator to revise a decree-law).

## Modelling choices and readings
* Working-day periods use `Law.Prazos.addC` over an arbitrary working-day predicate `c : Nat → Bool` over day numbers
  ("the k-th working day after s", start day excluded). Periods in plain "dias" are calendar-day additions.
* Art. 39 n.º 2: "com, pelo menos, três dias úteis de antecedência" counts back from the treatment:
  there are three working days from the day of the request, which counts, to the eve of the
  treatment. Art. 39 n.º 7: the DRAP is in time if it notifies on or before the 3rd working day
  after the day of entry; a later notification does not stop the tacit authorisation.
* Art. 39 n.ºs 2 and 7: for a treatment on a closed day, a request in time may still be waiting for
  the DRAP on that day (example after `tacit_window_closes_by_working_day_treatment`). The
  treatment then waits for the authorisation, and the applicant can ask earlier: a note, not a
  finding. For a treatment on a working day the window may close only at the end of that very day:
  for one on Wednesday 2026-03-18, a request of Friday the 13th is in time, and the three working
  days of the DRAP end on the 18th.
* Art. 39 n.º 8: the 3 days of the DGAV and the 2 days for notifying its decision (n.º 11) are plain calendar days.
* Facts left to judgment ("manifestamente impossível", "situações excecionais ... a avaliar em função das circunstâncias")
  are `Bool` inputs.
* Art. 42 n.º 3: the habilitation lasts from its start `s` up to (excluding) the 10th anniversary; the refresher training
  must fall in the "9.º ano", read as `[s+8 anos, s+9 anos)`; a renewal starts at the expiry of the previous period.
  Anniversaries are computed by adding years to the year field (a 29 February anniversary in a common year keeps the
  key 02-29, which orders before 03-01).
* Art. 46: the label distances/conditions can be stricter than the statutory minimum; the minimum of (a) is then the larger
  of the two. For the distances of (b), (c) and (e), `none` means no such object near the parcel. The wind condition of (c) is
  required whenever an isolated dwelling exists.
* Art. 47 n.º 2: "assinados por estes" is read as signed by the operator and by the client (the two holders of the copies).
  Retention "pelo menos" N years is read as: the record must still be kept at every date strictly before the N-th
  anniversary of the record.
* Art. 54: n.ºs 6 and 7 (offences of arts. 58 and 59) are read as overriding n.º 4 and n.º 5, which are keyed on the author of
  the auto, because they are keyed on the offence ("quando estejam em causa"). The decider is the entity that instructs,
  except that DRAP-instructed cases are decided by the director-geral of the DGAV (n.º 5).
  Art. 54 n.º 8 (autos by other entities are sent "às entidades neles mencionadas") does not say, for an economic offence
  noted by e.g. the DGAV or the GNR, whether ASAE (n.º 4) or the DRAP (n.º 5) receives it; `Art54.instructors` returns
  both candidates (`Art54.thirdParty_economic_two_paths`). This is an unresolved gap, recorded as a reading, not a finding.
* Art. 55: the coima frames come from the RJCE, which is not in this act; only the grave / muito grave classification is
  encoded. Offences are numbered by their letter: a = 1, ..., z = 26, aa = 27, bb = 28, cc = 29.
* Arts. 58 n.º 4 and 59 n.º 2: the statute does not say how cents are rounded; the 10 % and 30 % shares are rounded down
  and the State receives the remainder.
* Art. 65: the entry-into-force date is not in the article, so it is a parameter.

## Findings
None. (Art. 59 n.º 1 a) names only a licence and certification, while art. 42 n.º 1 also requires authorisation as aerial
applicator and n.º 2 requires a habilitated pilot; whether breaches of those two limbs are sanctioned elsewhere is not
decidable from this act. `Art59.licensedCertifiedButNotAuthorised` shows the narrow reading; not claimed as a finding.)

## Left out
Art. 39 n.º 4, 9 (annex content, optional opinions), art. 42 n.º 4 (mera comunicação prévia, encoded only as a predicate),
art. 50 n.ºs 1-3 and 5 and art. 51 n.ºs 1, 3-9 (planning and organisational duties of the DGAV and of the working group),
art. 55 n.ºs 3, 4, 6 (revoked) and n.º 7 (subsidiary RJCE), art. 58 n.ºs 2 and 5 (reference to Lei 50/2006).
-/

namespace Law.Acts.Lei_26_2013.P002

open Law
open Law.Prazos (addC addMonths)

/-- Working-day calendar: `c d = true` iff day number `d` is a working day. -/
abbrev Cal := Nat → Bool

/-- The same calendar date `k` years later (year field only). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

theorem addYears_mono (t : Date) {j k : Nat} (h : j ≤ k) : addYears t j ≤ addYears t k := by
  show (addYears t j).key ≤ (addYears t k).key
  simp only [Date.key, addYears]
  have : j * 10000 ≤ k * 10000 := Nat.mul_le_mul_right _ h
  omega

/-! ## Art. 39 — Pedido de aplicação aérea -/
namespace Art39

/-- Source: Lei 26/2013 [decreto] art. 39 n.º 1, 3, 4, 5 (vigor 1900-01-01). A request is well formed: one or more
treatments with the same product, crop/forest species and target; lodged with a competent DRAP (if several DRAP areas are
involved, with one of them, which informs the others) by the art. 64 n.º 1 means, with the annex V part B information; any
change of day or hour is lodged likewise. -/
structure Request where
  sameProduct : Bool
  sameCropOrSpecies : Bool
  sameTargetOrEffect : Bool
  lodgedWithCompetentDRAP : Bool
  severalDRAPAreas : Bool
  lodgedWithOneOfThem : Bool
  otherDRAPsInformed : Bool
  viaArt64Means : Bool
  annexVPartB : Bool
  changesViaArt64Means : Bool

def Request.wellFormed (r : Request) : Bool :=
  r.sameProduct && r.sameCropOrSpecies && r.sameTargetOrEffect && r.viaArt64Means && r.annexVPartB &&
  r.changesViaArt64Means &&
  (if r.severalDRAPAreas then r.lodgedWithOneOfThem && r.otherDRAPsInformed else r.lodgedWithCompetentDRAP)

/-- The request, lodged on day `req`, is timely for a treatment planned on day `treat` iff there
are at least three working days from `req`, which counts, to the eve of `treat` («com, pelo menos,
três dias úteis de antecedência relativamente aos tratamentos fitossanitários previstos»).

Source: Lei 26/2013 [decreto] art. 39 n.º 2 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def timely (c : Cal) (req treat : Nat) : Bool := decide (addC c (req - 1) 3 < treat)

/-- For a treatment on Wednesday 18 March 2026, a request on Sunday the 15th is too late and one on
Friday the 13th is in time. -/
example :
    let treat := Date.toDays ⟨2026, 3, 18⟩
    timely Law.Prazos.pt.biz (Date.toDays ⟨2026, 3, 15⟩) treat = false ∧
    timely Law.Prazos.pt.biz (Date.toDays ⟨2026, 3, 13⟩) treat = true := by decide +kernel

/-- Source: Lei 26/2013 [decreto] art. 39 n.º 7 (vigor 1900-01-01). With an approved PAA, a request entered on `entry` is
deemed authorised unless the DRAP notified its decision within three working days of the entry (`notifiedOn`, `none` =
never). Not available on the emergency route (n.º 8, see `emergencyRoute`). -/
def tacitlyAuthorised (c : Cal) (emergencyRoute paaApproved : Bool) (entry : Nat) (notifiedOn : Option Nat) : Bool :=
  !emergencyRoute && paaApproved &&
    (match notifiedOn with
     | none => true
     | some d => decide (addC c entry 3 < d))

/-- Source: Lei 26/2013 [decreto] art. 39 n.º 8 and 10 (vigor 1900-01-01). The emergency route to the DGAV is open only if
a prior PAA was manifestly impossible (judgment input) and the case is one of art. 44 n.º 3 or another genuinely
exceptional, unforeseen situation (judgment input). -/
def emergencyRouteOpen (paaManifestlyImpossible art44n3Case otherExceptionalSituation : Bool) : Bool :=
  paaManifestlyImpossible && (art44n3Case || otherExceptionalSituation)

/-- Source: Lei 26/2013 [decreto] art. 39 n.º 8 (vigor 1900-01-01). DGAV decision deadline: three (calendar) days after
the request on the emergency route. -/
def dgavDecisionDeadline (entry : Nat) : Nat := entry + 3

/-- Source: Lei 26/2013 [decreto] art. 39 n.º 11 (vigor 1900-01-01). The final DGAV decision is notified within two days. -/
def dgavNotificationDeadline (decisionDay : Nat) : Nat := decisionDay + 2

/-- Source: Lei 26/2013 [decreto] art. 39 n.º 6 (vigor 1900-01-01). The DRAP notifies its decision within two working days. -/
def drapNotificationDeadline (c : Cal) (decisionDay : Nat) : Nat := addC c decisionDay 2

/-- For a treatment on a working day, a timely request is deemed authorised at the latest on that
day: the tacit-authorisation window closes no later than the treatment day. -/
theorem tacit_window_closes_by_working_day_treatment (c : Cal) (req treat : Nat)
    (ht : c treat = true) (h : timely c req treat = true) : addC c req 3 ≤ treat := by
  simp only [timely, decide_eq_true_eq] at h
  have h1 : req ≤ addC c (req - 1) 1 := by
    have := Law.Prazos.addC_ge c (req - 1) 1; omega
  have h2 := Law.Prazos.addC_mono_s c h1 3
  rw [← Law.Prazos.addC_add, Nat.add_comm 1 3, Law.Prazos.addC_succ] at h2
  exact Nat.le_trans h2 (Law.Prazos.firstFrom_le_of c Law.Prazos.W _ treat h ht)

/-- On a closed day it can close later: a request on Wednesday 18 March 2026 is timely for a
treatment on Saturday the 21st, but the three working days of the DRAP end on Monday the 23rd. -/
example :
    let req := Date.toDays ⟨2026, 3, 18⟩
    timely Law.Prazos.pt.biz req (Date.toDays ⟨2026, 3, 21⟩) = true ∧
    addC Law.Prazos.pt.biz req 3 = Date.toDays ⟨2026, 3, 23⟩ := by decide +kernel

/-- The emergency route never produces tacit authorisation, whatever the DRAP did. -/
theorem emergency_never_tacit (c : Cal) (p : Bool) (e : Nat) (n : Option Nat) :
    tacitlyAuthorised c true p e n = false := by
  simp [tacitlyAuthorised]

/-- Silence of the DRAP on an ordinary approved request means authorisation. -/
theorem silence_is_consent (c : Cal) (e : Nat) :
    tacitlyAuthorised c false true e none = true := by
  simp [tacitlyAuthorised]

/-- A DRAP notification on the third working day is in time; on the next day it is not (cliff). -/
theorem notification_cliff (c : Cal) (e : Nat) :
    tacitlyAuthorised c false true e (some (addC c e 3)) = false ∧
    tacitlyAuthorised c false true e (some (addC c e 3 + 1)) = true := by
  simp [tacitlyAuthorised]

/-- Without an approved PAA there is no tacit authorisation (n.º 7 requires "PAA aprovado"). -/
theorem no_paa_no_tacit (c : Cal) (em : Bool) (e : Nat) (n : Option Nat) :
    tacitlyAuthorised c em false e n = false := by
  simp [tacitlyAuthorised]

end Art39

/-! ## Art. 42 — Operador aéreo agrícola e piloto agrícola -/
namespace Art42

/-- Source: Lei 26/2013 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Aerial application may be authorised only if carried
out by an operator that is licensed for aerial work, certified as air operator and authorised as aerial applicator. -/
structure Operator where
  licensedForAerialWork : Bool
  certifiedAirOperator : Bool
  authorisedAerialApplicator : Bool

def Operator.eligible (o : Operator) : Bool :=
  o.licensedForAerialWork && o.certifiedAirOperator && o.authorisedAerialApplicator

/-- Source: Lei 26/2013 [decreto] art. 42 n.º 2 and 5 (vigor 1900-01-01). The operator may use only a habilitated pilot with
the training recognised by INAC and DGAV; until 26 November 2015, while that training is not yet defined, the INAC
requirements apply instead. -/
def pilotAcceptable (d : Date) (habilitated trainingRecognised trainingDefined inacRequirementsMet : Bool) : Bool :=
  if d ≤ ⟨2015, 11, 26⟩ && !trainingDefined then inacRequirementsMet
  else habilitated && trainingRecognised

/-- Source: Lei 26/2013 [decreto] art. 42 n.º 4 (vigor 1900-01-01). A pilot from another EU/EEA state trained abroad must
file a mera comunicação prévia with INAC with proof of training under Directive 2009/128/CE. -/
def euPilotNotificationOk (fromEUorEEA qualifiedAbroad filed proofOfTraining : Bool) : Bool :=
  !(fromEUorEEA && qualifiedAbroad) || (filed && proofOfTraining)

/-- Source: Lei 26/2013 [decreto] art. 42 n.º 3 (vigor 1900-01-01). A habilitation period starting at `s` is valid up to
(excluding) the 10th anniversary. -/
def habilitationValid (s t : Date) : Bool := decide (s ≤ t ∧ t < addYears s 10)

/-- Source: Lei 26/2013 [decreto] art. 42 n.º 3 (vigor 1900-01-01). The refresher training must take place in the 9th year
of the habilitation (or of the last renewal): `[s+8 anos, s+9 anos)`. -/
def inRefresherWindow (s t : Date) : Bool := decide (addYears s 8 ≤ t ∧ t < addYears s 9)

/-- Source: Lei 26/2013 [decreto] art. 42 n.º 3 (vigor 1900-01-01). Renewal for an equal period: if the training done on
`t` falls in the 9th year and was passed ("com aproveitamento"), a new period starts at the expiry of the old one. -/
def renewedStart (s t : Date) (passed : Bool) : Option Date :=
  if inRefresherWindow s t && passed then some (addYears s 10) else none

/-- The refresher window lies wholly inside the validity period, with a year to spare before expiry. -/
theorem window_inside_validity (s t : Date) (h : inRefresherWindow s t = true) :
    habilitationValid s t = true ∧ addYears s 9 ≤ addYears s 10 := by
  simp only [inRefresherWindow, habilitationValid, decide_eq_true_eq] at *
  obtain ⟨h1, h2⟩ := h
  have e9 : (addYears s 9).key < (addYears s 10).key := by simp only [addYears, Date.key]; omega
  have l1 : (addYears s 8).key ≤ t.key := h1
  have l2 : t.key < (addYears s 9).key := h2
  have e8 : s.key ≤ (addYears s 8).key := by simp only [addYears, Date.key]; omega
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · exact Nat.le_trans e8 l1
  · exact Nat.lt_trans l2 e9
  · exact Nat.le_of_lt e9

/-- A pilot who skips the 9th-year training (trains in year 10 or later, or fails) cannot be renewed: training on the
expiry day itself is already too late. -/
theorem no_renewal_at_expiry (s : Date) : renewedStart s (addYears s 10) true = none := by
  have : inRefresherWindow s (addYears s 10) = false := by
    simp only [inRefresherWindow, decide_eq_false_iff_not]
    intro ⟨_, h⟩
    have : (addYears s 10).key < (addYears s 9).key := h
    simp only [addYears, Date.key] at this; omega
  simp [renewedStart, this]

/-- Successive refresher windows never overlap: the window of the renewed period starts after the one of the old period. -/
theorem windows_disjoint (s t t' : Date) (h : inRefresherWindow s t = true)
    (h' : inRefresherWindow (addYears s 10) t' = true) : t < t' := by
  simp only [inRefresherWindow, decide_eq_true_eq, addYears] at h h'
  obtain ⟨_, h2⟩ := h
  obtain ⟨h1', _⟩ := h'
  have a : t.key < (⟨s.y + 9, s.m, s.d⟩ : Date).key := h2
  have b : (⟨s.y + 10 + 8, s.m, s.d⟩ : Date).key ≤ t'.key := h1'
  show t.key < t'.key
  simp only [Date.key] at a b ⊢
  omega

end Art42

/-! ## Art. 46 — Redução do risco na aplicação aérea -/
namespace Art46

/-- A distance (metres) to the nearest object of some kind; `none` = there is no such object nearby. -/
abbrev Dist := Option Nat

/-- `atLeast o m`: the distance is absent or at least `m`. -/
def atLeast (o : Dist) (m : Nat) : Bool :=
  match o with
  | none => true
  | some d => decide (m ≤ d)

/-- The facts about one aerial application relevant to the mitigation measures. -/
structure Plan where
  followsLabel : Bool
  followsGoodPractices : Bool
  followsIntegratedProtection : Bool
  respectsWeather : Bool
  respectsCodesOfConduct : Bool
  waterProtectionZone : Dist
  labelWaterZone : Option Nat
  distToUrbanLeisureIndustrial : Dist
  distToIsolatedHousing : Dist
  windAwayFromHouses : Bool
  neighbourCropZone : Nat
  apiaryDistance : Dist
  drapConsultedOnApiaries : Bool
  beekeeperNoticeHours : Nat
  warningSignsHoursBefore : Nat
  warningSignsClear : Bool
  reentryIntervalRunning : Bool
  accessBlocked : Bool
  postersAlongPerimeter : Bool
  ppeIfEntry : Bool

/-- Source: Lei 26/2013 [decreto] art. 46 alínea a) (vigor 1900-01-01). Near watercourses: a protection zone of at least
20 m, or the label's zone if that is more restrictive. -/
def waterOk (p : Plan) : Bool :=
  atLeast p.waterProtectionZone (max 20 (p.labelWaterZone.getD 0))

/-- Source: Lei 26/2013 [decreto] art. 46 alínea b) (vigor 1900-01-01). At least 300 m between the treated area and urban,
leisure or industrial zones. -/
def urbanOk (p : Plan) : Bool := atLeast p.distToUrbanLeisureIndustrial 300

/-- Source: Lei 26/2013 [decreto] art. 46 alínea c) (vigor 1900-01-01). At least 50 m from isolated dwellings, and only if
the wind blows away from them. -/
def housingOk (p : Plan) : Bool :=
  atLeast p.distToIsolatedHousing 50 && (p.distToIsolatedHousing.isNone || p.windAwayFromHouses)

/-- Source: Lei 26/2013 [decreto] art. 46 alínea d) (vigor 1900-01-01). A 15 m protection zone to neighbouring crops. -/
def neighbourOk (p : Plan) : Bool := decide (15 ≤ p.neighbourCropZone)

/-- Source: Lei 26/2013 [decreto] art. 46 alínea e) (vigor 1900-01-01). The DRAP is consulted on apiary locations and, for
apiaries up to 1500 m from the parcel, beekeepers are told at least 24 h before the application. -/
def apiaryOk (p : Plan) : Bool :=
  p.drapConsultedOnApiaries &&
    (match p.apiaryDistance with
     | none => true
     | some d => decide (1500 < d) || decide (24 ≤ p.beekeeperNoticeHours))

/-- Source: Lei 26/2013 [decreto] art. 46 alínea f) (vigor 1900-01-01). Clear warning signs at least 24 h before. -/
def signsOk (p : Plan) : Bool := decide (24 ≤ p.warningSignsHoursBefore) && p.warningSignsClear

/-- Source: Lei 26/2013 [decreto] art. 46 alínea g) (vigor 1900-01-01). While a re-entry interval runs: access of people and
animals prevented, posters along the perimeter, and PPE for workers who must enter. -/
def reentryOk (p : Plan) : Bool :=
  !p.reentryIntervalRunning || (p.accessBlocked && p.postersAlongPerimeter && p.ppeIfEntry)

/-- Source: Lei 26/2013 [decreto] art. 46 corpo (vigor 1900-01-01). Aerial application complies iff the general duties
(label, good practice, integrated protection, weather, codes of conduct) and all of the measures a) to g) are met. -/
def compliant (p : Plan) : Bool :=
  p.followsLabel && p.followsGoodPractices && p.followsIntegratedProtection && p.respectsWeather &&
  p.respectsCodesOfConduct && waterOk p && urbanOk p && housingOk p && neighbourOk p && apiaryOk p && signsOk p &&
  reentryOk p

/-- A compliant application keeps at least 20 m from any watercourse. -/
theorem compliant_water_ge_20 (p : Plan) (h : compliant p = true) (d : Nat) (hd : p.waterProtectionZone = some d) :
    20 ≤ d := by
  simp only [compliant, Bool.and_eq_true, and_assoc] at h
  obtain ⟨_, _, _, _, _, this, _⟩ := h
  simp only [waterOk, atLeast, hd, decide_eq_true_eq] at this
  exact Nat.le_trans (Nat.le_max_left _ _) this

/-- Lowering the required beekeeper notice below 24 h while an apiary lies within 1500 m is non-compliant, but an apiary at
exactly 1500 m is still covered (boundary inclusive: "até 1500 m"). -/
theorem apiary_boundary (p : Plan) (h : p.drapConsultedOnApiaries = true) (h1 : p.apiaryDistance = some 1500)
    (h2 : p.beekeeperNoticeHours < 24) : apiaryOk p = false := by
  simp [apiaryOk, h, h1]
  omega

/-- The 300 m urban distance is stricter than the 50 m dwelling distance: a plan that is compliant is at least 300 m from
urban zones and at least 50 m from isolated dwellings, so 50 m only matters for dwellings outside urban zones. -/
theorem compliant_distances (p : Plan) (h : compliant p = true) (u : Nat)
    (hu : p.distToUrbanLeisureIndustrial = some u) : 300 ≤ u := by
  simp only [compliant, Bool.and_eq_true, and_assoc] at h
  obtain ⟨_, _, _, _, _, _, this, _⟩ := h
  simp only [urbanOk, atLeast, hu, decide_eq_true_eq] at this
  exact this

end Art46

/-! ## Art. 47 — Registo das aplicações aéreas -/
namespace Art47

/-- Source: Lei 26/2013 [decreto] art. 47 n.º 1 and 2 (vigor 1900-01-01). The operator has the DGAV-approved record sheet;
the pilot fills it in duplicate for every application, one copy for the operator and one for the client, signed. -/
structure Sheet where
  operatorHasApprovedSheet : Bool
  filledForEveryApplication : Bool
  inDuplicate : Bool
  operatorHoldsCopy : Bool
  clientHoldsCopy : Bool
  signedByOperator : Bool
  signedByClient : Bool

def Sheet.ok (s : Sheet) : Bool :=
  s.operatorHasApprovedSheet && s.filledForEveryApplication && s.inDuplicate && s.operatorHoldsCopy &&
  s.clientHoldsCopy && s.signedByOperator && s.signedByClient

/-- Source: Lei 26/2013 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Operator and client keep the records for at least three
years. -/
def operatorClientMustKeep (recorded now : Date) : Bool := decide (now < addYears recorded 3)

/-- Source: Lei 26/2013 [decreto] art. 47 n.º 4 (vigor 1900-01-01). DRAP and DGAV keep every request, authorised or not,
for at least five years. -/
def authoritiesMustKeep (lodged now : Date) : Bool := decide (now < addYears lodged 5)

/-- For a request lodged and recorded the same day, whenever the operator/client must still keep the record the
authorities must still keep the request: the authorities' retention is the longer one. -/
theorem authority_outlasts_operator (d now : Date) (hk : operatorClientMustKeep d now = true) :
    authoritiesMustKeep d now = true := by
  simp only [operatorClientMustKeep, authoritiesMustKeep, decide_eq_true_eq] at *
  have h2 : now.key < (addYears d 3).key := hk
  show now.key < (addYears d 5).key
  simp only [addYears, Date.key] at *
  omega

end Art47

/-! ## Art. 50 — Indicadores de risco (n.º 4) -/
namespace Art50

/-- Source: Lei 26/2013 [decreto] art. 50 n.º 4 (vigor 2019-11-30). The DGAV reports the harmonised risk indicators for
calendar year `y` to the Commission and Member States at the latest 20 months after the end of that year. -/
def reportDeadline (y : Nat) : Date := addMonths ⟨y, 12, 31⟩ 20

def reportInTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ reportDeadline y)

/-- The deadline for the indicators of year `y` is always 31 August of year `y + 2`. -/
theorem reportDeadline_eq (y : Nat) : reportDeadline y = ⟨y + 2, 8, 31⟩ := by
  simp [reportDeadline, addMonths, Date.daysInMonth]

end Art50

/-! ## Art. 51 — Planos de ação nacionais (n.ºs 2 and 10) -/
namespace Art51

/-- Source: Lei 26/2013 [decreto] art. 51 n.º 2 (vigor 1900-01-01). The PAN must ensure that the general principles of
integrated protection (annex II) are applied by all professional users from 1 January 2014. -/
def ipmMustApply (d : Date) : Bool := decide (⟨2014, 1, 1⟩ ≤ d)

/-- Source: Lei 26/2013 [decreto] art. 51 n.º 10 (vigor 1900-01-01). The PANs are reviewed at least every five years: a PAN
approved (or last reviewed) on `last` is overdue on `now` if no review took place by the fifth anniversary. -/
def reviewOverdue (last now : Date) (reviewedSince : Bool) : Bool :=
  !reviewedSince && decide (addYears last 5 < now)

theorem ipm_not_before_2014 : ipmMustApply ⟨2013, 12, 31⟩ = false ∧ ipmMustApply ⟨2014, 1, 1⟩ = true := by decide

/-- A review done at any time stops the PAN from being overdue; and with no review, it is overdue exactly after the fifth
anniversary (not on it). -/
theorem review_cliff (last : Date) :
    reviewOverdue last (addYears last 5) false = false ∧ reviewOverdue last ⟨last.y + 5, last.m, last.d + 1⟩ false = true := by
  simp only [reviewOverdue, addYears, Bool.not_false, Bool.true_and, decide_eq_false_iff_not, decide_eq_true_eq]
  constructor
  · intro h
    have : (⟨last.y + 5, last.m, last.d⟩ : Date).key < (⟨last.y + 5, last.m, last.d⟩ : Date).key := h
    omega
  · show (⟨last.y + 5, last.m, last.d⟩ : Date).key < (⟨last.y + 5, last.m, last.d + 1⟩ : Date).key
    simp only [Date.key]; omega

end Art51

/-! ## Art. 54 — Fiscalização, instrução e decisão -/
namespace Art54

inductive Authority | asae | dgav | drap | apa | inac | other
  deriving DecidableEq, Repr

/-- Which regime of offences the proceeding concerns (arts. 55, 58, 59). -/
inductive OffenceKind | economic | environmental | aeronautical
  deriving DecidableEq, Repr

/-- Source: Lei 26/2013 [decreto] art. 54 n.º 4 to 8 (vigor 2017-06-22). Entities that may instruct the proceeding: for
environmental offences the APA (n.º 6), for aeronautical offences INAC (n.º 7); for economic offences ASAE if ASAE drew up
the auto (n.º 4), the DRAP if the DRAP did (n.º 5), and if another entity did, either of the two, since n.º 8 only says that
the auto goes "às entidades neles mencionadas" (two candidates: see `thirdParty_economic_two_paths`). -/
def instructors (k : OffenceKind) (author : Authority) : List Authority :=
  match k with
  | .environmental => [.apa]
  | .aeronautical => [.inac]
  | .economic =>
    match author with
    | .asae => [.asae]
    | .drap => [.drap]
    | _ => [.asae, .drap]

/-- Source: Lei 26/2013 [decreto] art. 54 n.º 4 to 7 (vigor 2017-06-22). The decider: the instructing entity decides and
applies fines and accessory sanctions, except that cases instructed by a DRAP are decided by the director-geral of the DGAV. -/
def deciderOf : Authority → Authority
  | .drap => .dgav
  | a => a

def deciders (k : OffenceKind) (author : Authority) : List Authority :=
  (instructors k author).map deciderOf

/-- Source: Lei 26/2013 [decreto] art. 54 n.º 1 (vigor 2017-06-22). Entities with enforcement competence under the act. -/
def mayEnforce : Authority → Bool
  | .asae | .dgav | .drap | .apa | .inac => true
  | .other => false

/-- Environmental and aeronautical offences have a single competent entity whoever drew up the auto. -/
theorem single_path_for_special_offences (a : Authority) :
    instructors .environmental a = [.apa] ∧ instructors .aeronautical a = [.inac] := ⟨rfl, rfl⟩

/-- A DRAP auto on an economic offence is instructed by the DRAP but decided elsewhere (DGAV): instruction and decision are
separated only in this case. -/
theorem drap_separates_instruction_and_decision :
    instructors .economic .drap = [.drap] ∧ deciders .economic .drap = [.dgav] := ⟨rfl, rfl⟩

/-- An economic offence noted by an entity other than ASAE or the DRAP (e.g. DGAV, APA, INAC, police) has two candidate
instructors: the text does not choose between ASAE and the DRAP. -/
theorem thirdParty_economic_two_paths (a : Authority) (h1 : a ≠ .asae) (h2 : a ≠ .drap) :
    instructors .economic a = [.asae, .drap] := by
  cases a <;> simp_all [instructors]

end Art54

/-! ## Art. 55 — Contraordenações económicas -/
namespace Art55

inductive Severity | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: Lei 26/2013 [decreto] art. 55 n.º 1 and 2 (vigor 2021-07-28). Classification of the listed economic offences:
n.º 1 alíneas a) to n) (numbered 1 to 14) are grave; n.º 2 alíneas a) to cc) (numbered 1 to 29, with aa = 27, bb = 28,
cc = 29) are very grave; both are punishable under the RJCE (frames not in this act). -/
def classify (para letter : Nat) : Option Severity :=
  if para = 1 ∧ 1 ≤ letter ∧ letter ≤ 14 then some .grave
  else if para = 2 ∧ 1 ≤ letter ∧ letter ≤ 29 then some .muitoGrave
  else none

/-- Source: Lei 26/2013 [decreto] art. 55 n.º 5 (vigor 2021-07-28). Attempt and negligence are punishable under the RJCE. -/
inductive Form | consummated | attempt | negligent
  deriving DecidableEq, Repr

def punishable : Form → Bool
  | _ => true

/-- Source: Lei 26/2013 [decreto] art. 55 n.º 2 alínea j) (vigor 2021-07-28). Applying a product without proof of
habilitated-applicator identification is an offence only from 26 November 2015. -/
def offenceJ (d : Date) (hasIdentification : Bool) : Bool :=
  decide (⟨2015, 11, 26⟩ ≤ d) && !hasIdentification

/-- Source: Lei 26/2013 [decreto] art. 55 n.º 2 alíneas x) to cc) (vigor 2021-07-28). The aerial-application offences are all
very grave. -/
theorem aerial_offences_very_grave (l : Nat) (h1 : 24 ≤ l) (h2 : l ≤ 29) : classify 2 l = some .muitoGrave := by
  simp [classify]; omega

/-- The same letter means a grave offence in n.º 1 and a very grave one in n.º 2 (letters a to n exist in both lists), so the
classification is only meaningful together with the paragraph number. -/
theorem same_letter_different_class (l : Nat) (h1 : 1 ≤ l) (h2 : l ≤ 14) :
    classify 1 l = some .grave ∧ classify 2 l = some .muitoGrave := by
  constructor <;> simp [classify] <;> omega

theorem offenceJ_cliff : offenceJ ⟨2015, 11, 25⟩ false = false ∧ offenceJ ⟨2015, 11, 26⟩ false = true := by decide

end Art55

/-! ## Art. 58 and 59 — Distribution of fines; publicity -/
namespace Fines

/-- Distribution of the proceeds of a fine: 10 % to the entity that drew up the auto, 30 % to the agency (APA or INAC),
the remainder (60 %) to the State. Shares rounded down, State takes the rest. -/
structure Split where
  auto : Cents
  agency : Cents
  state : Cents

def split (total : Cents) : Split :=
  { auto := total * 10 / 100, agency := total * 30 / 100, state := total - total * 10 / 100 - total * 30 / 100 }

theorem split_sum (total : Cents) : (split total).auto + (split total).agency + (split total).state = total := by
  unfold split; dsimp only; simp only [Cents] at *; omega

theorem split_state_ge_60 (total : Cents) (h : 0 ≤ total) : total * 60 / 100 ≤ (split total).state := by
  unfold split; dsimp only; simp only [Cents] at *; omega

theorem split_nonneg (total : Cents) (h : 0 ≤ total) :
    0 ≤ (split total).auto ∧ 0 ≤ (split total).agency ∧ 0 ≤ (split total).state := by
  unfold split; dsimp only; simp only [Cents] at *; omega

end Fines

namespace Art58

/-- Source: Lei 26/2013 [decreto] art. 58 n.º 1 (vigor 2017-06-22). Grave environmental offences: breach of art. 32 n.º 8
or 9 (also for roads under art. 33 n.º 2), or of art. 33 n.º 1. -/
def isEnvironmentalOffence (breach32n8or9 breach33n1 : Bool) : Bool := breach32n8or9 || breach33n1

/-- Source: Lei 26/2013 [decreto] art. 58 n.º 4 (vigor 2017-06-22). Proceeds: 10 % auto-drawing entity, 30 % APA, 60 % State. -/
def distribute (fine : Cents) : Fines.Split := Fines.split fine

/-- Source: Lei 26/2013 [decreto] art. 58 n.º 3 (vigor 2017-06-22). Conviction for a grave environmental offence may be made
public iff the concrete fine exceeds half of the abstract maximum. -/
def publicityPermitted (fine maxFine : Cents) : Bool := decide (maxFine < 2 * fine)

/-- Half of the maximum (rounded down) is not enough; one cent more is. -/
theorem publicity_cliff (maxFine : Cents) :
    publicityPermitted (maxFine / 2) maxFine = false ∧ publicityPermitted (maxFine / 2 + 1) maxFine = true := by
  simp only [publicityPermitted, decide_eq_false_iff_not, decide_eq_true_eq, Cents] at *
  omega

theorem publicity_mono (maxFine f g : Cents) (h : f ≤ g) (hf : publicityPermitted f maxFine = true) :
    publicityPermitted g maxFine = true := by
  simp only [publicityPermitted, decide_eq_true_eq, Cents] at *; omega

end Art58

namespace Art59

/-- Source: Lei 26/2013 [decreto] art. 59 n.º 1 (vigor 1900-01-01). Very grave aeronautical offences: aerial application by
someone not licensed and certified for it (violating art. 42), and application with aircraft not duly certified (art. 43). -/
def offenceA (aerial licensed certified : Bool) : Bool := aerial && !(licensed && certified)

def offenceB (aerial aircraftCertified : Bool) : Bool := aerial && !aircraftCertified

/-- Source: Lei 26/2013 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Proceeds: 10 % auto-drawing entity, 30 % INAC, 60 % State. -/
def distribute (fine : Cents) : Fines.Split := Fines.split fine

/-- The art. 42 n.º 1 eligibility has a third limb (authorisation as aerial applicator) that art. 59 n.º 1 a) does not name:
an operator that is licensed and certified but not authorised is ineligible under art. 42 yet commits no offence under the
narrow, literal reading of art. 59 n.º 1 a). -/
theorem licensedCertifiedButNotAuthorised :
    Art42.Operator.eligible ⟨true, true, false⟩ = false ∧ offenceA true true true = false := by decide

end Art59

/-! ## Art. 65 — Dever de cessar a atividade de aplicação -/
namespace Art65

/-- Source: Lei 26/2013 [decreto] art. 65 (vigor 1900-01-01). Entities that do not hold, within one year of the act's entry
into force (`entry`, not stated in the article), the DGAV authorisation of art. 26 for applying products in urban, leisure
and road zones must stop that activity at once: from the day after the first anniversary, if there is no authorisation. -/
def mustCease (entry now : Date) (hasAuthorisation : Bool) : Bool :=
  !hasAuthorisation && decide (addYears entry 1 < now)

theorem authorisation_always_allows (entry now : Date) : mustCease entry now true = false := by
  simp [mustCease]

end Art65

end Law.Acts.Lei_26_2013.P002
