import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Lei 11/2011 (vehicle inspection centres): inspector licence (ITV), training entities, coimas

## Articles formalized
18-B (access requirements: national route n.º 1, foreign route n.os 2 and 3, category-B entitlement n.º 4,
training limited to driveable categories n.º 5), 18-C (idoneidade: listed crimes, rehabilitation after three years,
IMT justified assessment, sanction measure), 18-D (Tipo I / Tipo II requirements), 18-F (five-year validity,
renewal requirements and window), 18-G (suspension and cancellation), 20 (managers and directors: qualifications,
accumulation of functions, 48-hour communication, two-year bar), 20-B (20-day communication), 20-E (10-day
communication), 20-F (60-day cure, suspension, caducidade), 20-G (duties, five-year retention), 20-I n.º 2
(non-recognition of uncommunicated courses), 26 (coima frames n.os 5, 7, 10), 27 (accessory suspension), 29 (split
of coima proceeds), 38 (entry into force).

## Modelling choices and readings
* Judgment facts (relevant knowledge, "formação adequada", IMT's "de forma justificada" assessment, whether a gap
  "condicione a qualidade da formação") are `Bool` inputs.
* Art. 18-B n.º 1 d) "três anos de experiência documentada ou equivalente como mentoria ou estudos documentados e
  formação adequada" is read as (≥ 3 years of experience ∨ equivalent) ∧ adequate training.
* Art. 18-C n.º 3: rehabilitation is automatic three years after the sentence has been served (`addYears` of the
  Código Civil, art. 279 c)). Rehabilitation, or the IMT's justified assessment, each restore idoneidade; a running
  prohibition/suspension measure (n.º 5) excludes it regardless (`art18C_measure_overrides`).
* Art. 18-F / 18-G: all periods are counted from the issue date of the licence with `addMonths`, so the renewal
  window "nos seis meses que antecedem o termo da validade … e até dois anos após o fim da validade" is
  [issue + 54 months, issue + 84 months]; suspension runs from expiry (issue + 60 months) until renewal; the licence
  is cancelled once suspended "há mais de 2 anos", i.e. after issue + 84 months. After expiry, a licence is always
  in exactly one of "still renewable" / "cancelled" (`art18F_18G_partition`): no gap, no overlap.
* Art. 27 n.º 2 "cinco infrações … no decurso de dois anos consecutivos" is read as: at least five definitive
  infractions whose dates all fall within a window [d, d + 2 years) starting at one of them.
* Art. 26 n.º 10: both bounds halved for attempt and negligence. Amounts in cents.
* Art. 29 rates in milli-percent; the split is exact (`art29_split_exact`).
* Art. 38: publication 2011-04-26 (DB header); 90 days later is 2011-07-25 (`art38_vigor_value`).

## Notes (not findings)
* The DB text of art. 18-F also carries the full text of art. 18-G (DB artefact); 18-G is encoded once.
* Art. 26 n.º 8 refers to "alíneas d) a j) do n.º 2", but n.º 2 is "[Revogado.]"; n.º 8 therefore has no object,
  and the reference to n.º 8 in art. 27 n.º 2 is likewise empty. The co-participation rule is dead, not
  contradictory: the remaining inspector offences (n.º 5) still feed art. 27 n.º 2.
* Art. 27 n.º 3 caps "a interdição do exercício da atividade", which no remaining paragraph provides (n.º 1 is
  revoked); harmless.
* Art. 20-E n.º 2 and art. 20-G f) state the same 10-day duty (redundancy).
* Art. 18-F n.º 2 a) requires for renewal only 18-B n.º 1 b) and c), while 18-G n.º 2 b) cancels when "algum dos
  requisitos previstos no artigo 18.º-B" fails; a) and d) are past qualifications that cannot be lost, so no
  practical conflict.
* Art. 18-B n.º 5 with n.º 1 b): a national-route candidate always holds category B, so the category-B training of
  n.º 4 is always open to them (`art18B_national_can_train_B`).

