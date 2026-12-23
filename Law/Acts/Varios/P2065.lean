import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2065: public procurement for elderly-care pilots, renewable licensing, vehicle noise tests,
# small hydro in old mills, phytopharmaceutical applicators, units of measure, environmental licences,
# Porto VCI ban and CREP toll exemption, tourist hire vehicles, SSUP councils, certifying entities

## Articles formalized
* DL 100/2006 [corpo] art. único (exceptional procedures below the EU thresholds, until 2007-12-31).
* DL 288/2007 [corpo] art. 5 (favourable DIA → immediate establishment licence; RECAPE still required).
* DL 100/2009 [corpo] art. 4, DL 94/2021 [corpo] art. 4 (entry into force 20 / 90 days after publication).
* DL 230/2009 [corpo] art. 3 (evaluation five years after entry into force), art. 5 (publication of despachos).
* DL 19/2009 [decreto] art. 6 (noise measurements), art. 14 n.º 3 (verification every two years),
  art. 15 (control test until 2010-07-06; "not a new model").
* DL 49/2015 [decreto] art. 2 (cumulative conditions, ≤ 1 MVA), art. 5 (70-day decision, suspension, one request),
  art. 6 (renewal window, 90-day interoperability deadline, fallback means).
* DL 254/2015 [corpo] art. 2 (enrolment by 2016-05-31 authorises application), art. 3 (two-year card).
* DL 76/2020 [decreto] art. 8 (grave economic offence; 60/20/10/10 split of the coimas).
* DL 89/2025 [decreto] art. 6 (review requests for environmental licences; caducity).
* DL 155-A/2026 [corpo] art. 2 (VCI ban on heavy goods vehicles 07h00–21h00), art. 5 (CREP toll exemption).
* DR 41/1980 [corpo] art. 9 (five years of use from registration, extensions of at most one year).
* DR 68/1985 [decreto] art. 9, 11 (conselho geral: composition, mandates, quorum, casting vote),
  art. 12, 14 (conselho administrativo: composition, gratification, quorum, liability, signatures).
* DR 6/1993 [decreto] art. 3 (candidacy within 180 days of publication, documents).

## Modelling choices and readings
* Dates are `Law.Date`. "N dias após a publicação" is `addDays pub N` (publication day excluded, calendar days);
  the general rules on counting such periods were not read and are not applied. Months and years use
  `Law.Prazos.addMonths` (CC-style end on the corresponding day or month end).
* Entry-into-force dates not in the batch (DL 230/2009, DL 19/2009, DL 89/2025) are parameters.
* DL 19/2009 art. 6: sound levels in tenths of a dB(A). "dentro dos limites prescritos" = ≤ the admissible maximum.
  The four results "nessa posição" are the two of the first series on that side plus the two of the second series.
* DL 49/2015 art. 5: the counting regime of the 70 days is not stated; the deadline is modelled on counted days with
  suspended days removed, so any regime can be plugged in.
* DL 49/2015 art. 6 n.º 2 "no prazo de seis meses antes do respetivo termo": request date `d` with
  `mesesAntes term 6 ≤ d < term`.
* DL 155-A/2026 art. 2: times in minutes from midnight; "entre as 07h00 e as 21h00" read as the closed interval
  [07h00, 21h00]; "dias úteis" is an input. Habilitation under art. 3 (not in the batch) is a Bool input.
  Art. 5 "veículos pesados" is a Bool input (no weight is given in art. 5).
* DR 41/1980 art. 9: successive extensions are applied one after the other (`addMonths` is not additive).
* DR 68/1985: "maioria simples dos seus membros" = more than half of the legal membership (10 and 4 members).
  Art. 9 n.º 4 cites «alíneas d), e) e 1)»: the "1)" is read as f) (the list has no alínea 1)).
* DR 68/1985 art. 12 n.º 2: "arredondada para a centena de escudos imediatamente superior": reading A = round up
  to a multiple of 100 (`gratA`), reading B = the next multiple strictly above (`gratB`); they differ only when a fifth
  of the salary is already a multiple of 100 (`grat_readings_differ_iff`).
