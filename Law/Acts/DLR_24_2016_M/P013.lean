import Law.Common

/-!
# DLR 24/2016/M (Madeira tax-benefits code), anexo, articles 2 to 38 (batch 013)

Contractual benefits for productive investment (chapter II), RFAI-RAM (chapter III) and the regional SIFIDE
(chapter V).

## Articles formalized
* 2: minimum relevant applications (750 000 € Madeira / 250 000 € Porto Santo / 250 000 € under portaria),
  granting deadline 2027-12-31, contract vigency up to 10 years, sector condition.
* 3: subjective conditions, financial autonomy ≥ 0,15 (with shareholder loans of n.º 3), own contribution ≥ 25 %.
* 4: objective conditions, the start-of-project rule of n.º 3, the non-SME restriction of n.º 4 and the
  ad hoc exception of n.º 5.
* 6: promoter obligations (3/5-year maintenance with the obsolete-equipment exception, financial balance),
  municipal acceptance for IMI/IMT, and the consequence of n.º 4 (total loss, 30-day payment).
* 8: tax-credit rate band 25 %-40 %, per-period deduction limits, carry-forward to the end of the contract.
* 9: benefit rate 25 % + 7,5 % (desertified concelho) + job tier (2,5 / 5 / 7,5 %).
* 11: relevant applications (exclusions, 20 % transport cap, al. d) combination, 50 % intangible cap for
  non-SMEs, advances and studies within one year, job conditions of n.os 8 and 9).
* 12: customs AEO decision deadline (50 days, suspension, 30-day answer, withdrawal).
* 15, 16: application timeline in working days (10 / 10 / 40 / 60 / 60) and contract approval route.
* 18, 21: hearing (30-day answer, 60-day opinion) and effects of resolution (total loss, 30-day payment).
* 22: RFAI-RAM eligibility (conditions a)-f), maintenance period, 50 % cap on b)+c) for non-SMEs, n.º 7).
* 23, 23-A: RFAI-RAM deduction 35 % (40 % technology), limits (full coleta / 50 %), 10-period carry-forward,
  municipal recognition for IMI/IMT.
* 37: deductible R&D expenses (operating cap 55 %, 120 % uplifts, SME-only patent acquisition, demonstration
  communication, third-party projects, related-party funds).
* 37-A: idoneidade recognition validity (12 exercises) and when e)-expenses count.
* 38: SIFIDE-RAM deduction (32,5 % base + 50 % incremental capped at 1 500 000 €, SME majoração, 2016-2025
  window, 12-period carry-forward, clawback triggers of n.º 7, n.os 9, 10, 12).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). `Cents × Rate` products are in 10⁻⁵ cent; no rounding is
  applied because the statute gives none.
* Judgment facts ("capacidade técnica e de gestão", "viabilidade", "relevantes para o desenvolvimento estratégico",
  sector within the "nomeadamente" list and the OAR/RGIC scope, desertified concelho, portaria coverage) are `Bool`
  inputs.
* Calendar-day and working-day periods are counted as day indices supplied by the caller (`Nat`); art. 12 does not
  say whether its days are working days.
* 9 n.º 2: the majorações are read as percentage points added to 25 %. Under this reading the maximum is exactly
  the 40 % ceiling of art. 8 n.º 1 a) (`art9_rate_in_art8_band`, `art9_max_reached`), which supports it.
* 9 n.º 2 b) speaks of the "contrato referido no artigo 20.º"; the contract is the one of art. 16 (art. 20 governs its
  resolution, read from the DB). The reference still designates the same contract: note, not a finding.
* 11 n.º 1 a) iv): transport counts "no valor que ultrapasse 20 % do total das aplicações relevantes" is read as a cap
  on the counted transport including itself; this is equivalent to transport ≤ 25 % of the other applications
  (`art11_transport_cap_iff`).
* 11 n.º 1 d): a combination of a), b), c) "que não exceda o montante de a), b) ou c), consoante o que for mais
  elevado": the base is capped by the largest single category (`art11_combination_le_max`). Mirrors the GBER
  alternative bases; no finding.
* 4 n.º 5: "condições previstas na parte final do número anterior" is read as the clause "na condição de a nova
  atividade não ser a mesma ou uma atividade semelhante" (diversification case).
* 8 n.º 3: the deduction is also bounded by the coleta itself (it is deducted "ao montante da coleta").
* 37 n.os 5 and 6: the two 120 % uplifts are applied multiplicatively when both apply (144 % for level-8 personnel
  in an eco-design project). The text does not say; the alternative (non-cumulative) reading differs.
* 38 n.º 2: "majoração de 15 % à taxa base" is read as +15 points (47,5 %); a multiplicative reading gives
  37,375 % (`art38_majoracao_readings_differ`).
* 38 n.º 3 refers to "o período de tributação mencionado no número anterior", but n.º 2 mentions no period; the
  period is the one of n.º 1. Wrong cross-reference that changes nothing: note.
* 2 n.º 2 adds nothing for Porto Santo, whose n.º 1 threshold is already 250 000 € (`art2_n2_idle_portoSanto`).

