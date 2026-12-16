import Law.Common

/-!
# DL 68/2015 (land-based mutual horse-race betting; racecourses and horse races), batch 007

## Articles formalized
* decreto art. 7: entry into force 60 days after publication (2015-04-29).
* anexo (I) art. 12: prize pool between 55 % and 85 % of the bets admitted and not annulled.
* anexo (I) art. 13: revenue = bets admitted and not annulled; deductions (stamp duty as a parameter, 0,5 % to SCML,
  0,1 % to the claims fund until it reaches 2 000 000 €, 0,3 % to the equipment fund until 5 000 000 €).
* anexo (I) art. 14: distribution of net results, at most 50 % to the race organiser and equine sector, remainder
  under DL 56/2006.
* anexo (I) arts. 17, 18: criminal penalty frames (illegal operation; fraudulent betting).
* anexo (I) art. 21: accessory penalties (interdiction up to five years, publication of the sentence).
* anexo II art. 4: racecourse concession term (5 to 20 years; 20 only with an own-investment construction or
  remodelling obligation), counted from the signing of the contract.
* anexo II art. 17: admission conditions for race horses (n.º 2 a) to e), n.º 3 vaccination window, n.º 4 DGAV
  suspension or prohibition).
* anexo II art. 23: coima frames per breach and agent type, attempt and negligence.
* anexo II art. 25: split of the coima proceeds 10 / 30 / 60 %.