* DL 76/2020 art. 8 n.º 4: shares in milli-percent, exact (no rounding rule in the text).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Observations (not claimed as errors)
* `second_series_pass_needs_new`: DL 19/2009 art. 6 n.º 4: once the second series is triggered, passing requires both
  new measurements and the lower first-series measurement to be within the limit.
* `noise_gap_band`: a test result above the admissible maximum by at most 1 dB(A) triggers no second series; art. 6
  does not itself say whether the vehicle then passes (the pass criterion is outside the article).
* DL 254/2015 art. 2 n.º 3: «A inscrição …, até à data de 31 de maio de 2016, autoriza a aplicação»: reading A
  (the date limits the enrolment, the authorisation has no end) vs reading B (the authorisation lasts until that date).
  Under A an enrolled applicator who never attends keeps an open-ended authorisation, while one who passes module 1
  gets a two-year card (art. 3) (`enrol_outlasts_card_A`). Reading B removes this; not claimed as a finding.
* `art5_exempts_non_goods`: the CREP exemption (art. 5) does not require goods transport, so it reaches heavy vehicles
  that the VCI ban (art. 2) does not cover, e.g. three-axle coaches.
* DL 89/2025 art. 6: n.º 1 and n.º 2 partition the licences by age (`age_partition`); caducity (n.º 3) attaches
  only to the n.º 1 deadline; n.º 2 sets no own deadline here (it defers to art. 19.º-A).
* DR 68/1985 art. 9 does not give the mandate length of the alínea e) members; n.º 4 still extends it.
* DL 100/2006 art. único and DL 254/2015 art. 2, 3 are spent transitional rules (2007-12-31, 2016-05-31); they are
  formalized because they state decidable conditions.

## Left out
* DL 19/2009 art. 14 n.ºs 1–2 (pointers to UNECE R51 annexes), art. 15 n.ºs 2–3 (documents to send).
* DL 49/2015 art. 5 n.ºs 1–2, 5, art. 6 n.ºs 1, 4 (platforms, referral to the water-resources economic regime).
* DL 76/2020 art. 8 n.ºs 2–3 (competence); the coima frame of a grave economic offence (RJCE, not read).
* DR 68/1985 art. 11 n.ºs 2–4, 7; art. 12 n.ºs 3–4; art. 14 n.º 4, 7 (minutes, substitutes, non-voting staff).
* DR 41/1980 art. 9 n.º 1 and DL 254/2015 art. 2 n.º 1 (contents left to a despacho).
-/

namespace Law.Acts.Varios.P2065
open Law Law.Date
open Law.Prazos (addMonths mesesAntes)

/-! ## DL 100/2006 — exceptional procurement regime -/

/-- Procedures allowed by the exceptional regime. -/
inductive Proc | negociacao | consultaPrevia | ajusteDirecto | other
  deriving DecidableEq, Repr

/-- Source: DL 100/2006 [corpo] art. único (vigor 2007-01-13). Public works, goods and services contracts for the
pilot experiments of the Coordenação Nacional para a Saúde das Pessoas Idosas, with estimated cost (VAT excluded)
below the EU threshold, may use negotiation, prior consultation or direct award until 2007-12-31. -/
def dl100Allowed (forPilots : Bool) (costExVat euThreshold : Cents) (d : Date) (p : Proc) : Bool :=
  forPilots && decide (costExVat < euThreshold) && decide (d ≤ ⟨2007, 12, 31⟩) && p != Proc.other

/-- The regime is spent after 2007-12-31. -/
theorem dl100_spent (f : Bool) (c t : Cents) (p : Proc) (d : Date) (h : (⟨2007, 12, 31⟩ : Date) < d) :
    dl100Allowed f c t d p = false := by
  have : ¬ d ≤ ⟨2007, 12, 31⟩ := fun h' => absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [dl100Allowed, this]