## Findings
None.

## Left out
* 38 n.os 5, 6 (change of tax period, reorganisations: references to CIRC/EBF), n.º 8 and n.º 11 (declaration and
  communication duties: only their effect in n.º 12 is modelled), and the proportional amounts of n.º 7 b), c)
  (only the triggers are modelled; n.º 7 a) is modelled in months with floor division).
* The CAE portarias (2 n.º 4) and the regional-aid ceilings of art. 45 (23 n.os 5-7), not in this batch.
-/

namespace Law.Acts.DLR_24_2016_M.P013
open Law

/-! ## Article 2 — objective scope of contractual benefits -/

inductive Island | madeira | portoSanto
  deriving DecidableEq, Repr

/-- Source: DLR 24/2016/M [anexo] art. 2 n.º 1 (vigor 2023-01-17). Last date on which contractual benefits may be granted. -/
def art2_grantDeadline : Date := ⟨2027, 12, 31⟩

/-- Source: DLR 24/2016/M [anexo] art. 2 n.º 1 (vigor 2023-01-17). Minimum relevant applications by island. -/
def art2_minimum : Island → Cents
  | .madeira => 75000000
  | .portoSanto => 25000000

/-- Source: DLR 24/2016/M [anexo] art. 2 n.º 2 (vigor 2023-01-17). Floor for projects covered by the portaria. -/
def art2_portariaMinimum : Cents := 25000000

structure Art2Input where
  grantDate : Date
  island : Island
  relevantApplications : Cents
  /-- n.º 2: location/objectives duly reasoned and defined by portaria of the Regional Government. -/
  portariaCovered : Bool
  /-- n.º 3: activity within the (non-exhaustive) list and the OAR/RGIC sectoral scope. -/
  sectorWithinScope : Bool
  vigencyYears : Nat

/-- Source: DLR 24/2016/M [anexo] art. 2 n.os 1-3 (vigor 2023-01-17). Whether contractual benefits may be granted. -/
def art2_grantable (i : Art2Input) : Bool :=
  decide (i.grantDate ≤ art2_grantDeadline) && decide (i.vigencyYears ≤ 10) && i.sectorWithinScope &&
  (decide (art2_minimum i.island ≤ i.relevantApplications) ||
    (i.portariaCovered && decide (art2_portariaMinimum ≤ i.relevantApplications)))

theorem art2_n2_idle_portoSanto (i : Art2Input) (h : i.island = .portoSanto) :
    art2_grantable i = art2_grantable { i with portariaCovered := false } := by
  cases i with
  | mk g isl r p sc v => subst h; cases p <;> simp [art2_grantable, art2_minimum, art2_portariaMinimum]

/-- Between 250 000 € and 750 000 € in Madeira only the portaria route of n.º 2 is open. -/
theorem art2_madeira_gap (g : Date) (r : Cents) (p : Bool) (v : Nat)
    (hlo : 25000000 ≤ r) (hhi : r < 75000000) (hd : g ≤ art2_grantDeadline) (hv : v ≤ 10) :
    art2_grantable ⟨g, .madeira, r, p, true, v⟩ = p := by
  have h1 : ¬ (75000000 ≤ r) := by unfold Cents at *; omega
  cases p <;> simp [art2_grantable, art2_minimum, art2_portariaMinimum, hd, hv, hlo, h1]

/-! ## Article 3 — subjective conditions -/

/-- Source: DLR 24/2016/M [anexo] art. 3 n.º 3 (vigor 1900-01-01). Equity, counting shareholder loans incorporated in the share capital before the contract is signed. -/
def art3_equity (equity shareholderLoans : Cents) (incorporatedBeforeContract : Bool) : Cents :=
  if incorporatedBeforeContract then equity + shareholderLoans else equity

/-- Source: DLR 24/2016/M [anexo] art. 3 n.º 2 (vigor 1900-01-01). Balanced financial situation: equity / net assets ≥ 0,15. -/
def art3_balanced (equity netAssets : Cents) : Bool := decide (15 * netAssets ≤ 100 * equity)

structure Art3Input where
  technicalAndManagementCapacity : Bool
  equity : Cents
  shareholderLoans : Cents
  loansIncorporatedBeforeContract : Bool
  netAssets : Cents
  organisedAccounts : Bool
  indirectMethods : Bool
  /-- own resources or external financing free of public support -/
  ownContribution : Cents
  eligibleCosts : Cents
  inDifficulty : Bool
  taxAndContributionsRegular : Bool
  recoveryInjunction : Bool

/-- Source: DLR 24/2016/M [anexo] art. 3 n.º 1 (vigor 1900-01-01). Subjective eligibility, al. a) to h). -/
def art3_eligible (i : Art3Input) : Bool :=
  i.technicalAndManagementCapacity &&
  art3_balanced (art3_equity i.equity i.shareholderLoans i.loansIncorporatedBeforeContract) i.netAssets &&
  i.organisedAccounts && !i.indirectMethods &&
  decide (25 * i.eligibleCosts ≤ 100 * i.ownContribution) &&
  !i.inDifficulty && i.taxAndContributionsRegular && !i.recoveryInjunction