## Findings
None.

## Left out
Art. 18-B n.º 1 a) i) to ix) (list of knowledge areas: one Bool); art. 20 n.os 1, 2, 3 (organisational duties,
modelled only as the qualifications and accumulation rules); art. 20-B n.º 1, 20-E n.º 1, 20-G a) to e) except
the five-year retention, 20-I n.os 1, 3 to 5 (organisational); art. 26 n.º 9 (no prejudice to civil/criminal
liability).
-/

namespace Law.Acts.Lei_11_2011.P007

open Law
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## Art. 18-B — access to the profession -/

/-- Vehicle categories relevant to training (only B is named by the statute). -/
inductive Category | B | other (code : Nat)
  deriving DecidableEq, Repr

structure NationalCandidate where
  secondary12 : Bool            -- 12.º ano or equivalent
  vehicleKnowledge : Bool       -- relevant knowledge in areas i) to ix) (judgment)
  licenceB : Bool               -- valid category B driving licence
  idoneo : Bool                 -- per art. 18-C
  experienceYears : Nat         -- documented experience
  equivalentMentoring : Bool    -- "ou equivalente como mentoria ou estudos documentados"
  adequateTraining : Bool       -- "formação adequada" (judgment)

/-- Source: Lei 11/2011 [corpo] art. 18-B n.º 1 (vigor 1900-01-01). Cumulative requirements a) to d) for the ITV
licence (national route). -/
def art18B_national (c : NationalCandidate) : Bool :=
  c.secondary12 && c.vehicleKnowledge && c.licenceB && c.idoneo &&
  (decide (3 ≤ c.experienceYears) || c.equivalentMentoring) && c.adequateTraining

inductive Origin | euMemberState | thirdCountry
  deriving DecidableEq, Repr

structure ForeignCandidate where
  origin : Origin
  residentInPortugal : Bool
  validHomeTitle : Bool        -- title from country of origin enabling vehicle inspection
  portugueseB2 : Bool          -- n.º 3 a) certificate, B2 QECRL
  specificTraining : Bool      -- n.º 3 b) specific training for the category
  accessExamPassed : Bool      -- n.º 3 c)

/-- Source: Lei 11/2011 [corpo] art. 18-B n.º 2 (vigor 1900-01-01) with n.º 3 a) to c): foreign titleholders
resident in Portugal; third-country nationals must also pass the access exam (dispensed from initial training). -/
def art18B_foreign (c : ForeignCandidate) : Bool :=
  c.residentInPortugal && c.validHomeTitle && c.portugueseB2 && c.specificTraining &&
  (match c.origin with
   | .euMemberState => true
   | .thirdCountry => c.accessExamPassed)

/-- Source: Lei 11/2011 [corpo] art. 18-B n.º 4 (vigor 1900-01-01). Completing initial training and passing the
access exam qualifies for periodic inspections of category B vehicles. -/
def art18B_qualifiedForB (initialTrainingPassed accessExamPassed : Bool) : Bool :=
  initialTrainingPassed && accessExamPassed

/-- Source: Lei 11/2011 [corpo] art. 18-B n.º 5 (vigor 1900-01-01). Training only for categories the candidate
is entitled to drive. -/
def art18B_mayAttendTraining (canDrive : Category → Bool) (cat : Category) : Bool := canDrive cat

/-- The third-country route is never easier than the EU route: same facts, origin changed to EU, still passes. -/
theorem art18B_thirdCountry_stricter (c : ForeignCandidate) (h : c.origin = .thirdCountry)
    (hp : art18B_foreign c = true) : art18B_foreign { c with origin := .euMemberState } = true := by
  cases c; subst h; simp_all [art18B_foreign]

/-- Holding the category B licence (n.º 1 b)) opens category-B training under n.º 5. -/
theorem art18B_national_can_train_B (c : NationalCandidate) (canDrive : Category → Bool)
    (hdrive : c.licenceB = true → canDrive .B = true) (h : art18B_national c = true) :
    art18B_mayAttendTraining canDrive .B = true := by
  simp [art18B_national] at h
  exact hdrive h.1.1.1.2