/-! ## DL 288/2007 art. 5 — DIA and licences for renewable projects -/

inductive DIA | favoravel | condicionalmenteFavoravel | desfavoravel
  deriving DecidableEq, Repr
inductive Phase | estudoPrevio | anteprojecto | execucao
  deriving DecidableEq, Repr

/-- Source: DL 288/2007 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A favourable or conditionally favourable DIA on a
renewable-electricity project at estudo prévio / anteprojecto stage requires the immediate issue of the
establishment licence by the DGEG (conditioned on the RECAPE). -/
def establishmentLicenceDue (renewable : Bool) (ph : Phase) (dia : DIA) : Bool :=
  renewable && (ph == .estudoPrevio || ph == .anteprojecto) && dia != .desfavoravel

/-- Source: DL 288/2007 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Construction and exploration licences of those
projects require the verification of environmental conformity of the RECAPE, whatever the n.º 1 licence. -/
def constructionLicenceAllowed (recapeVerified : Bool) : Bool := recapeVerified

theorem establishment_not_construction (r : Bool) (ph : Phase) (dia : DIA) :
    establishmentLicenceDue r ph dia = true → constructionLicenceAllowed false = false := fun _ => rfl

/-! ## Entry into force (DL 100/2009, DL 94/2021) -/

/-- Source: DL 100/2009 [corpo] art. 4 (vigor 1900-01-01). Entry into force 20 days after publication
(DR of 2009-05-11). -/
def dl100_2009Entry : Date := addDays ⟨2009, 5, 11⟩ 20

/-- Source: DL 94/2021 [corpo] art. 4 (vigor 1900-01-01). Entry into force 90 days after publication
(DR of 2021-11-09). -/
def dl94_2021Entry : Date := addDays ⟨2021, 11, 9⟩ 90

example : dl100_2009Entry = ⟨2009, 5, 31⟩ := by decide
example : dl94_2021Entry = ⟨2022, 2, 7⟩ := by decide

/-! ## DL 230/2009 -/

/-- Source: DL 230/2009 [corpo] art. 3 (vigor 1900-01-01). The doctoral modalities are evaluated by the A3ES five
years after the entry into force (parameter `entry`). -/
def dl230EvaluationDate (entry : Date) : Date := addMonths entry 60

/-- Source: DL 230/2009 [corpo] art. 5 n.ºs 1–2 (vigor 1900-01-01). Equiparação a bolseiro despachos are never
published in the Diário da República; those lasting more than six months go on the institution's website. -/
def bolseiroPublishDR : Bool := false

/-- Source: DL 230/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Website publication iff the equiparação lasts more
than six months (end date after start + 6 months). -/
def bolseiroPublishWeb (start finish : Date) : Bool := decide (addMonths start 6 < finish)

/-! ## DL 19/2009 — noise of vehicles -/

/-- Source: DL 19/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Result of a measurement: reading minus 1 dB(A)
(tenths of dB). -/
def measResult (reading : Int) : Int := reading - 10

/-- Source: DL 19/2009 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Two consecutive measurements on the same side are
valid iff they differ by at most 2 dB(A). -/
def measValid (a b : Int) : Bool := decide (a - b ≤ 20 ∧ b - a ≤ 20)

/-- Source: DL 19/2009 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Test result = highest recorded level
(two results per side). -/
def testResult (l1 l2 r1 r2 : Int) : Int := max (max l1 l2) (max r1 r2)

/-- Source: DL 19/2009 [decreto] art. 6 n.º 4 (vigor 1900-01-01). A second series is due when the test result
exceeds the admissible maximum by more than 1 dB(A). -/
def secondSeriesDue (result limit : Int) : Bool := decide (result > limit + 10)

/-- Count of results within the limit. -/
def within (limit x : Int) : Nat := if x ≤ limit then 1 else 0

/-- Source: DL 19/2009 [decreto] art. 6 n.º 4 (vigor 1900-01-01). After the second series, three of the four
results at that position must be within the limit. -/
def secondSeriesPass (limit a1 a2 b1 b2 : Int) : Bool :=
  decide (within limit a1 + within limit a2 + within limit b1 + within limit b2 ≥ 3)