Triaged: anexo II art. 24 (organisational).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`, 1 % = 1000). Products are kept exact (`Law.scaled`, units of
  10⁻⁵ cent); the statute does not say how to round.
* Art. 13 n.º 2 c) and d): each contribution is the percentage of the revenue, capped by what is still missing for
  the fund to reach its ceiling (2 000 000 € "montante máximo", 5 000 000 € "montante permanente"). "Permanente" is
  read as: the fund is topped up again whenever it falls below 5 000 000 €; the same top-up formula serves both.
* Art. 13 n.º 2 a): the stamp-duty amount is a parameter (its rate is outside this act).
* Art. 13 n.º 3 (start-up costs borne by existing renovation funds of the social games) has nothing to compute.
* Art. 14 n.º 1 a): the actual proportion is fixed annually by portaria; it is an input, constrained to ≤ 50 %.
* Art. 7: the 60 days are counted from the day after publication (`Date.addDays`), giving 2015-06-28.
* Arts. 17 and 18: where the article states no minimum, the field is `none` (the general minimum lies in the Penal
  Code, not read here).
* Art. 21 a): the condition "quando a infração tenha sido cometida com flagrante abuso desse cargo ..." is attached
  to the inhibition from management functions only (it speaks of "desse cargo"); the interdiction from the activity
  itself only requires the five-year bound. Both accessory penalties need a principal penalty ("em simultâneo").
* Anexo II art. 4 n.º 1: "máxima de 20 anos, neste caso desde que o concessionário ... se obrigue" is read
  literally (`concessionTermOk`): a 20-year term requires the obligation. The text sets no other maximum, so a term
  of 6 to 19 years without the obligation is allowed on the literal reading; the stricter reading (any term above the
  minimum requires the obligation) differs exactly there (`concession_readings_differ`).
* Anexo II art. 17 n.º 3 "nos 10 dias imediatamente anteriores à corrida" and n.º 2 e) "nos 15 dias anteriores à
  inspeção": counted as 1..10 (resp. 1..15) days before; vaccination or contact on the day itself is also treated as
  disqualifying (the literal text does not cover day 0; see notes).
* Anexo II art. 23 n.º 5: the attempt carries the consummated frame "especialmente atenuada"; how the frame is
  attenuated is in the general regime (not read), so only a flag is kept. n.º 6 halves both limits.

## Theorems
* `prizeShare_bounds`: the prize pool is never above the bets and never below 55 % of them.
* `contribution_le_rate`, `fund_never_exceeds_cap`: contributions are bounded by the rate and never push a fund
  above its ceiling; `contribution_zero_at_cap`.
* `remainder_at_least_half`: the DL 56/2006 remainder is always at least half of the net results.
* `fraud_frame_harsher`: art. 18 dominates art. 17 on every stated limit.
* `coima_frames_wellformed`, `coima_n1_eq_n2`, `negligence_frames_wellformed`,
  `n4_min_above_individual_max`: the n.º 4 frame (single, for any agent) starts above the individual maximum of
  n.os 1 to 3.
* `vaccinated_eligible_needs_old_vaccine`: n.º 2 d) and n.º 3 together require a vaccination at least 11 days old.
* `proceeds_split_total`: the coima split adds up to the whole.

## Findings
None.

## Notes (not findings)
* Anexo II art. 4 n.º 1 sets no maximum for concessions without the investment obligation (see readings above).
* Anexo II art. 17 n.º 3 literally leaves vaccination on the race day itself outside "os 10 dias imediatamente
  anteriores"; `literal_vaccination_window_misses_race_day` shows where the readings differ.
* Anexo II art. 23 n.os 1 and 2 have identical frames (`coima_n1_eq_n2`).
* Art. 18 allows a fine of up to 600 days as an alternative to a prison frame starting at three years.

## Left out
Anexo II art. 17 n.os 1 and 5 (who inspects; DGAV derogations under DL 79/2011), art. 13 n.º 3, art. 24.
-/

namespace Law.Acts.DL_68_2015.P007

open Law

/-! ## Decreto art. 7: entry into force -/

/-- Source: DL 68/2015 [decreto] art. 7 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 60

/-- Publication date of DL 68/2015 (Diário da República n.º 83/2015, 2015-04-29). -/
def publicationDate : Date := ⟨2015, 4, 29⟩

theorem entryIntoForce_2015 : entryIntoForce publicationDate = ⟨2015, 6, 28⟩ := by decide +kernel

/-! ## Anexo I art. 12: prizes -/

/-- Source: DL 68/2015 [anexo] art. 12 (vigor 1900-01-01). Admissible prize percentage: 55 % to 85 % of the bets. -/
def prizeRateOk (r : Rate) : Prop := 55000 ≤ r ∧ r ≤ 85000

instance (r : Rate) : Decidable (prizeRateOk r) := by unfold prizeRateOk; infer_instance

/-- Source: DL 68/2015 [anexo] art. 12 (vigor 1900-01-01). Prize pool (exact, 10⁻⁵ cent) for the bets admitted and
not annulled, at the yearly percentage set by the SCML games department. -/
def prizePool (betsAdmitted : Cents) (r : Rate) : Int := scaled betsAdmitted r

theorem prizeShare_bounds (b : Cents) (r : Rate) (hb : 0 ≤ b) (h : prizeRateOk r) :
    b * 55000 ≤ prizePool b r ∧ prizePool b r ≤ b * 100000 := by
  unfold prizeRateOk at h
  unfold prizePool scaled
  constructor
  · exact Int.mul_le_mul_of_nonneg_left h.1 hb
  · have h2 : r ≤ 100000 := by unfold Rate at *; omega
    exact Int.mul_le_mul_of_nonneg_left h2 hb

/-! ## Anexo I art. 13: revenue and deductions -/

/-- Source: DL 68/2015 [anexo] art. 13 n.º 2 b) (vigor 2020-04-01). 0,5 % to SCML. -/
def scmlRate : Rate := 500
/-- Source: DL 68/2015 [anexo] art. 13 n.º 2 c) (vigor 2020-04-01). 0,1 % to the claims fund. -/
def claimsFundRate : Rate := 100
/-- Source: DL 68/2015 [anexo] art. 13 n.º 2 c) (vigor 2020-04-01). Claims fund ceiling 2 000 000 €. -/
def claimsFundCap : Cents := 200000000
/-- Source: DL 68/2015 [anexo] art. 13 n.º 2 d) (vigor 2020-04-01). 0,3 % to the equipment fund. -/
def equipmentFundRate : Rate := 300
/-- Source: DL 68/2015 [anexo] art. 13 n.º 2 d) (vigor 2020-04-01). Equipment fund permanent amount 5 000 000 €. -/
def equipmentFundCap : Cents := 500000000

/-- Source: DL 68/2015 [anexo] art. 13 n.º 2 c) (vigor 2020-04-01). Contribution to a capped fund (exact, 10⁻⁵ cent):
the percentage of the revenue, limited to what is missing for the fund to reach its ceiling. -/
def cappedContribution (revenue : Cents) (rate : Rate) (cap fund : Cents) : Int :=
  max 0 (min (scaled revenue rate) ((cap - fund) * 100000))

/-- Source: DL 68/2015 [anexo] art. 13 n.º 1 (vigor 2020-04-01). Revenue: total of land-based mutual horse bets
admitted and not annulled. -/
def revenue (betsAdmittedNotAnnulled : Cents) : Cents := betsAdmittedNotAnnulled

/-- Source: DL 68/2015 [anexo] art. 13 n.º 2 (vigor 2020-04-01). Total deductions (exact, 10⁻⁵ cent): stamp duty
(input), 0,5 % SCML, capped 0,1 % claims fund, capped 0,3 % equipment fund. -/
def deductions (bets stampDuty claimsFund equipmentFund : Cents) : Int :=
  stampDuty * 100000 + scaled (revenue bets) scmlRate
    + cappedContribution (revenue bets) claimsFundRate claimsFundCap claimsFund
    + cappedContribution (revenue bets) equipmentFundRate equipmentFundCap equipmentFund

theorem contribution_le_rate (rev : Cents) (r : Rate) (cap fund : Cents) (hr : 0 ≤ scaled rev r) :
    cappedContribution rev r cap fund ≤ scaled rev r := by
  unfold cappedContribution; simp only [Cents] at *; omega

theorem fund_never_exceeds_cap (rev : Cents) (r : Rate) (cap fund : Cents) (hf : fund ≤ cap) :
    fund * 100000 + cappedContribution rev r cap fund ≤ cap * 100000 := by
  unfold cappedContribution; simp only [Cents] at *; omega

theorem contribution_zero_at_cap (rev : Cents) (r : Rate) (cap fund : Cents) (hf : cap ≤ fund) :
    cappedContribution rev r cap fund = 0 := by
  unfold cappedContribution; simp only [Cents] at *; omega

/-! ## Anexo I art. 14: distribution of net results -/

/-- Source: DL 68/2015 [anexo] art. 14 n.º 1 a) (vigor 2020-04-01). Share for the race organiser and the equine sector
(portaria), at most 50 %. -/
def organiserShareOk (r : Rate) : Prop := 0 ≤ r ∧ r ≤ 50000

/-- Source: DL 68/2015 [anexo] art. 14 n.º 1 b) (vigor 2020-04-01). Remainder distributed under DL 56/2006
(exact, 10⁻⁵ cent). -/
def remainderDL56 (netResults : Cents) (organiserRate : Rate) : Int :=
  netResults * 100000 - scaled netResults organiserRate

theorem remainder_at_least_half (n : Cents) (r : Rate) (hn : 0 ≤ n) (h : organiserShareOk r) :
    n * 50000 ≤ remainderDL56 n r := by
  unfold organiserShareOk at h
  unfold remainderDL56 scaled
  have : n * r ≤ n * 50000 := Int.mul_le_mul_of_nonneg_left h.2 hn
  simp only [Cents, Rate] at *; omega

/-! ## Anexo I arts. 17, 18, 21: crimes and accessory penalties -/

/-- A criminal penalty frame: prison (years) or fine (days); `none` where the article states no minimum. -/
structure CrimeFrame where
  prisonMinYears : Option Nat
  prisonMaxYears : Nat
  fineMaxDays : Nat
  deriving DecidableEq, Repr

/-- Source: DL 68/2015 [anexo] art. 17 (vigor 1900-01-01). Illegal operation, promotion, organisation or consent:
prison up to five years or fine up to 500 days. -/
def illegalOperation : CrimeFrame := ⟨none, 5, 500⟩

/-- Source: DL 68/2015 [anexo] art. 18 (vigor 1900-01-01). Fraudulent betting (error, deceit, tampering, equipment):
prison from three to eight years or fine up to 600 days. -/
def fraudulentBetting : CrimeFrame := ⟨some 3, 8, 600⟩

theorem fraud_frame_harsher :
    illegalOperation.prisonMaxYears < fraudulentBetting.prisonMaxYears ∧
    illegalOperation.fineMaxDays < fraudulentBetting.fineMaxDays := by decide

/-- Accessory penalties requested against a convicted defendant. -/
structure Accessory where
  principalImposed : Bool        -- prison or fine imposed in the same decision
  interdictionYears : Nat        -- 0 = no interdiction from the activity
  inhibitManagement : Bool       -- inhibition from management / supervisory functions in gaming entities
  flagrantAbuseOrGraveBreach : Bool
  publishSentence : Bool

/-- Source: DL 68/2015 [anexo] art. 21 (vigor 1900-01-01). Accessory penalties are lawful: only with a principal
penalty, interdiction at most five years, management inhibition only on flagrant abuse or grave breach of duties. -/
def accessoryOk (a : Accessory) : Bool :=
  let any := a.interdictionYears > 0 || a.inhibitManagement || a.publishSentence
  (!any || a.principalImposed) && a.interdictionYears ≤ 5 &&
  (!a.inhibitManagement || (a.flagrantAbuseOrGraveBreach && a.interdictionYears > 0))

/-! ## Anexo II art. 4: concession term -/

/-- Source: DL 68/2015 [anexo2] art. 4 n.º 1 (vigor 1900-01-01). Concession term (years), literal reading: 5 to 20,
the 20-year maximum only with an own-investment construction or remodelling obligation. -/
def concessionTermOk (years : Nat) (buildsWithOwnInvestment : Bool) : Bool :=
  5 ≤ years && years ≤ 20 && (years < 20 || buildsWithOwnInvestment)

/-- Stricter alternative reading of anexo II art. 4 n.º 1: any term above the minimum requires the obligation. -/
def concessionTermOkStrict (years : Nat) (buildsWithOwnInvestment : Bool) : Bool :=
  5 ≤ years && years ≤ 20 && (years = 5 || buildsWithOwnInvestment)

theorem concession_readings_differ (y : Nat) :
    concessionTermOk y false ≠ concessionTermOkStrict y false ↔ 6 ≤ y ∧ y ≤ 19 := by
  unfold concessionTermOk concessionTermOkStrict
  by_cases h1 : 5 ≤ y <;> by_cases h2 : y ≤ 20 <;> by_cases h3 : y < 20 <;> by_cases h4 : y = 5 <;>
    simp [h1, h2, h3, h4] <;> omega

/-- Source: DL 68/2015 [anexo2] art. 4 n.º 2 (vigor 1900-01-01). Term counted from the signing of the contract:
end date is the same calendar day `years` later. -/
def concessionEnd (signing : Date) (years : Nat) : Date := { signing with y := signing.y + years }

/-! ## Anexo II art. 17: admission of race horses -/

/-- Facts about an equine presented to a race. -/
structure Equine where
  identificationOk : Bool
  goodHealthAndWelfare : Bool
  clinicalSignsOfContagiousDisease : Bool
  vaccinatedInfluenza : Bool
  vaccinatedTetanus : Bool
  /-- days between the last vaccination and the race (`none`: no vaccination on record) -/
  daysSinceVaccinationAtRace : Option Nat
  /-- days between the last contact with a sick equine and the inspection (`none`: no such contact) -/
  daysSinceSickContactAtInspection : Option Nat

/-- Source: DL 68/2015 [anexo2] art. 17 n.º 3 (vigor 1900-01-01). Vaccinated within the 10 days before the race
(race day included, see header). -/
def recentlyVaccinated (e : Equine) : Bool :=
  match e.daysSinceVaccinationAtRace with
  | some k => k ≤ 10
  | none => false

/-- Literal reading of n.º 3: only days 1 to 10 before the race. -/
def recentlyVaccinatedLiteral (e : Equine) : Bool :=
  match e.daysSinceVaccinationAtRace with
  | some k => 1 ≤ k && k ≤ 10
  | none => false

/-- Source: DL 68/2015 [anexo2] art. 17 n.º 2 (vigor 1900-01-01). Conditions a) to e) for admission; e) contact with a
sick equine within the 15 days before the inspection disqualifies. -/
def meetsConditions (e : Equine) : Bool :=
  e.identificationOk && e.goodHealthAndWelfare && !e.clinicalSignsOfContagiousDisease &&
  e.vaccinatedInfluenza && e.vaccinatedTetanus &&
  (match e.daysSinceSickContactAtInspection with
   | some k => 15 < k
   | none => true)

/-- Source: DL 68/2015 [anexo2] art. 17 n.º 4 (vigor 1900-01-01). Admission to a race: n.º 2 conditions, not
vaccinated within 10 days (n.º 3), and the race not suspended or prohibited by the DGAV director-general. -/
def admitted (e : Equine) (raceSuspendedByDGAV : Bool) : Bool :=
  meetsConditions e && !recentlyVaccinated e && !raceSuspendedByDGAV

theorem vaccinated_eligible_needs_old_vaccine (e : Equine) (h : admitted e false = true) :
    ∀ k, e.daysSinceVaccinationAtRace = some k → 11 ≤ k := by
  intro k hk
  unfold admitted recentlyVaccinated at h
  rw [hk] at h
  simp at h
  omega

theorem literal_vaccination_window_misses_race_day (e : Equine) (h : e.daysSinceVaccinationAtRace = some 0) :
    recentlyVaccinated e = true ∧ recentlyVaccinatedLiteral e = false := by
  unfold recentlyVaccinated recentlyVaccinatedLiteral; rw [h]; decide

/-! ## Anexo II art. 23: coimas -/

/-- A coima frame in cents. -/
structure CoimaFrame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Agent type. -/
inductive Agent | singular | colectiva
  deriving DecidableEq, Repr

/-- Breaches of anexo II, grouped by the paragraph of art. 23 that punishes them. -/
inductive Breach
  | art5            -- n.º 1
  | art13           -- n.º 2
  | arts14to17      -- n.º 3
  | art18n2n3       -- n.º 4
  deriving DecidableEq, Repr

/-- Source: DL 68/2015 [anexo2] art. 23 n.º 1 (vigor 1900-01-01). Consummated, intentional frame per breach and agent
(n.os 1 to 4; n.º 4 is a single frame for any agent). -/
def coimaFrame : Breach → Agent → CoimaFrame
  | .art5, .singular => ⟨200000, 374000⟩
  | .art5, .colectiva => ⟨1000000, 4489000⟩
  | .art13, .singular => ⟨200000, 374000⟩      -- n.º 2
  | .art13, .colectiva => ⟨1000000, 4489000⟩
  | .arts14to17, .singular => ⟨50000, 374000⟩  -- n.º 3
  | .arts14to17, .colectiva => ⟨500000, 4489000⟩
  | .art18n2n3, _ => ⟨500000, 4489000⟩         -- n.º 4

/-- Source: DL 68/2015 [anexo2] art. 23 n.º 6 (vigor 1900-01-01). Negligence: both limits halved (cents, exact here). -/
def negligentFrame (f : CoimaFrame) : CoimaFrame := ⟨f.min / 2, f.max / 2⟩

/-- Source: DL 68/2015 [anexo2] art. 23 n.º 5 (vigor 1900-01-01). Applicable frame and whether it must be specially
attenuated (attempt: consummated frame, specially attenuated; the attenuation rules are outside this act). -/
def applicableFrame (b : Breach) (a : Agent) (negligent attempt : Bool) : CoimaFrame × Bool :=
  (if negligent then negligentFrame (coimaFrame b a) else coimaFrame b a, attempt)

def allBreaches : List Breach := [.art5, .art13, .arts14to17, .art18n2n3]
def allAgents : List Agent := [.singular, .colectiva]

theorem coima_frames_wellformed :
    allBreaches.all (fun b => allAgents.all (fun a => decide (0 < (coimaFrame b a).min ∧
      (coimaFrame b a).min ≤ (coimaFrame b a).max))) = true := by decide

theorem negligence_frames_wellformed :
    allBreaches.all (fun b => allAgents.all (fun a => decide (0 < (negligentFrame (coimaFrame b a)).min ∧
      (negligentFrame (coimaFrame b a)).min ≤ (negligentFrame (coimaFrame b a)).max))) = true := by decide

theorem coima_n1_eq_n2 (a : Agent) : coimaFrame .art5 a = coimaFrame .art13 a := by cases a <;> rfl

theorem n4_min_above_individual_max (b : Breach) (hb : b ≠ .art18n2n3) :
    (coimaFrame b .singular).max < (coimaFrame .art18n2n3 .singular).min := by
  cases b <;> simp_all [coimaFrame]

/-! ## Anexo II art. 25: proceeds of the coimas -/

/-- Source: DL 68/2015 [anexo2] art. 25 (vigor 1900-01-01). Split of the proceeds (exact, 10⁻⁵ cent): 10 % to the
entity that drew up the report, 30 % to DGAV, 60 % to the State. -/
def proceedsSplit (coima : Cents) : Int × Int × Int :=
  (scaled coima 10000, scaled coima 30000, scaled coima 60000)

theorem proceeds_split_total (c : Cents) :
    (proceedsSplit c).1 + (proceedsSplit c).2.1 + (proceedsSplit c).2.2 = c * 100000 := by
  simp only [proceedsSplit, scaled]; omega

end Law.Acts.DL_68_2015.P007