/-! ## Art. 18-C — idoneidade -/

/-- Crimes considered by n.º 1; forgery counts only if it concerns technical notation. -/
inductive Crime | forgery (technicalNotation : Bool) | corruption | embezzlement | other
  deriving DecidableEq, Repr

/-- Source: Lei 11/2011 [corpo] art. 18-C n.º 1 (vigor 1900-01-01). Crimes whose final conviction excludes
idoneidade. -/
def art18C_listed : Crime → Bool
  | .forgery t => t
  | .corruption => true
  | .embezzlement => true
  | .other => false

structure Record where
  conviction : Option (Crime × Date)   -- final conviction and date the sentence was fully served
  imtJustified : Bool                  -- n.º 2: IMT's justified assessment (judgment)
  underMeasure : Bool                  -- n.º 5: running prohibition/suspension measure

/-- Source: Lei 11/2011 [corpo] art. 18-C n.º 3 (vigor 1900-01-01). Rehabilitation three years after the
sentence has been served. -/
def art18C_rehabilitated (served now : Date) : Bool := decide (addYears served 3 ≤ now)

/-- Source: Lei 11/2011 [corpo] art. 18-C n.º 1 (vigor 1900-01-01) with n.os 2, 3 and 5: idoneidade at `now`. -/
def art18C_idoneo (r : Record) (now : Date) : Bool :=
  !r.underMeasure &&
  (match r.conviction with
   | none => true
   | some (c, served) => !art18C_listed c || art18C_rehabilitated served now || r.imtJustified)

theorem art18C_measure_overrides (r : Record) (now : Date) (h : r.underMeasure = true) :
    art18C_idoneo r now = false := by
  simp [art18C_idoneo, h]

/-- Rehabilitation needs no IMT assessment. -/
theorem art18C_rehabilitation_automatic (c : Crime) (served now : Date)
    (h : addYears served 3 ≤ now) :
    art18C_idoneo ⟨some (c, served), false, false⟩ now = true := by
  simp [art18C_idoneo, art18C_rehabilitated, h]

/-! ## Art. 18-D — Tipo I and Tipo II -/

structure TrainingRecord where
  initialQualificationTipoI : Bool
  initialTrainingTipoII : Bool
  examPassed : Bool              -- exam of art. 18-E n.º 7
  specificTrainingForCategory : Bool
  holdsTipoI : Bool
  yearsAsInspectorInCategory : Nat

/-- Source: Lei 11/2011 [corpo] art. 18-D n.º 1 (vigor 1900-01-01). Requirements for Tipo I inspections. -/
def art18D_tipoI (t : TrainingRecord) : Bool :=
  t.initialQualificationTipoI && t.examPassed && t.specificTrainingForCategory

/-- Source: Lei 11/2011 [corpo] art. 18-D n.º 2 (vigor 1900-01-01). Requirements for Tipo II inspections. -/
def art18D_tipoII (t : TrainingRecord) : Bool :=
  t.holdsTipoI && decide (2 ≤ t.yearsAsInspectorInCategory) && t.initialTrainingTipoII && t.examPassed &&
  t.specificTrainingForCategory

theorem art18D_tipoII_needs_two_years (t : TrainingRecord) (h : art18D_tipoII t = true) :
    t.holdsTipoI = true ∧ 2 ≤ t.yearsAsInspectorInCategory := by
  simp [art18D_tipoII] at h; exact ⟨h.1.1.1.1, h.1.1.1.2⟩

/-! ## Art. 18-F / 18-G — validity, renewal, suspension, cancellation -/

/-- Source: Lei 11/2011 [corpo] art. 18-F n.º 1 (vigor 1900-01-01). Expiry: five years after issue
(renewable for equal periods). -/
def art18F_expiry (issue : Date) : Date := addMonths issue 60