theorem second_series_pass_needs_new (L a1 a2 b1 b2 : Int) (h1 : a1 > L)
    (hp : secondSeriesPass L a1 a2 b1 b2 = true) : a2 ≤ L ∧ b1 ≤ L ∧ b2 ≤ L := by
  simp only [secondSeriesPass, within, decide_eq_true_eq] at hp
  have ha : ¬ a1 ≤ L := by omega
  simp only [ha, if_false] at hp
  by_cases x : a2 ≤ L <;> by_cases y : b1 ≤ L <;> by_cases z : b2 ≤ L <;> simp [x, y, z] at hp <;> omega

/-- A result above the limit by at most 1 dB(A) triggers no second series. -/
theorem noise_gap_band (L r : Int) (_h1 : L < r) (h2 : r ≤ L + 10) : secondSeriesDue r L = false := by
  simp [secondSeriesDue]; omega

/-- Source: DL 19/2009 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Conformity verifications: as a rule one every
two years (`exception` covers the "em regra" departures). -/
def nextVerification (last : Date) (exception : Bool) (other : Date) : Date :=
  if exception then other else addMonths last 24

/-- Source: DL 19/2009 [decreto] art. 15 n.ºs 1, 4 (vigor 1900-01-01). From the entry into force until 2010-07-06
a vehicle to be type-approved undergoes the annex 10 test of UNECE R51 for control only; extensions of existing
approvals are not affected. -/
def controlTestDue (entry d : Date) (isExtension : Bool) : Bool :=
  decide (entry ≤ d) && decide (d ≤ ⟨2010, 7, 6⟩) && !isExtension

/-- Source: DL 19/2009 [decreto] art. 15 n.º 5 (vigor 1900-01-01). A vehicle differing only in R51 points 2.2.1 and
2.2.2 is not a new model for the control process. -/
def newModelForControl (differs : Bool) (onlyIn221or222 : Bool) : Bool := differs && !onlyIn221or222

/-! ## DL 49/2015 — hydro in old mills -/

structure Mill where
  adaptationOfMill : Bool       -- a) mill / azenha / hydraulic infrastructure on private land, for hydro power
  usesPublicWater : Bool        -- b)
  noRegimeChange : Bool         -- c) no change of the fluvial regime, no new infrastructure, no damming
  powerKVA : Nat                -- d) installed power / injected into the RESP
  guaranteedTariff : Bool       -- e) remunerated by guaranteed regime or bonus tariff
  culturalOk : Bool             -- f) prior opinion or proof of consultation of the DGPC

/-- Source: DL 49/2015 [decreto] art. 2 n.º 1 a)–f) (vigor 1900-01-01). Cumulative conditions; d) power ≤ 1 MVA. -/
def millEligible (m : Mill) : Bool :=
  m.adaptationOfMill && m.usesPublicWater && m.noRegimeChange && decide (m.powerKVA ≤ 1000) &&
    !m.guaranteedTariff && m.culturalOk

theorem mill_power_cap (m : Mill) (h : millEligible m = true) : m.powerKVA ≤ 1000 := by
  simp [millEligible] at h; exact h.1.1.2

/-- Source: DL 49/2015 [decreto] art. 5 n.ºs 3–4 (vigor 1900-01-01). Decision within 70 days; counting is suspended
while additional elements requested from the applicant are pending; at most one such request. `elapsed` = counted
days since the application, `suspended` = counted days of suspension. -/
def millDecisionTimely (elapsed suspended requests : Nat) : Bool :=
  decide (requests ≤ 1) && decide (elapsed - suspended ≤ 70)

/-- Source: DL 49/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Renewal of the water-use licence may be requested within the
six months before its term, if the conditions are maintained. -/
def renewalRequestOk (d term : Date) (conditionsKept : Bool) : Bool :=
  conditionsKept && decide (mesesAntes term 6 ≤ d) && decide (d < term)