/-- Incorporating (non-negative) shareholder loans can only help the autonomy test. -/
theorem art3_loans_help (e l a : Cents) (hl : 0 ≤ l) (h : art3_balanced (art3_equity e l false) a = true) :
    art3_balanced (art3_equity e l true) a = true := by
  simp [art3_balanced, art3_equity] at *; unfold Cents at *; omega

/-! ## Article 4 — objective conditions -/

inductive InvoiceKind | land | preparatory | advance | other
  deriving DecidableEq, Repr

structure Invoice where
  day : Nat
  kind : InvoiceKind
  amount : Cents
  /-- total cost of the acquisition the invoice relates to (for advances) -/
  acquisitionCost : Cents

/-- Source: DLR 24/2016/M [anexo] art. 4 n.º 3 (vigor 1900-01-01). Whether an invoice marks the start of the project (land, preparatory works and advances up to 50 % excepted). -/
def art4_marksStart (inv : Invoice) : Bool :=
  match inv.kind with
  | .land | .preparatory => false
  | .advance => decide (50 * inv.acquisitionCost < 100 * inv.amount)
  | .other => true

/-- Source: DLR 24/2016/M [anexo] art. 4 n.º 1 (vigor 1900-01-01). The project did not start before the application of art. 15. -/
def art4_notStartedBefore (invoices : List Invoice) (applicationDay : Nat) : Bool :=
  invoices.all fun inv => !art4_marksStart inv || decide (applicationDay ≤ inv.day)

theorem art4_advance_half_ok (d app : Nat) (c : Int) :
    art4_notStartedBefore [⟨d, .advance, c, 2 * c⟩] app = true := by
  simp [art4_notStartedBefore, art4_marksStart]; omega

theorem art4_advance_over_half_starts (d app : Nat) (c : Int) (h : d < app) :
    art4_notStartedBefore [⟨d, .advance, c + 1, 2 * c⟩] app = false := by
  simp [art4_notStartedBefore, art4_marksStart]; unfold Cents at *; constructor <;> omega

inductive InitialKind | newEstablishment | capacityIncrease | diversification | processChange
  deriving DecidableEq, Repr

structure Art4Input where
  /-- n.º 2: `none` when the investment is not an initial investment -/
  kind : Option InitialKind
  invoices : List Invoice
  applicationDay : Nat
  viable : Bool
  createsOrKeepsJobs : Bool
  strategic : Bool
  reducesAsymmetries : Bool
  innovationEnvironmentCompetitiveness : Bool
  isSME : Bool
  /-- n.º 4: investment in new tangible and intangible assets -/
  newAssets : Bool
  /-- n.º 4, final part: the new activity is not the same as or similar to the previous one -/
  newActivityDifferent : Bool
  /-- n.º 5: approval by the Conselho de Governo Regional under the ad hoc aid rules -/
  adHocApproved : Bool

/-- Source: DLR 24/2016/M [anexo] art. 4 n.os 4-5 (vigor 1900-01-01). Restriction for large enterprises and its ad hoc exception. -/
def art4_largeOk (i : Art4Input) : Bool :=
  i.isSME ||
  (i.newAssets &&
    (i.kind == some .newEstablishment ||
     (i.kind == some .diversification && (i.newActivityDifferent || i.adHocApproved))))

/-- Source: DLR 24/2016/M [anexo] art. 4 n.os 1-2 (vigor 1900-01-01). Objective eligibility for contractual benefits. -/
def art4_eligible (i : Art4Input) : Bool :=
  i.kind.isSome && art4_notStartedBefore i.invoices i.applicationDay && i.viable && i.createsOrKeepsJobs &&
  (i.strategic || i.reducesAsymmetries || i.innovationEnvironmentCompetitiveness) && art4_largeOk i

/-- A large enterprise increasing capacity is never eligible, even with ad hoc approval (reading of n.º 5). -/
theorem art4_large_capacity_excluded (i : Art4Input) (h1 : i.isSME = false)
    (h2 : i.kind = some .capacityIncrease) : art4_eligible i = false := by
  simp [art4_eligible, art4_largeOk, h1, h2]

/-! ## Article 6 — obligations of promoters -/

/-- Source: DLR 24/2016/M [anexo] art. 6 n.º 1 e) (vigor 1900-01-01). Minimum maintenance after conclusion (years). -/
def art6_maintenanceYears (isSME : Bool) : Nat := if isSME then 3 else 5

/-- Source: DLR 24/2016/M [anexo] art. 6 n.º 1 e) (vigor 1900-01-01). Maintenance of activity and investments in the region and concelho, with the obsolete-equipment exception. -/
def art6_maintenanceMet (isSME : Bool) (activityYears investmentYears : Nat) (obsoleteReplacement : Bool) : Bool :=
  decide (art6_maintenanceYears isSME ≤ activityYears) &&
  (decide (art6_maintenanceYears isSME ≤ investmentYears) || obsoleteReplacement)