/-- Source: Lei 11/2011 [corpo] art. 18-F n.º 3 (vigor 1900-01-01). Renewal window: six months before expiry up
to two years after expiry. -/
def art18F_inWindow (issue now : Date) : Bool :=
  decide (addMonths issue 54 ≤ now) && decide (now ≤ addMonths issue 84)

/-- Source: Lei 11/2011 [corpo] art. 18-F n.º 2 (vigor 1900-01-01). Renewal: 18-B n.º 1 b) and c) still met,
update training attended, and request within the window of n.º 3. -/
def art18F_renewable (issue now : Date) (licenceB idoneo updateTraining : Bool) : Bool :=
  licenceB && idoneo && updateTraining && art18F_inWindow issue now

/-- Source: Lei 11/2011 [corpo] art. 18-G n.º 1 (vigor 1900-01-01). Suspended (and barred from practice) from
expiry while not renewed. -/
def art18G_suspended (issue now : Date) (renewed : Bool) : Bool :=
  !renewed && decide (art18F_expiry issue ≤ now)

/-- Source: Lei 11/2011 [corpo] art. 18-G n.º 2 (vigor 1900-01-01). Cancelled when suspended for more than two
years (a) or when any 18-B requirement fails (b). -/
def art18G_cancelled (issue now : Date) (renewed : Bool) (meets18B : Bool) : Bool :=
  (art18G_suspended issue now renewed && decide (addMonths issue 84 < now)) || !meets18B

/-- After expiry and without renewal, a holder meeting 18-B is either still inside the renewal window or
cancelled, never both and never neither. -/
theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- `addMonths` is monotone in the number of months (date order by key). -/
theorem addMonths_key_mono (t : Date) (a b : Nat) (hab : a ≤ b) :
    (addMonths t a).key ≤ (addMonths t b).key := by
  rcases Nat.lt_or_ge a b with h | h
  · simp only [addMonths, Date.key]
    generalize Civil.GeralObrigacoes.monthIndex t = n
    have h1 := daysInMonth_le_31 ((n + a) / 12) ((n + a) % 12 + 1)
    have h2 := Nat.min_le_right t.d (Date.daysInMonth ((n + a) / 12) ((n + a) % 12 + 1))
    generalize min t.d (Date.daysInMonth ((n + a) / 12) ((n + a) % 12 + 1)) = x at *
    generalize min t.d (Date.daysInMonth ((n + b) / 12) ((n + b) % 12 + 1)) = z at *
    omega
  · have : a = b := by omega
    subst this; exact Nat.le_refl _

/-- After expiry and without renewal, a holder meeting 18-B is either still inside the renewal window or
cancelled, never both and never neither. -/
theorem art18F_18G_partition (issue now : Date) (h : art18F_expiry issue ≤ now) :
    (art18F_inWindow issue now = true) ≠ (art18G_cancelled issue now false true = true) := by
  have h54 := addMonths_key_mono issue 54 60 (by omega)
  have h' : (addMonths issue 60).key ≤ now.key := h
  simp only [art18F_inWindow, art18G_cancelled, art18G_suspended, art18F_expiry, Bool.not_false,
    Bool.true_and, Bool.not_true, Bool.or_false, Bool.and_eq_true, decide_eq_true_eq]
  intro heq
  by_cases hc : now ≤ addMonths issue 84
  · have hw : addMonths issue 54 ≤ now ∧ now ≤ addMonths issue 84 :=
      ⟨show (addMonths issue 54).key ≤ now.key by omega, hc⟩
    rw [heq] at hw
    exact absurd (show now.key ≤ (addMonths issue 84).key from hc) (Nat.not_le.mpr hw.2)
  · have hk : addMonths issue 60 ≤ now ∧ addMonths issue 84 < now :=
      ⟨h, Nat.lt_of_not_le hc⟩
    rw [← heq] at hk
    exact hc hk.2

/-! ## Art. 20 — management of inspection centres -/