/-- Term on 31 August: the window opens on 28 February. -/
example :
    renewalRequestOk ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ true = true ∧
    renewalRequestOk ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ true = false := by decide

/-- Source: DL 49/2015 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Interoperability of the platforms within 90 days
of publication (DR of 2015-04-10). -/
def interopDeadline : Date := addDays ⟨2015, 4, 10⟩ 90

example : interopDeadline = ⟨2015, 7, 9⟩ := by decide

/-- Source: DL 49/2015 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Until interoperability, any other legally
suitable means may be used for requests and notifications. -/
def otherMeansAllowed (interopDone : Bool) : Bool := !interopDone

/-! ## DL 254/2015 — applicators of phytopharmaceutical products -/

def may31_2016 : Date := ⟨2016, 5, 31⟩

/-- Source: DL 254/2015 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Reading A: enrolment in the training by
2016-05-31 authorises application (and excludes the coimas of Lei 26/2013 art. 55 n.º 2 d), j)) from enrolment on,
with no end date. -/
def authorisedA (enrol d : Date) : Bool := decide (enrol ≤ may31_2016) && decide (enrol ≤ d)

/-- Source: DL 254/2015 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Reading B: the authorisation from enrolment lasts
until 2016-05-31. -/
def authorisedB (enrol d : Date) : Bool := authorisedA enrol d && decide (d ≤ may31_2016)

/-- Source: DL 254/2015 [corpo] art. 2 n.º 2 (vigor 1900-01-01). The first module must be provided by 2016-05-31. -/
def firstModuleTimely (d : Date) : Bool := decide (d ≤ may31_2016)

/-- Source: DL 254/2015 [corpo] art. 3 (vigor 1900-01-01). Passing the first module by 2016-05-31 gives an
applicator card valid for two years, within which the second module must be attended. -/
def cardValid (passed d : Date) : Bool :=
  decide (passed ≤ may31_2016) && decide (passed ≤ d) && decide (d < addMonths passed 24)

/-- Under reading A, an enrolled applicator is still authorised in 2030, when any card from art. 3 has lapsed. -/
theorem enrol_outlasts_card_A :
    authorisedA ⟨2016, 5, 1⟩ ⟨2030, 1, 1⟩ = true ∧
    (∀ p : Date, p ≤ may31_2016 → p.valid = true → cardValid p ⟨2030, 1, 1⟩ = false) ∧
    authorisedB ⟨2016, 5, 1⟩ ⟨2030, 1, 1⟩ = false := by
  refine ⟨by decide, ?_, by decide⟩
  intro p hp hv
  have hm12 : p.m ≤ 12 := by
    simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv; omega
  have hk : p.key ≤ 20160531 := hp
  simp only [cardValid, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right
  intro h
  have h' : (⟨2030, 1, 1⟩ : Date).key < (addMonths p 24).key := h
  simp only [Date.key, addMonths] at h' hk
  have : p.y ≤ 2016 := by omega
  have hm : (p.m - 1 + 24) / 12 ≤ 2 + p.m / 12 := by omega
  have : (p.m - 1 + 24) % 12 + 1 ≤ 12 := by omega
  have : min p.d (daysInMonth (p.y + (p.m - 1 + 24) / 12) ((p.m - 1 + 24) % 12 + 1)) ≤ p.d :=
    Nat.min_le_left _ _
  have : (p.m - 1 + 24) / 12 ≤ 2 := by omega
  omega

/-! ## DL 76/2020 art. 8 — units of measure -/

/-- Source: DL 76/2020 [decreto] art. 8 n.º 1 (vigor 2021-07-28). Using unauthorised units of measure is a grave
economic offence (frame under the RJCE). -/
def unitsOffenceGrave (unauthorisedUnit : Bool) : Bool := unauthorisedUnit

inductive Beneficiary | estado | asae | autuante | ipq
  deriving DecidableEq, Repr

/-- Source: DL 76/2020 [decreto] art. 8 n.º 4 a)–d) (vigor 2021-07-28). Destination of the coimas: 60 % State,
20 % ASAE, 10 % entity drawing up the auto, 10 % IPQ (milli-percent). -/
def coimaShare : Beneficiary → Rate
  | .estado => 60000 | .asae => 20000 | .autuante => 10000 | .ipq => 10000