structure Art6Obligations where
  providesInformation : Bool
  communicatesChanges : Bool
  meetsTaxAndContributions : Bool
  keepsLicensing : Bool
  isSME : Bool
  activityYears : Nat
  investmentYears : Nat
  obsoleteReplacement : Bool
  equity : Cents
  netAssets : Cents

/-- Source: DLR 24/2016/M [anexo] art. 6 n.º 1 (vigor 1900-01-01). All obligations a) to f) (f) by art. 3 n.º 2). -/
def art6_compliant (o : Art6Obligations) : Bool :=
  o.providesInformation && o.communicatesChanges && o.meetsTaxAndContributions && o.keepsLicensing &&
  art6_maintenanceMet o.isSME o.activityYears o.investmentYears o.obsoleteReplacement &&
  art3_balanced o.equity o.netAssets

/-- Source: DLR 24/2016/M [anexo] art. 6 n.os 2-3 (vigor 1900-01-01). IMI/IMT benefits depend on the municipal acceptance declaration. -/
def art6_municipalBenefitGranted (requested acceptanceDeclared : Bool) : Bool := requested && acceptanceDeclared

structure Clawback where
  totalLoss : Bool
  /-- last day (index) to pay the uncollected tax plus compensatory interest -/
  payBy : Nat
  enforcement : Bool

/-- Source: DLR 24/2016/M [anexo] art. 6 n.º 4 (vigor 1900-01-01). Breach of n.º 1 e): total loss, payment within 30 days of notification, then enforcement. -/
def art6_breach (notificationDay : Nat) (paidDay : Option Nat) : Clawback :=
  { totalLoss := true, payBy := notificationDay + 30,
    enforcement := match paidDay with
      | some p => decide (notificationDay + 30 < p)
      | none => true }

/-! ## Article 8 — contractual tax benefits -/

/-- Source: DLR 24/2016/M [anexo] art. 8 n.º 1 a) (vigor 2024-07-30). The tax-credit percentage lies between 25 % and 40 %. -/
def art8_rateInBand (r : Rate) : Bool := decide (25000 ≤ r) && decide (r ≤ 40000)

/-- Source: DLR 24/2016/M [anexo] art. 8 n.º 3 (vigor 2024-07-30). Whether a deduction `d` respects the per-period limit (new company: whole coleta; existing: max(25 % of benefit, 50 % of coleta)). -/
def art8_withinLimit (newCompany : Bool) (benefitTotal coleta d : Cents) : Bool :=
  decide (0 ≤ d) && decide (d ≤ coleta) &&
  (newCompany || decide (4 * d ≤ benefitTotal) || decide (2 * d ≤ coleta))

/-- Source: DLR 24/2016/M [anexo] art. 8 n.º 2 (vigor 2024-07-30). Periods in which the credit may be used: from the investment period to the end of the contract. -/
def art8_periodUsable (investmentPeriod period contractEndPeriod : Nat) : Bool :=
  decide (investmentPeriod ≤ period) && decide (period ≤ contractEndPeriod)

/-- An existing company whose benefit is at least four times the coleta may deduct the whole coleta,
like a new company. -/
theorem art8_existing_full_when_large_benefit (b c : Cents) (hc : 0 ≤ c) (hb : 4 * c ≤ b) :
    art8_withinLimit false b c c = true := by
  simp [art8_withinLimit]; unfold Cents at *; omega

/-- Source: DLR 24/2016/M [anexo] art. 8 n.º 1 b)-e) (vigor 2024-07-30). The other cumulative benefits granted by the contract. -/
structure Art8Benefits where
  credit : Rate
  imiExemptOrReduced : Bool
  imtExemptOrReduced : Bool
  stampDutyExempt : Bool
  specialRateQualifiedWorkers : Bool

/-! ## Article 9 — benefit rate -/

/-- Source: DLR 24/2016/M [anexo] art. 9 n.º 2 b) (vigor 2023-01-17). Job-creation majoração by tier. -/
def art9_jobTier (jobs : Nat) : Rate :=
  if 35 ≤ jobs then 7500 else if 20 ≤ jobs then 5000 else if 5 ≤ jobs then 2500 else 0

/-- Source: DLR 24/2016/M [anexo] art. 9 n.os 1-2 (vigor 2023-01-17). Benefit percentage: 25 % + 7,5 % (desertified) + job tier (jobs kept to the end of the contract). -/
def art9_rate (desertified : Bool) (jobsCreatedAndKept : Nat) : Rate :=
  25000 + (if desertified then 7500 else 0) + art9_jobTier jobsCreatedAndKept

/-- Source: DLR 24/2016/M [anexo] art. 9 n.º 5 (vigor 2023-01-17). Total benefit in 10⁻⁵ cent: rate × relevant applications realised. -/
def art9_benefit (desertified : Bool) (jobs : Nat) (relevant : Cents) : Int :=
  scaled relevant (art9_rate desertified jobs)

theorem art9_jobTier_bounds (j : Nat) : 0 ≤ art9_jobTier j ∧ art9_jobTier j ≤ 7500 := by
  unfold art9_jobTier
  repeat' split
  all_goals decide