/-- Source: Lei 11/2011 [corpo] art. 20 n.º 4 (vigor 1900-01-01). Qualification of the quality and technical
directors: mechanical-area degree, or at least six years of proven experience in the post. -/
def art20_directorQualified (mechanicalDegree : Bool) (yearsInPost : Nat) : Bool :=
  mechanicalDegree || decide (6 ≤ yearsInPost)

inductive Role | manager | technicalDirector | qualityDirector
  deriving DecidableEq, Repr

/-- Source: Lei 11/2011 [corpo] art. 20 n.º 5 (vigor 1900-01-01) and n.º 6: which two roles may be held by one
person. All three only with a single centre; quality director + manager always. -/
def art20_mayAccumulate (centres : Nat) (r1 r2 : Role) : Bool :=
  r1 == r2 ||
  (match r1, r2 with
   | .qualityDirector, .manager | .manager, .qualityDirector => true
   | _, _ => centres == 1)

theorem art20_technical_director_cannot_accumulate_multi (centres : Nat) (h : centres ≠ 1) (r : Role)
    (hr : r ≠ .technicalDirector) :
    art20_mayAccumulate centres .technicalDirector r = false := by
  cases r <;> simp_all [art20_mayAccumulate]

/-- Source: Lei 11/2011 [corpo] art. 20 n.º 8 (vigor 1900-01-01). Designation of the technical director and
substitute communicated to IMT within 48 hours. -/
def art20_communicationTimely (hoursElapsed : Nat) : Bool := decide (hoursElapsed ≤ 48)

/-- Source: Lei 11/2011 [corpo] art. 20 n.º 9 (vigor 1900-01-01). Two-year bar on designation as technical
director elsewhere, when the contract was resolved under art. 12 for the entity's breach and the director was
shown responsible. -/
def art20_barred (resolvedForBreach shownResponsible : Bool) (resolution designation : Date) : Bool :=
  resolvedForBreach && shownResponsible && decide (designation < addYears resolution 2)

/-! ## Art. 20-B, 20-E, 20-F, 20-G, 20-I — training entities -/

/-- Source: Lei 11/2011 [corpo] art. 20-B n.º 2 (vigor 1900-01-01). IMT communicates the certification within 20
days of issuing the certificate. -/
def art20B_timely (daysAfterCertificate : Nat) : Bool := decide (daysAfterCertificate ≤ 20)

/-- Source: Lei 11/2011 [corpo] art. 20-E n.º 2 (vigor 1900-01-01). Changes to certification requirements
communicated within 10 days. Source: Lei 11/2011 [corpo] art. 20-G f) (vigor 1900-01-01). Same duty. -/
def art20E_changeCommunicated (daysAfterChange : Nat) : Bool := decide (daysAfterChange ≤ 10)

/-- Outcome of a supervening lack of a certification requirement. -/
inductive CertStatus | active | suspended | lapsed
  deriving DecidableEq, Repr

/-- Source: Lei 11/2011 [corpo] art. 20-F n.º 1 (vigor 1900-01-01) with n.os 2 and 3: 60 days to cure; IMT may
suspend during that period if training quality is affected; uncured after 60 days, the certification lapses. -/
def art20F_status (daysSinceLack : Nat) (cured : Bool) (qualityAffected imtSuspends : Bool) : CertStatus :=
  if cured then .active
  else if 60 < daysSinceLack then .lapsed
  else if qualityAffected && imtSuspends then .suspended
  else .active

theorem art20F_no_suspension_unless_quality (d : Nat) (s : Bool) :
    art20F_status d false false s ≠ .suspended := by
  unfold art20F_status; split <;> (try split) <;> simp

/-- Source: Lei 11/2011 [corpo] art. 20-G e) (vigor 1900-01-01). Records of training actions and trainee files
kept for five years. -/
def art20G_mustStillKeep (actionDate now : Date) : Bool := decide (now < addYears actionDate 5)