theorem coimaShare_total :
    coimaShare .estado + coimaShare .asae + coimaShare .autuante + coimaShare .ipq = 100000 := by decide

theorem coima_split_exact (x : Cents) :
    scaled x (coimaShare .estado) + scaled x (coimaShare .asae) + scaled x (coimaShare .autuante)
      + scaled x (coimaShare .ipq) = scaled x 100000 := by
  simp only [scaled, coimaShare]; omega

/-! ## DL 89/2025 art. 6 — review of environmental licences -/

/-- Source: DL 89/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). A licence issued or altered more than six years
before the entry into force. -/
def olderThanSix (last entry : Date) : Bool := decide (addMonths last 72 < entry)

/-- Source: DL 89/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). For those licences the review request is due
within six months of the entry into force. -/
def reviewDeadline (entry : Date) : Date := addMonths entry 6

/-- Source: DL 89/2025 [decreto] art. 6 n.ºs 2, 3 (vigor 1900-01-01). The APA declares the caducity of a n.º 1
licence whose operator did not submit the request by the deadline; n.º 2 licences (six years or less) follow
art. 19.º-A without this sanction here. -/
def caducityDeclared (last entry : Date) (submitted : Option Date) : Bool :=
  olderThanSix last entry &&
    match submitted with
    | none => true
    | some s => decide (reviewDeadline entry < s)

theorem age_partition (last entry : Date) :
    olderThanSix last entry = true ∨ decide (entry ≤ addMonths last 72) = true := by
  unfold olderThanSix
  by_cases h : addMonths last 72 < entry
  · left; simp [h]
  · right
    have : (entry.key ≤ (addMonths last 72).key) := by
      have : ¬ ((addMonths last 72).key < entry.key) := h
      omega
    simpa using this

theorem caducity_only_old (last entry : Date) (s : Option Date)
    (h : olderThanSix last entry = false) : caducityDeclared last entry s = false := by
  simp [caducityDeclared, h]

/-! ## DL 155-A/2026 — Porto VCI and CREP -/

structure Vehicle where
  grossKg : Nat
  axles : Nat
  heightCm : Nat          -- at the vertical of the first axle
  carriesGoods : Bool
  heavy : Bool            -- "veículo pesado" (art. 5)
  stateOrPortoGaiaOwned : Bool
  portoGaiaLoading : Bool -- origin/destination Porto or Gaia for loading/unloading there
  habilitated : Bool      -- habilitation under art. 3
  specialAuth : Bool      -- autorização especial de trânsito (IMT)

/-- Source: DL 155-A/2026 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Heavy goods vehicle: gross weight > 3500 kg,
three or more axles, height ≥ 1,1 m at the first axle, intended for goods. -/
def isHGV (v : Vehicle) : Bool :=
  decide (v.grossKg > 3500) && decide (v.axles ≥ 3) && decide (v.heightCm ≥ 110) && v.carriesGoods

/-- Source: DL 155-A/2026 [corpo] art. 2 n.ºs 1, 4, 5 (vigor 1900-01-01). Ban on HGVs in the VCI on working days
between 07h00 and 21h00 (minutes, closed interval), except habilitated Porto/Gaia loading traffic, vehicles with a
special transit authorisation, and vehicles owned by the State or the two municipalities. -/
def vciBanned (v : Vehicle) (workingDay : Bool) (minute : Nat) : Bool :=
  isHGV v && workingDay && decide (420 ≤ minute ∧ minute ≤ 1260) &&
    !(v.portoGaiaLoading && v.habilitated) && !v.specialAuth && !v.stateOrPortoGaiaOwned