theorem art9_rate_in_art8_band (d : Bool) (j : Nat) : art8_rateInBand (art9_rate d j) = true := by
  have := art9_jobTier_bounds j
  cases d <;> simp [art8_rateInBand, art9_rate] <;> unfold Rate at * <;> omega

theorem art9_max_reached (j : Nat) (h : 35 ≤ j) : art9_rate true j = 40000 := by
  simp [art9_rate, art9_jobTier, h]

theorem art9_jobTier_mono (a b : Nat) (h : a ≤ b) : art9_jobTier a ≤ art9_jobTier b := by
  unfold art9_jobTier
  repeat' split
  all_goals (unfold Rate at *; omega)

/-! ## Article 11 — relevant applications -/

inductive TangibleKind
  | landExtractive | landOther | buildingProductive | buildingOther | lightVehicle | otherTransport
  | hotelEquipment | furniture | socialEquipment | wasteRecoveryEquipment | notAllocated | productive
  deriving DecidableEq, Repr

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 1 a) (vigor 2024-07-30). Tangible assets that count (other transport is capped separately). -/
def art11_tangibleCounts : TangibleKind → Bool
  | .landOther | .buildingOther | .lightVehicle | .furniture | .socialEquipment | .notAllocated => false
  | _ => true

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 1 a) iv) (vigor 2024-07-30). Other transport may not exceed 20 % of total relevant applications (itself included). -/
def art11_transportOk (transport others : Cents) : Bool := decide (100 * transport ≤ 20 * (others + transport))

theorem art11_transport_cap_iff (t o : Cents) : art11_transportOk t o = true ↔ 4 * t ≤ o := by
  simp [art11_transportOk]; unfold Cents at *; omega

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 1 d) (vigor 2024-07-30). A combination of a), b), c) capped by the largest single category. -/
def art11_combinationBase (a b c : Cents) : Cents := min (a + b + c) (max a (max b c))

theorem art11_combination_le_max (a b c : Cents) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    art11_combinationBase a b c = max a (max b c) := by
  simp only [art11_combinationBase]; unfold Cents at *; omega

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 2 (vigor 2024-07-30). Non-SMEs: technology-transfer intangibles ≤ 50 % of relevant applications. -/
def art11_intangibleOk (isSME : Bool) (intangibles total : Cents) : Bool :=
  isSME || decide (100 * intangibles ≤ 50 * total)

/-- Source: DLR 24/2016/M [anexo] art. 11 n.os 4, 6, 7 (vigor 2024-07-30). Advances (≤ 50 % of each acquisition) and studies count only if made less than a year before the application; used equipment and replacement never count. -/
def art11_advanceEligible (amount cost : Cents) (daysBeforeApplication : Nat) : Bool :=
  decide (100 * amount ≤ 50 * cost) && decide (daysBeforeApplication < 365)

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 7 (vigor 2024-07-30). Studies booked as intangible assets, made less than a year before the application. -/
def art11_studyEligible (bookedIntangible : Bool) (daysBeforeApplication : Nat) : Bool :=
  bookedIntangible && decide (daysBeforeApplication < 365)

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 4 (vigor 2024-07-30). Used equipment and replacement investment are excluded. -/
def art11_notExcluded (used replacement : Bool) : Bool := !used && !replacement

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 9 (vigor 2024-07-30). Minimum years each created job must be kept (al. c) of n.º 8). -/
def art11_jobKeepYears (smeOrSmallMidCap : Bool) : Nat := if smeOrSmallMidCap then 3 else 5

/-- Source: DLR 24/2016/M [anexo] art. 11 n.º 8 (vigor 2024-07-30). Conditions for counting wage costs of al. c): net job increase, each post filled within 3 years and kept for the minimum period. -/
def art11_wageCostsAdmissible (headcountAfter avgPrev12 : Nat) (yearsToFill yearsKept : Nat)
    (smeOrSmallMidCap : Bool) : Bool :=
  decide (avgPrev12 < headcountAfter) && decide (yearsToFill ≤ 3) &&
  decide (art11_jobKeepYears smeOrSmallMidCap ≤ yearsKept)

/-! ## Article 12 — customs simplification -/

/-- Source: DLR 24/2016/M [anexo] art. 12 n.os 2-3 (vigor 1900-01-01). Decision deadline on the AEO request: 50 days from filing, plus days of suspension for clarifications. -/
def art12_decisionDeadline (filedDay suspendedDays : Nat) : Nat := filedDay + 50 + suspendedDays

/-- Source: DLR 24/2016/M [anexo] art. 12 n.º 3 (vigor 1900-01-01). Withdrawal when clarifications are not given within 30 days for a reason imputable to the promoter. -/
def art12_withdrawn (requestDay : Nat) (answerDay : Option Nat) (imputable : Bool) : Bool :=
  imputable && match answerDay with
    | some a => decide (requestDay + 30 < a)
    | none => true

/-! ## Articles 15 and 16 — application and contract (working days) -/

/-- Source: DLR 24/2016/M [anexo] art. 15 n.os 3-4 (vigor 1900-01-01). Sectoral opinions and promoter clarifications: 10 working days each (the latter on pain of withdrawal). -/
def art15_responseDays : Nat := 10