/-- Source: Lei 11/2011 [corpo] art. 20-I n.º 2 (vigor 1900-01-01). An uncommunicated course (or change) is not
recognised, totally or partially (the extent is left to IMT). -/
def art20I_fullyRecognised (communicated : Bool) : Bool := communicated

/-! ## Art. 26, 27, 29 — coimas -/

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

inductive Offence
  | inspectorDuties19        -- n.º 5 a)
  | inspectorDeficiency      -- n.º 5 b)
  | trainer (a : Bool)       -- n.º 7 a) to d); `a` = pessoa coletiva
  deriving DecidableEq, Repr

/-- Source: Lei 11/2011 [corpo] art. 26 n.º 5 (vigor 2026-10-01) and n.º 7: coima frames (cents). -/
def art26_frame : Offence → Frame
  | .inspectorDuties19 => ⟨75000, 200000⟩
  | .inspectorDeficiency => ⟨60000, 200000⟩
  | .trainer false => ⟨100000, 300000⟩
  | .trainer true => ⟨200000, 600000⟩

/-- Source: Lei 11/2011 [corpo] art. 26 n.º 10 (vigor 2026-10-01). Attempt and negligence always punishable, both
limits halved. -/
def art26_applicable (o : Offence) (attemptOrNegligence : Bool) : Frame :=
  let f := art26_frame o
  if attemptOrNegligence then ⟨f.min / 2, f.max / 2⟩ else f

theorem art26_frames_nonempty (o : Offence) (b : Bool) :
    (art26_applicable o b).min < (art26_applicable o b).max := by
  cases o <;> (try rename_i x; cases x) <;> cases b <;> decide

/-- Halving is exact on every frame (no rounding issue). -/
theorem art26_halving_exact (o : Offence) :
    2 * (art26_applicable o true).min = (art26_frame o).min ∧
    2 * (art26_applicable o true).max = (art26_frame o).max := by
  cases o <;> (try rename_i x; cases x) <;> decide

/-- Source: Lei 11/2011 [corpo] art. 27 n.º 2 (vigor 2026-10-01). Accessory suspension of the inspector licence
available when at least five definitive infractions fall within two consecutive years. -/
def art27_suspensionAvailable (infractions : List Date) : Bool :=
  infractions.any fun d =>
    decide (5 ≤ (infractions.filter fun e => decide (d ≤ e) && decide (e < addYears d 2)).length)

/-- Source: Lei 11/2011 [corpo] art. 27 n.º 3 (vigor 2026-10-01). Interdiction / suspension last at most two
years (24 months). -/
def art27_durationLawful (months : Nat) : Bool := decide (months ≤ 24)

theorem art27_needs_five (l : List Date) (h : l.length < 5) : art27_suspensionAvailable l = false := by
  unfold art27_suspensionAvailable
  rw [List.any_eq_false]
  intro d _
  have := List.length_filter_le (fun e => decide (d ≤ e) && decide (e < addYears d 2)) l
  simp; omega

/-- Source: Lei 11/2011 [corpo] art. 29 (vigor 2023-12-30). Split of coima proceeds: IMT 20 %, enforcing entity
20 %, State 60 % (milli-percent). -/
def art29_shares : Rate × Rate × Rate := (20000, 20000, 60000)

theorem art29_split_exact (x : Cents) :
    scaled x art29_shares.1 + scaled x art29_shares.2.1 + scaled x art29_shares.2.2 = scaled x 100000 := by
  simp only [scaled, art29_shares]; unfold Cents Rate at *; omega

/-! ## Art. 38 — entry into force -/

/-- Publication date (DB header of Lei 11/2011). -/
def publication : Date := ⟨2011, 4, 26⟩

/-- Source: Lei 11/2011 [corpo] art. 38 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def art38_vigor : Date := Date.addDays publication 90

theorem art38_vigor_value : art38_vigor = ⟨2011, 7, 25⟩ := by decide +kernel

end Law.Acts.Lei_11_2011.P007