inductive Lanco | freixieiroErmida | ermidaPicoto | other
  deriving DecidableEq, Repr

/-- Source: DL 155-A/2026 [corpo] art. 5 a), b) (vigor 1900-01-01). Toll exemption on the two CREP lanços for heavy
vehicles with three or more axles and height ≥ 1,1 m at the first axle. -/
def crepExempt (v : Vehicle) (l : Lanco) : Bool :=
  v.heavy && decide (v.axles ≥ 3) && decide (v.heightCm ≥ 110) && l != .other

/-- A three-axle coach is toll-exempt on the CREP but outside the VCI ban. -/
theorem art5_exempts_non_goods :
    let coach : Vehicle := ⟨18000, 3, 120, false, true, false, false, false, false⟩
    crepExempt coach .freixieiroErmida = true ∧ ∀ w m, vciBanned coach w m = false := by
  refine ⟨by decide, ?_⟩
  intro w m; simp [vciBanned, isHGV]

/-- Every heavy HGV is toll-exempt on the CREP lanços. -/
theorem hgv_heavy_exempt (v : Vehicle) (l : Lanco) (h : isHGV v = true) (hv : v.heavy = true)
    (hl : l ≠ .other) : crepExempt v l = true := by
  simp [isHGV] at h
  simp [crepExempt, hv, hl, h.1.1.2, h.1.2]

/-! ## DR 41/1980 art. 9 — tourist hire vehicles -/

structure Extension where
  months : Nat
  authorised : Bool
  afterInspection : Bool

/-- Source: DR 41/1980 [corpo] art. 9 n.º 3 (vigor 1900-01-01). An extension is valid iff authorised by the DGTT
after inspection and for at most one year. -/
def extValid (e : Extension) : Bool := e.authorised && e.afterInspection && decide (e.months ≤ 12)

/-- Source: DR 41/1980 [corpo] art. 9 n.ºs 2–3 (vigor 1900-01-01). Use in the activity for five years from the
registration, then successive valid extensions; returns `none` if some extension is invalid. -/
def usableUntil (registration : Date) (exts : List Extension) : Option Date :=
  if exts.all extValid then some (exts.foldl (fun d e => addMonths d e.months) (addMonths registration 60))
  else none

/-! ## DR 68/1985 — Serviços Sociais da Universidade do Porto -/

inductive GCSeat | presidente | vicePresidente | administrador | docentes | bolseiros | associacoes
  deriving DecidableEq, Repr

/-- Source: DR 68/1985 [decreto] art. 9 n.º 1 a)–f) (vigor 1900-01-01). Seats of the conselho geral. -/
def gcSeats : GCSeat → Nat
  | .presidente => 1 | .vicePresidente => 1 | .administrador => 1
  | .docentes => 3 | .bolseiros => 2 | .associacoes => 2

/-- Members of the conselho geral. -/
def gcMembers : Nat := [GCSeat.presidente, .vicePresidente, .administrador, .docentes, .bolseiros,
  .associacoes].foldl (fun s k => s + gcSeats k) 0

example : gcMembers = 10 := by decide

/-- Source: DR 68/1985 [decreto] art. 9 n.ºs 2–3 (vigor 1900-01-01). Mandate in years: d) biennial, f) annual;
e) is not stated (`none`); a)–c) sit by office. -/
def gcMandateYears : GCSeat → Option Nat
  | .docentes => some 2 | .associacoes => some 1 | _ => none

/-- Source: DR 68/1985 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Members under d), e), f) stay in office after
their mandate until their successors are designated. -/
def gcInOffice (k : GCSeat) (mandateRunning successorDesignated : Bool) : Bool :=
  mandateRunning || ((k == .docentes || k == .bolseiros || k == .associacoes) && !successorDesignated)

/-- Simple majority of the members present (more than half of `n`). -/
def quorum (n present : Nat) : Bool := decide (2 * present > n)

/-- Vote with casting vote of the president. -/
def carried (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && presidentYes)