/-- Source: DLR 24/2016/M [anexo] art. 15 n.º 5 (vigor 1900-01-01). IDE submits to the Commission within 40 working days of the application, suspended during n.os 3-4. -/
def art15_ideDeadline (applicationWD suspendedWD : Nat) : Nat := applicationWD + 40 + suspendedWD

/-- Source: DLR 24/2016/M [anexo] art. 15 n.os 6-7 (vigor 1900-01-01). Commission opinion within 60 working days of submission, suspended while it awaits IDE clarifications. -/
def art15_commissionDeadline (submissionWD suspendedWD : Nat) : Nat := submissionWD + 60 + suspendedWD

/-- Source: DLR 24/2016/M [anexo] art. 15 n.º 4 (vigor 1900-01-01). Withdrawal for late clarifications. -/
def art15_withdrawn (requestWD : Nat) (answerWD : Option Nat) : Bool :=
  match answerWD with
  | some a => decide (requestWD + art15_responseDays < a)
  | none => true

/-- Source: DLR 24/2016/M [anexo] art. 16 n.º 4 (vigor 1900-01-01). Contract or addendum approval within 60 working days of the Commission opinion. -/
def art16_approvalDeadline (opinionWD : Nat) : Nat := opinionWD + 60

inductive ApprovalRoute | councilResolution | jointDispatch
  deriving DecidableEq, Repr

/-- Source: DLR 24/2016/M [anexo] art. 16 n.os 1, 3 (vigor 1900-01-01). Contracts are approved by Council resolution; addenda without more benefit or aid intensity by joint dispatch. -/
def art16_route (isAddendum increasesBenefitOrIntensity : Bool) : ApprovalRoute :=
  if isAddendum && !increasesBenefitOrIntensity then .jointDispatch else .councilResolution

/-- Source: DLR 24/2016/M [anexo] art. 16 n.º 1 (vigor 1900-01-01). Contract vigency up to 10 years from the conclusion of the project. -/
def art16_vigencyOk (years : Nat) : Bool := decide (years ≤ 10)

/-- Without suspensions, the whole path from application to contract approval takes at most
160 working days (40 + 60 + 60). -/
theorem art15_16_total (app : Nat) (sub op : Nat) (hs : sub ≤ art15_ideDeadline app 0)
    (ho : op ≤ art15_commissionDeadline sub 0) : art16_approvalDeadline op ≤ app + 160 := by
  simp [art15_ideDeadline, art15_commissionDeadline, art16_approvalDeadline] at *; omega

/-! ## Articles 18 and 21 — hearing and resolution -/

/-- Source: DLR 24/2016/M [anexo] art. 18 n.os 1-2 (vigor 1900-01-01). Deadline (days) for the Commission's reasoned opinion: 60 days after the answer, or after the 30-day answer window. -/
def art18_opinionDeadline (communicationDay : Nat) (answerDay : Option Nat) : Nat :=
  match answerDay with
  | some a => min a (communicationDay + 30) + 60
  | none => communicationDay + 30 + 60

theorem art18_at_most_90 (c : Nat) (a : Option Nat) : art18_opinionDeadline c a ≤ c + 90 := by
  cases a <;> simp [art18_opinionDeadline] <;> omega

/-- Source: DLR 24/2016/M [anexo] art. 21 n.os 1-2 (vigor 1900-01-01). Resolution: total loss since approval, payment within 30 days of notification, then enforcement. -/
def art21_resolution (notificationDay : Nat) (paidDay : Option Nat) : Clawback :=
  { totalLoss := true, payBy := notificationDay + 30,
    enforcement := match paidDay with
      | some p => decide (notificationDay + 30 < p)
      | none => true }

theorem art6_art21_same_frame (n : Nat) (p : Option Nat) : art6_breach n p = art21_resolution n p := rfl

/-! ## Article 22 — RFAI-RAM scope and conditions -/

/-- Source: DLR 24/2016/M [anexo] art. 22 n.º 4 c) (vigor 2024-07-30). Years the assets must be kept: 3 (SME) or 5, or the shorter useful life. -/
def art22_keepYears (isSME : Bool) (usefulLifeYears : Nat) : Nat :=
  min (if isSME then 3 else 5) usefulLifeYears

/-- Source: DLR 24/2016/M [anexo] art. 22 n.º 3 (vigor 2024-07-30). Non-SMEs: b) + c) ≤ 50 % of relevant applications. -/
def art22_intangibleWageOk (isSME : Bool) (intangibles wages total : Cents) : Bool :=
  isSME || decide (100 * (intangibles + wages) ≤ 50 * total)

structure Art22Input where
  sectorInScope : Bool
  organisedAccounts : Bool
  indirectMethods : Bool
  isSME : Bool
  usefulLifeYears : Nat
  yearsKept : Nat
  debtsSettledOrSecured : Bool
  inDifficulty : Bool
  createsAndKeepsJobs : Bool
  intangibles : Cents
  wages : Cents
  total : Cents
  /-- n.º 7: region eligible under art. 107 n.º 3 c) TFEU (art. 45 table) -/
  in107_3c : Bool
  newActivity : Bool