/-- Source: DR 68/1985 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Ordinary meetings every 3 months; an
extraordinary meeting is convened by the president on his own initiative or at the request of at least two members. -/
def gcExtraordinary (presidentInitiative : Bool) (requesters : Nat) : Bool :=
  presidentInitiative || decide (requesters ≥ 2)

/-- Source: DR 68/1985 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Months between ordinary meetings. -/
def gcOrdinaryEveryMonths : Nat := 3

/-- Source: DR 68/1985 [decreto] art. 11 n.ºs 5–6 (vigor 1900-01-01). The conselho geral deliberates with a simple
majority of its members present; the president has a casting vote. -/
def gcDecides (present yes no : Nat) (presidentYes : Bool) : Bool :=
  quorum gcMembers present && carried yes no presidentYes

theorem gc_quorum_six (p : Nat) : quorum gcMembers p = true ↔ 6 ≤ p := by
  simp [quorum, gcMembers, gcSeats]; omega

/-- Source: DR 68/1985 [decreto] art. 12 n.º 1 a)–d) (vigor 1900-01-01). Four members of the conselho
administrativo (president, vice-president, appointed member, director of the support services). -/
def caMembers : Nat := 4

/-- Source: DR 68/1985 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Monthly gratification of the alínea c) member when
not holding other functions in the Services: one fifth of the vice-president's salary rounded up to the hundred
escudos (reading A: ceiling). -/
def gratA (otherFunctions : Bool) (vpSalary : Nat) : Nat :=
  if otherFunctions then 0 else (vpSalary + 499) / 500 * 100

/-- Source: DR 68/1985 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Reading B: the hundred strictly above. -/
def gratB (otherFunctions : Bool) (vpSalary : Nat) : Nat :=
  if otherFunctions then 0 else (vpSalary / 500 + 1) * 100

theorem gratA_ge_fifth (s : Nat) : s ≤ 5 * gratA false s := by simp [gratA]; omega

theorem grat_readings_differ_iff (s : Nat) : gratA false s ≠ gratB false s ↔ s % 500 = 0 := by
  simp [gratA, gratB]; omega

/-- Source: DR 68/1985 [decreto] art. 14 n.ºs 1–3 (vigor 1900-01-01). The conselho administrativo meets ordinarily
twice a month, deliberates with a majority of its four members present, president with casting vote. -/
def caDecides (present yes no : Nat) (presidentYes : Bool) : Bool :=
  quorum caMembers present && carried yes no presidentYes

/-- Source: DR 68/1985 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Ordinary meetings per month. -/
def caOrdinaryPerMonth : Nat := 2

theorem ca_quorum_three (p : Nat) : quorum caMembers p = true ↔ 3 ≤ p := by
  simp [quorum, caMembers]; omega

/-- Source: DR 68/1985 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Members are jointly liable for the decisions,
unless absent from the meeting or their dissent was recorded in the minutes. -/
def caLiable (present dissentRecorded : Bool) : Bool := present && !dissentRecorded

/-- Source: DR 68/1985 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Requisitions, payment orders and receipts are
signed by the president and one vogal; receipts for sums entering the treasury also by the treasurer. -/
def caSignaturesOk (president vogal treasurer isTreasuryReceipt : Bool) : Bool :=
  president && vogal && (!isTreasuryReceipt || treasurer)

/-! ## DR 6/1993 art. 3 — certifying entities -/

/-- Source: DR 6/1993 [decreto] art. 3 n.º 1 (vigor 1993-06-30). Candidacy filed with the IQA within 180 days of
publication (DR of 1993-03-16), with the technical regulation (a) and statutes, list of officers and ID card (b). -/
def candidacyOk (filed : Date) (techRegulation statutesEtc : Bool) : Bool :=
  decide (filed ≤ addDays ⟨1993, 3, 16⟩ 180) && techRegulation && statutesEtc

example : addDays ⟨1993, 3, 16⟩ 180 = ⟨1993, 9, 12⟩ := by decide

end Law.Acts.Varios.P2065