/-- Source: DLR 24/2016/M [anexo] art. 22 n.os 1, 3, 4, 7 (vigor 2024-07-30). RFAI-RAM eligibility. -/
def art22_eligible (i : Art22Input) : Bool :=
  i.sectorInScope && i.organisedAccounts && !i.indirectMethods &&
  decide (art22_keepYears i.isSME i.usefulLifeYears ≤ i.yearsKept) &&
  i.debtsSettledOrSecured && !i.inDifficulty && i.createsAndKeepsJobs &&
  art22_intangibleWageOk i.isSME i.intangibles i.wages i.total &&
  (i.isSME || !i.in107_3c || i.newActivity)

/-- The non-SME cap of the RFAI (art. 22 n.º 3) also counts wage costs; the contractual cap (art. 11 n.º 2)
does not: the same split passes one and fails the other. -/
theorem art11_vs_art22_cap :
    art11_intangibleOk false 400 1000 = true ∧ art22_intangibleWageOk false 400 200 1000 = false := by
  decide

/-! ## Articles 23 and 23-A — RFAI-RAM benefits -/

/-- Source: DLR 24/2016/M [anexo] art. 23-A (vigor 2023-01-17). Deduction rate 40 % for technological activities. -/
def art23A_techRate : Rate := 40000

/-- Source: DLR 24/2016/M [anexo] art. 23 n.º 1 a) (vigor 2023-01-17). Deduction of 35 % of relevant applications (40 % under art. 23-A). -/
def art23_rate (technological : Bool) : Rate := if technological then art23A_techRate else 35000

/-- Source: DLR 24/2016/M [anexo] art. 23 n.º 2 (vigor 2023-01-17). Full coleta for investments in the start-up period and the two following (not after a split); otherwise 50 %. -/
def art23_withinLimit (periodsSinceStart : Nat) (fromSplit : Bool) (coleta d : Cents) : Bool :=
  decide (0 ≤ d) && decide (d ≤ coleta) &&
  ((decide (periodsSinceStart ≤ 2) && !fromSplit) || decide (2 * d ≤ coleta))

/-- Source: DLR 24/2016/M [anexo] art. 23 n.º 3 (vigor 2023-01-17). Carry-forward to the 10 following periods. -/
def art23_periodUsable (investmentPeriod period : Nat) : Bool :=
  decide (investmentPeriod ≤ period) && decide (period ≤ investmentPeriod + 10)

/-- Source: DLR 24/2016/M [anexo] art. 23 n.º 4 (vigor 2023-01-17). IMI/IMT exemptions require recognition of interest by the municipal assembly. -/
def art23_municipalExemption (recognised : Bool) : Bool := recognised

/-- An established company: the contractual limit (art. 8 n.º 3 b)) is never stricter than the RFAI one. -/
theorem art23_le_art8 (k : Nat) (c d b : Cents) (h : art23_withinLimit (k + 3) false c d = true) :
    art8_withinLimit false b c d = true := by
  simp [art23_withinLimit, art8_withinLimit] at *; unfold Cents at *; omega

/-! ## Article 37 — deductible R&D expenses -/

structure Art37Input where
  tangible : Cents            -- a), already proportioned to R&D use
  personnelL4to7 : Cents      -- b)
  personnelL8 : Cents         -- b), n.º 5
  qualifyingSalaries : Cents  -- base of d)
  management : Cents          -- c)
  operating : Cents           -- d)
  contracted : Cents          -- e), entity recognised (art. 37-A)
  fundParticipation : Cents   -- f)
  fundRelated : Bool          -- n.os 8-9
  patentRegistration : Cents  -- g)
  patentAcquisition : Cents   -- h)
  audits : Cents              -- i)
  demonstration : Cents       -- j)
  demoCommunicated : Bool     -- n.º 4
  isSME : Bool                -- n.º 3
  ecoDesign : Bool            -- n.º 6
  thirdPartyOnly : Bool       -- n.º 2

/-- Source: DLR 24/2016/M [anexo] art. 37 n.º 1 d) (vigor 2023-08-02). Operating expenses capped at 55 % of qualifying salaries (10⁻⁵ cent). -/
def art37_operatingCounted (operating salaries : Cents) : Int :=
  min (operating * 100000) (salaries * 55000)

/-- Source: DLR 24/2016/M [anexo] art. 37 n.os 1-6, 8 (vigor 2023-08-02). Deductible R&D expenses in 10⁻⁵ cent. -/
def art37_deductible (i : Art37Input) : Int :=
  let own : Int :=
    i.tangible * 100000 + i.personnelL4to7 * 100000 + i.personnelL8 * 120000 + i.management * 100000 +
    art37_operatingCounted i.operating i.qualifyingSalaries +
    (if i.fundRelated then 0 else i.fundParticipation * 100000) +
    i.patentRegistration * 100000 +
    (if i.isSME then i.patentAcquisition * 100000 else 0) +
    i.audits * 100000 + (if i.demoCommunicated then i.demonstration * 100000 else 0)
  let base := (if i.thirdPartyOnly then 0 else own) + i.contracted * 100000
  if i.ecoDesign then base * 6 / 5 else base

theorem art37_operating_cap (o s : Cents) : art37_operatingCounted o s ≤ s * 55000 :=
  Int.min_le_right _ _

/-! ## Article 37-A — idoneidade recognition -/

/-- Source: DLR 24/2016/M [anexo] art. 37-A n.os 2-4 (vigor 2023-08-02). Recognition (or its renewal after re-evaluation) is valid up to the 12th exercise after the request. -/
def art37A_valid (requestExercise exercise : Nat) : Bool :=
  decide (requestExercise ≤ exercise) && decide (exercise ≤ requestExercise + 12)

/-- Source: DLR 24/2016/M [anexo] art. 37-A n.os 6-8 (vigor 2023-08-02). Contracted R&D (art. 37 n.º 1 e)) counts only if the request preceded the first contract, is mentioned in the application and the declaration was issued. -/
def art37A_contractedCounts (requestDay firstContractDay : Nat) (mentioned declarationIssued : Bool) : Bool :=
  decide (requestDay < firstContractDay) && mentioned && declarationIssued

/-! ## Article 38 — SIFIDE-RAM deduction -/

/-- Source: DLR 24/2016/M [anexo] art. 38 n.º 1 (vigor 2023-08-02). Tax periods starting between 2016-01-01 and 2025-12-31. -/
def art38_periodCovered (periodStart : Date) : Bool :=
  decide ((⟨2016, 1, 1⟩ : Date) ≤ periodStart) && decide (periodStart ≤ (⟨2025, 12, 31⟩ : Date))

/-- Source: DLR 24/2016/M [anexo] art. 38 n.º 1 b) (vigor 2023-08-02). Cap of the incremental deduction: 1 500 000 € (10⁻⁵ cent). -/
def art38_incrementalCap : Int := 150000000 * 100000

/-- Source: DLR 24/2016/M [anexo] art. 38 n.os 1 a), 2 (vigor 2023-08-02). Base rate 32,5 %, +15 points for young SMEs that never used the incremental rate (additive reading). -/
def art38_baseRate (youngSMENoIncremental : Bool) : Rate := if youngSMENoIncremental then 47500 else 32500

/-- Source: DLR 24/2016/M [anexo] art. 38 n.º 1 b), n.º 9 (vigor 2023-08-02). Incremental deduction: 50 % of the excess over the average of the two previous exercises, fund participations (art. 37 f)) excluded, capped at 1 500 000 € (10⁻⁵ cent). -/
def art38_incremental (expenses fundPart prev1 prev2 : Cents) : Int :=
  min art38_incrementalCap (max 0 ((2 * (expenses - fundPart) - prev1 - prev2) * 25000))

/-- Source: DLR 24/2016/M [anexo] art. 38 n.os 1, 2, 10, 12 (vigor 2023-08-02). Deduction generated in a period (10⁻⁵ cent), before the coleta limit; expenses net of non-repayable State grants. -/
def art38_deduction (periodStart : Date) (expenses fundPart prev1 prev2 : Cents) (youngSMENoIncremental : Bool)
    (fundedBySifideFund communicationsMade : Bool) : Int :=
  if !art38_periodCovered periodStart || fundedBySifideFund then 0 else
  let fp := if communicationsMade then fundPart else 0
  let e := expenses - (fundPart - fp)
  scaled e (art38_baseRate youngSMENoIncremental) + art38_incremental e fp prev1 prev2

/-- Source: DLR 24/2016/M [anexo] art. 38 n.os 1, 4 (vigor 2023-08-02). Use up to the coleta, in the period or the 12 following. -/
def art38_periodUsable (expensePeriod period : Nat) : Bool :=
  decide (expensePeriod ≤ period) && decide (period ≤ expensePeriod + 12)

/-- Source: DLR 24/2016/M [anexo] art. 38 n.º 7 a) (vigor 2023-08-02). Add-back on selling fund units before 10 years: deducted amount × missing months / 120 (floor). -/
def art38_unitSaleAddBack (deducted : Cents) (monthsHeld : Nat) : Cents :=
  if monthsHeld < 120 then deducted * ((120 - monthsHeld : Nat) : Int) / 120 else 0

/-- Source: DLR 24/2016/M [anexo] art. 38 n.º 7 b) (vigor 2023-08-02). Trigger: the fund has not invested 85 % in R&D companies within three years. -/
def art38_fundBreach (contributions investedWithin3y : Cents) : Bool :=
  decide (100 * investedWithin3y < 85 * contributions)

theorem art38_incremental_le_cap (e f p q : Cents) : art38_incremental e f p q ≤ art38_incrementalCap :=
  Int.min_le_left _ _

theorem art38_majoracao_readings_differ : art38_baseRate true ≠ 32500 * 115 / 100 := by decide

theorem art38_window_closed : art38_periodCovered ⟨2026, 1, 1⟩ = false := by decide

end Law.Acts.DLR_24_2016_M.P013
