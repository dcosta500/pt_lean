import Law.Common

/-!
# Lei 53-A/2006 (Orçamento do Estado para 2007): cativações, property proceeds, retentions, public
# employment, CGA contributions, local finance, social security, IRC/IVA/IEC/IMV/EBF/LGT transitional rules

## Articles formalized
* 2: captive shares (40 % LPM, 7,5 % chapter 50 national financing, 5 % acquisitions/variable allowances of the
  services and autonomous funds except SNS and higher education); release only for exceptional reasons, by the
  finance minister, or (n.º 3 items of the Assembleia da República budget) by the President of the AR on proposal.
* 4: share of the proceeds of sale/encumbrance of State property that may revert (25 % default, 75 % MNE/MAI for the
  listed purposes, 100 % defence/justice for the listed purposes, 100 % Casa Pia sales), the n.º 3 higher
  percentage, and the n.º 6 remainder as State revenue.
* 12: retention of transfers (eligible creditors, 5 % cap for the regions, 20 % cap for municipalities, retention
  for late information imputable to the bodies).
* 14, 15 n.º 2, 16, 17: the 2007 suspensions of mobility, staffing-plan changes and career revisions, with their
  exceptions, and the 2007 requirement of the finance minister's opinion on admissions.
* 19: CGA employer contribution (15 %, 7,5 %, 3,75 %) and the n.º 3 override.
* 24: municipal and parish shares in State taxes for 2007 (amounts, FEF 50/50 split, FCM contributors and
  beneficiaries, the n.º 5 and n.º 10 bounds versus 2006, FSM and FFF distribution weights, local taxes).
* 32: 0,2 % retention of municipal funds (one tenth to DGAL, the rest to the GAT's body; none if the GAT is extinct).
* 33: municipal borrowing limits for 2007 (MLP debt ≤ revenue base, net debt ≤ 125 %), net debt definition,
  10 % reduction of the excess, exemptions of n.º 5-7, FEF cut of n.º 8.
* 39: instalment payment of social-security debts in execution.
* 41: social-security exemption for net job creation in interior areas (3 / 5 years, reductions in years 4 and 5,
  once per worker, net creation).
* 44 n.º 2-4: reallocation between functional headings of the social-security budget (2 M€ cap).
* 54: fleet-renewal relief (gain counted at 20 %), expiring 2008-12-31.
* 57: IRC transitional rules (n.º 1 provision top-ups; n.º 2 a), f), j)).
* 62 n.º 2: options of taxpayers who renounced the art. 12 n.º 1 d) CIVA exemption.
* 70 n.º 2: grandfathered IEC benefits (50 000 t per operator, until their term).
* 72: additional levy on petroleum products (0,005 €/l petrol, 0,0025 €/l diesel) and the 30 M€ annual cap.
* 73: legislative authorization (35 € and 9 € per 1000 kg ceilings; exemption scope).
* 81: 2,1 % update of the IMV tables.
* 88 a), c), d), e), h), i): EBF transitional regime (2006 cut-off, 180-day notification, 90-day request, 10 %/year
  recapture of cooperative deductions).
* 91: transitional application of the repeal of LGT art. 49 n.º 2.

## Modelling choices and readings
* Money in cents, rates in milli-percent, products kept exact (units of 10⁻⁵ cent); percentage caps compared by
  cross-multiplying. Judgment facts (exceptional reasons, "casos especiais devidamente fundamentados", ministerial
  authorizations, imputability) are `Bool` inputs.
* Entry into force: art. 163, 2007-01-01. The "até 31 de Dezembro de 2007" suspensions are applied to acts dated in
  [2007-01-01, 2007-12-31].
* 2 n.º 4/5: n.º 4 says release is "sempre sujeita à autorização do ministro"; n.º 5 gives the AR-budget release to the
  President of the AR. Reading A (n.º 5 is special and replaces the minister) vs reading B (both needed):
  `ar_release_readings_differ`. Not a finding: the AR's budgetary autonomy makes A the natural reading.
* 4: the caps of n.º 2, 4 and 5 are read as alternatives to n.º 1 (the larger cap applies when the purpose matches),
  not as additions. n.º 2 is read literally: MNE or MAI property may fund either listed purpose. n.º 5 covers only
  "alienação", so an encumbrance of Casa Pia property falls under n.º 1 (`casaPia_encumbrance_general_cap`).
* 12 n.º 2/3 and 32: caps applied exactly, no rounding.
* 24 n.º 3: the FEF (1 795 265 199 €) is odd, so each half is 897 632 599,50 € (exact in cents; noted, not a finding).
  `participation_total` shows FEF + FSM + IRS = the n.º 1 global amount; `fsm_weights_sum`, `fff_weights_sum`
  check the distribution keys. `bounds_satisfiable` shows the n.º 5 bounds (ceiling 105 %, floors 95 % / 100 %) are
  never contradictory, even for a Rede Natura municipality that is also an FCM contributor.
* 33 n.º 4: "sob pena de correspondente redução das transferências" is read as a 2008 cut equal to the shortfall
  against the required 10 % reduction. n.º 8 needs the Lei 60-A/2005 limits, which are not read here: the 2006
  excess is an input.
* 41: the exemption is modelled per contract year in thirds of the normal contribution; n.º 3 applies to the n.º 1
  cases only (for young entrepreneurs years 4-5 are already exempt by n.º 2, `young_never_worse`). "Até 31 de
  Dezembro de 2010" is read as a limit on the hiring date (the alternative, that exemptions stop running on that
  date, is not modelled).
* 54: sold vehicles need "peso igual ou superior a 12 t" but replacement vehicles "peso superior a 12 t"
  (`twelve_tonne_asymmetry`); a vehicle first registered exactly on 2006-10-01 is neither old nor new. Both
  noted as drafting choices, not findings. The 2008-12-31 expiry is applied to the sale date.
* 57 n.º 2 j): one fifth per exercise starting 2006..2010 (`transition_spread_complete`).
* 88 c): the 180 days are counted in calendar days from 2007-01-01 (deadline 2007-06-30). 88 i): the uplift is
  10 % × whole years elapsed per annual deduction.
* 88 l) refers to the interior-area social-security exemption as "artigo 39.º da presente lei", but in the DB art. 39
  is "Dívidas à segurança social" and the exemption is art. 41 (read in this session). Drafting slip with an
  unambiguous descriptive target: noted, not a finding.
* 91: "período superior a um ano de paragem" is measured at the entry into force of the law.

## Findings
None.

## Left out
2 n.º 4 amounts (decided by the minister), 4 n.º 7 (remission to Portaria 131/94), 12 n.º 4 terms (remitted to the
execution decree-law), 15 n.º 1 (keeps the DL 184/89 art. 25 system suspended, nothing to compute), 17 n.º 3,
24 n.º 9 and 12 (remissions), 33 n.º 3 beyond liabilities − assets, 41 n.º 4 details of "relações especiais",
44 n.º 1 (2007 financing within map X), 57 n.º 2 b)-e), g)-i), l) and n.º 3 (accounting qualifications),
70 n.º 1 and 62 n.º 1 (repeals), 73 n.º 1 d) and n.º 2, 88 b), f), g), j), l). Art. 26 is triaged.
-/

namespace Law.Acts.Lei_53_A_2006.P013

open Law

/-- Source: Lei 53-A/2006 [decreto] art. 163 (vigor 1900-01-01). Entry into force on 1 January 2007. -/
def entryIntoForce : Date := ⟨2007, 1, 1⟩

/-- End of the 2007 suspensions ("até 31 de Dezembro de 2007"). -/
def end2007 : Date := ⟨2007, 12, 31⟩

/-- Whether a date falls in the 2007 suspension window. -/
def in2007Window (d : Date) : Bool := decide (entryIntoForce ≤ d) && decide (d ≤ end2007)

/-! ## Art. 2 — cativações -/

/-- Budget items subject to cativação. -/
inductive CaptiveItem
  | militaryProgramming          -- n.º 1, Lei de Programação Militar
  | chapter50National            -- n.º 2, chapter 50 in national financing
  | acquisitionsVariable (snsOrHigherEd : Bool)  -- n.º 3, services and autonomous funds of map VII
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 2 n.º 1-3 (vigor 1900-01-01). Captive share of each item (milli-percent). -/
def captiveRate : CaptiveItem → Rate
  | .militaryProgramming => 40000
  | .chapter50National => 7500
  | .acquisitionsVariable false => 5000
  | .acquisitionsVariable true => 0
  | .other => 0

/-- Captive amount, exact (units of 10⁻⁵ cent). -/
def captiveAmount (i : CaptiveItem) (budgeted : Cents) : Int := scaled budgeted (captiveRate i)

/-- Who decides a release. -/
inductive ReleaseDecider | financeMinister | presidentAR
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 2 n.º 4-5 (vigor 1900-01-01). Competent body: the President of the AR for
n.º 3 items of the AR budget, otherwise the finance minister. -/
def releaseDecider (i : CaptiveItem) (arBudget : Bool) : ReleaseDecider :=
  match i with
  | .acquisitionsVariable false => if arBudget then .presidentAR else .financeMinister
  | _ => .financeMinister

structure ReleaseRequest where
  item : CaptiveItem
  arBudget : Bool
  exceptionalReasons : Bool
  ministerAuthorizes : Bool
  presidentARDecides : Bool
  councilProposal : Bool   -- proposal of the Conselho de Administração (n.º 5)

/-- Source: Lei 53-A/2006 [decreto] art. 2 n.º 4-5 (vigor 1900-01-01). Release allowed, reading A: n.º 5 replaces the
minister for the AR budget; exceptional reasons always required. -/
def releaseAllowedA (r : ReleaseRequest) : Bool :=
  r.exceptionalReasons &&
  match releaseDecider r.item r.arBudget with
  | .presidentAR => r.presidentARDecides && r.councilProposal
  | .financeMinister => r.ministerAuthorizes

/-- Source: Lei 53-A/2006 [decreto] art. 2 n.º 4-5 (vigor 1900-01-01). Reading B: the minister's authorization
("sempre") is needed in addition to the President's decision. -/
def releaseAllowedB (r : ReleaseRequest) : Bool :=
  releaseAllowedA r && r.ministerAuthorizes

theorem ar_release_readings_differ :
    let r : ReleaseRequest := ⟨.acquisitionsVariable false, true, true, false, true, true⟩
    releaseAllowedA r = true ∧ releaseAllowedB r = false := by decide

/-- SNS and higher-education services carry no n.º 3 cativação. -/
theorem sns_higherEd_exempt (b : Cents) : captiveAmount (.acquisitionsVariable true) b = 0 := by
  simp [captiveAmount, captiveRate, scaled]

/-! ## Art. 4 — proceeds of sale and encumbrance of State property -/

inductive Patrimony | general | foreignOrInternal | defenceOrJustice | casaPia
  deriving DecidableEq, Repr

inductive Purpose
  | securityForces | diplomaticPremises      -- n.º 2 a), b)
  | defenceFundsInfra | justicePensionsInfra  -- n.º 4 a), b)
  | casaPiaHousing                          -- n.º 5
  | ownInstallations                        -- n.º 3
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 4 n.º 1, 2, 4, 5 (vigor 1900-01-01). Statutory cap of the share that may be
allocated (milli-percent); `isSale` distinguishes alienação from oneração (n.º 5 covers sales only). -/
def statutoryCap (p : Patrimony) (u : Purpose) (isSale : Bool) : Rate :=
  match p, u with
  | .foreignOrInternal, .securityForces => 75000
  | .foreignOrInternal, .diplomaticPremises => 75000
  | .defenceOrJustice, .defenceFundsInfra => 100000
  | .defenceOrJustice, .justicePensionsInfra => 100000
  | .casaPia, .casaPiaHousing => if isSale then 100000 else 25000
  | _, _ => 25000

/-- Source: Lei 53-A/2006 [decreto] art. 4 n.º 1-5 (vigor 1900-01-01). Allocation of `share` (milli-percent) is
allowed within the cap, or above it under a n.º 3 ministerial decision (special justified case, own
installations purpose) up to the fixed percentage. -/
def allocationAllowed (p : Patrimony) (u : Purpose) (isSale : Bool) (share : Rate)
    (specialCase ministerFixed : Bool) (fixedRate : Rate) : Bool :=
  decide (0 ≤ share) && decide (share ≤ 100000) &&
  (decide (share ≤ statutoryCap p u isSale) ||
    (specialCase && ministerFixed && u == .ownInstallations && decide (share ≤ fixedRate)))

/-- Source: Lei 53-A/2006 [decreto] art. 4 n.º 6 (vigor 1900-01-01). State revenue: the remainder (units 10⁻⁵ cent). -/
def stateRevenue (proceeds : Cents) (share : Rate) : Int := proceeds * 100000 - scaled proceeds share

theorem cap_bounds (p u s) : 25000 ≤ statutoryCap p u s ∧ statutoryCap p u s ≤ 100000 := by
  cases p <;> cases u <;> cases s <;> decide

theorem casaPia_encumbrance_general_cap : statutoryCap .casaPia .casaPiaHousing false = 25000 := rfl

theorem stateRevenue_nonneg (p u s share sc mf fr) (proceeds : Cents) (h0 : 0 ≤ proceeds)
    (h : allocationAllowed p u s share sc mf fr = true) : 0 ≤ stateRevenue proceeds share := by
  simp [allocationAllowed] at h
  have hs : share ≤ 100000 := h.1.2
  unfold stateRevenue scaled
  have hm : proceeds * share ≤ proceeds * 100000 := Int.mul_le_mul_of_nonneg_left hs h0
  exact Int.sub_nonneg.mpr hm

/-! ## Art. 12 — retention of transfers -/

inductive Recipient | autonomousBody | region | municipality
  deriving DecidableEq, Repr

inductive Creditor | cga | adse | sns | socialSecurity | dgt | taxes | euFunds | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Creditors whose debts justify retention. -/
def eligibleCreditor : Creditor → Bool
  | .other => false
  | _ => true

/-- Source: Lei 53-A/2006 [decreto] art. 12 n.º 1-3 (vigor 1900-01-01). Retention of `amount` against a transfer
(annual for the regions, global for municipalities) for a due and exigible debt: 5 % cap for regions, 20 % for
municipalities, none stated for autonomous bodies. -/
def retentionAllowed (r : Recipient) (c : Creditor) (dueAndExigible : Bool) (amount transfer : Cents) : Bool :=
  eligibleCreditor c && dueAndExigible && decide (0 ≤ amount) && decide (amount ≤ transfer) &&
  match r with
  | .region => decide (amount * 100 ≤ transfer * 5)
  | .municipality => decide (amount * 100 ≤ transfer * 20)
  | .autonomousBody => true

/-- Source: Lei 53-A/2006 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Retention/refusal of advances for information
not timely provided for a reason imputable to the bodies, until remedied. -/
def informationRetention (notTimely imputable remedied : Bool) : Bool := notTimely && imputable && !remedied

/-! ## Arts. 14-17 — public employment in 2007 -/

structure Mobility where
  date : Date
  fromRegionalOrLocal : Bool
  toStateAdministration : Bool
  toSNBPCPost : Bool        -- technical, operational or command post of the SNBPC
  jointDispatch : Bool      -- n.º 3 joint despacho of the two ministers
  originAuthorization : Bool

/-- Source: Lei 53-A/2006 [decreto] art. 14 n.º 1-3 (vigor 1900-01-01). Mobility from regional/local to State
administration in 2007 only to SNBPC posts, by joint despacho with prior authorization of the origin service. -/
def mobilityPermitted (m : Mobility) : Bool :=
  if m.fromRegionalOrLocal && m.toStateAdministration && in2007Window m.date then
    m.toSNBPCPost && m.jointDispatch && m.originAuthorization
  else true

/-- Source: Lei 53-A/2006 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Changes to staffing plans in 2007 only if needed
to comply with the law or execute judgments, or if they reduce expenditure. -/
def staffingChangeAllowed (d : Date) (requiredByLaw judgment reducesExpense : Bool) : Bool :=
  !in2007Window d || requiredByLaw || judgment || reducesExpense

/-- Source: Lei 53-A/2006 [decreto] art. 16 (vigor 1900-01-01). Career revisions in 2007 only under RCM 109/2005 or
when needed to comply with the law or execute judgments. -/
def careerRevisionAllowed (d : Date) (fromRCM109_2005 requiredByLaw judgment : Bool) : Bool :=
  !in2007Window d || fromRCM109_2005 || requiredByLaw || judgment

/-- Expenditure reduction justifies a staffing-plan change but not a career revision. -/
theorem expense_reduction_only_for_staffing :
    staffingChangeAllowed ⟨2007, 6, 1⟩ false false true = true ∧
    careerRevisionAllowed ⟨2007, 6, 1⟩ false false false = false := by decide

inductive AdmissionAct
  | dl252_97Dispatch      -- a) arts. 3-5 DL 252/97 and polytechnic equivalents
  | teachingCareerDispatch -- b) ECD art. 20 n.º 3
  | armedForcesAdmission  -- c) EMFAR art. 195 n.º 2
  | militarizedPolice     -- d)
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 17 n.º 1-2 (vigor 1900-01-01). Acts needing the favourable opinion of the
finance minister in 2007. -/
def needsFinanceOpinion (d : Date) (a : AdmissionAct) : Bool :=
  in2007Window d && a != .other

/-- Source: Lei 53-A/2006 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Validity of such an act. -/
def admissionActValid (d : Date) (a : AdmissionAct) (favourableOpinion : Bool) : Bool :=
  !needsFinanceOpinion d a || favourableOpinion

/-! ## Art. 19 — CGA contributions -/

inductive CgaEmployer
  | legallyObliged      -- n.º 1 a), incl. municipalities and regional services
  | newlyCovered        -- n.º 1 b), universities, polytechnics, other autonomous entities
  | survivorOnly        -- n.º 2
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 19 n.º 1-2 (vigor 1900-01-01). Monthly employer contribution rate. -/
def cgaRate : CgaEmployer → Rate
  | .legallyObliged => 15000
  | .newlyCovered => 7500
  | .survivorOnly => 3750

/-- Source: Lei 53-A/2006 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Rate applied: the art. 19 rate prevails, except
for entities whose pension liabilities were transferred with a contribution equal to the general-regime employer
rate. -/
def applicableCgaRate (e : CgaEmployer) (transferredRgssEquivalent : Bool) (rgssEmployerRate : Rate) : Rate :=
  if transferredRgssEquivalent then rgssEmployerRate else cgaRate e

theorem cga_rates_halve :
    cgaRate .newlyCovered * 2 = cgaRate .legallyObliged ∧
    cgaRate .survivorOnly * 2 = cgaRate .newlyCovered := by decide

/-! ## Art. 24 — municipal and parish shares in State taxes (2007) -/

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Global municipal participation (cents). -/
def globalParticipation : Cents := 229841859500
/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 2 a) (vigor 1900-01-01). FEF (cents). -/
def fef : Cents := 179526519900
/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 2 b) (vigor 1900-01-01). FSM (cents). -/
def fsm : Cents := 14838621900
/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 2 c) (vigor 1900-01-01). IRS participation (cents) and its 5 % rate. -/
def irsParticipation : Cents := 35476717700
def irsShareRate : Rate := 5000

theorem participation_total : fef + fsm + irsParticipation = globalParticipation := by decide

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 3 (vigor 1900-01-01). FGM and FCM: half of the FEF each (cents). -/
def fgm : Cents := fef / 2
def fcm : Cents := fef - fef / 2

theorem fef_halves_exact : fgm = fcm ∧ fgm + fcm = fef := by decide

inductive FcmRole | contributor | beneficiary | neutral
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 4 (vigor 1900-01-01). FCM role from local-tax per capita vs the
national average (> 1,25 contributor, < 0,75 beneficiary). -/
def fcmRole (perCapita avg : Int) : FcmRole :=
  if perCapita * 100 > avg * 125 then .contributor
  else if perCapita * 100 < avg * 75 then .beneficiary
  else .neutral

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Admissible participation `p` given the 2006
participation: ceiling +5 %; floor −5 % for contributors (> 1,25); floor 100 % for < 0,75 or > 50 % Rede Natura. -/
def municipalBoundsOk (perCapita avg : Int) (naturaOverHalf : Bool) (p p2006 : Cents) : Bool :=
  decide (p * 100 ≤ p2006 * 105) &&
  (fcmRole perCapita avg != .contributor || decide (p * 100 ≥ p2006 * 95)) &&
  ((fcmRole perCapita avg != .beneficiary && !naturaOverHalf) || decide (p ≥ p2006))

theorem bounds_satisfiable (pc avg : Int) (n : Bool) (p2006 : Int) (h : 0 ≤ p2006) :
    municipalBoundsOk pc avg n p2006 p2006 = true := by
  have h1 : p2006 * 100 ≤ p2006 * 105 := by omega
  have h2 : p2006 * 95 ≤ p2006 * 100 := by omega
  simp [municipalBoundsOk, h1, h2]

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 10 (vigor 1900-01-01). Parish FFF bounds (as n.º 5, by the
municipality's per capita, without the Rede Natura criterion). -/
def parishBoundsOk (perCapita avg : Int) (p p2006 : Cents) : Bool :=
  municipalBoundsOk perCapita avg false p p2006

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 6 (vigor 1900-01-01). FSM keys: 29,5 % pre-school, 70,5 % 1st cycle. -/
def fsmPreSchool : Rate := 29500
def fsmFirstCycle : Rate := 70500

theorem fsm_weights_sum : fsmPreSchool + fsmFirstCycle = 100000 := by decide

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 7 (vigor 1900-01-01). FFF global amount (cents). -/
def fff : Cents := 19384293600

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 8 (vigor 1900-01-01). FFF keys: typology (14/11/25), equal 5,
inhabitants 30, area 15. -/
def fffUrban : Rate := 14000
def fffMedium : Rate := 11000
def fffRural : Rate := 25000
def fffEqual : Rate := 5000
def fffInhabitants : Rate := 30000
def fffArea : Rate := 15000

theorem fff_weights_sum :
    fffUrban + fffMedium + fffRural = 50000 ∧
    fffUrban + fffMedium + fffRural + fffEqual + fffInhabitants + fffArea = 100000 := by decide

/-- Source: Lei 53-A/2006 [decreto] art. 24 n.º 11 (vigor 1900-01-01). Local taxes = IMI + IMT + IMV + IRS share. -/
def localTaxes (imi imt imv irsShare : Cents) : Cents := imi + imt + imv + irsShare

/-! ## Art. 32 — retention of municipal funds -/

/-- Source: Lei 53-A/2006 [decreto] art. 32 n.º 1, 2, 4 (vigor 1900-01-01). Retention of 0,2 %: (DGAL part 0,02 %,
GAT part 0,18 %) of the funds, exact (10⁻⁵ cent); nothing if the GAT is extinct. -/
def gatRetention (funds : Cents) (gatExtinct : Bool) : Int × Int :=
  if gatExtinct then (0, 0) else (scaled funds 20, scaled funds 180)

theorem gatRetention_total (f : Cents) :
    (gatRetention f false).1 + (gatRetention f false).2 = scaled f 200 := by
  simp [gatRetention, scaled]; omega

inductive GatBody | ccdr | metroArea | municipalAssociation
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 32 n.º 2-3 (vigor 1900-01-01). Beneficiary of the GAT part. -/
def gatBeneficiary (inLisbonOrPortoMA : Bool) (dependsOn : GatBody) : GatBody :=
  if inLisbonOrPortoMA then .metroArea else dependsOn

/-! ## Art. 33 — municipal borrowing in 2007 -/

structure MunicipalDebt where
  taxRevenue : Cents        -- previous-year municipal taxes
  stateShares : Cents       -- art. 24 participations
  derrama : Cents
  selProfits : Cents        -- share in results of local public companies
  mlpDebt : Cents
  liabilities : Cents
  assets : Cents
  urbanRehab : Cents        -- n.º 5
  urbanRehabAuthorized : Bool
  euLoan : Cents            -- n.º 6
  euNationalPublicShare : Cents
  euFederOrCohesion : Bool
  euAuthorized : Bool
  calamity : Cents          -- n.º 7

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Revenue base of the limits. -/
def revenueBase (m : MunicipalDebt) : Cents := m.taxRevenue + m.stateShares + m.derrama + m.selProfits

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Net debt = liabilities − assets. -/
def netDebt (m : MunicipalDebt) : Cents := m.liabilities - m.assets

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 6 (vigor 1900-01-01). EU-cofinanced loan exemptable: FEDER/Cohesion,
authorized, credit ≤ 75 % of the national public share. -/
def euLoanExempt (m : MunicipalDebt) : Bool :=
  m.euFederOrCohesion && m.euAuthorized && decide (m.euLoan * 100 ≤ m.euNationalPublicShare * 75)

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 5-7 (vigor 1900-01-01). Amount excluded from the limits. -/
def exemptAmount (m : MunicipalDebt) : Cents :=
  (if m.urbanRehabAuthorized then m.urbanRehab else 0) +
  (if euLoanExempt m then m.euLoan else 0) + m.calamity

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Excess over the MLP limit (100 % of the base). -/
def mlpExcess (m : MunicipalDebt) : Cents := max 0 (m.mlpDebt - exemptAmount m - revenueBase m)

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Excess over the net-debt limit (125 %), in
hundredths of a cent. -/
def netExcess100 (m : MunicipalDebt) : Int := max 0 ((netDebt m - exemptAmount m) * 100 - revenueBase m * 125)

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 4 (vigor 1900-01-01). 2008 transfer cut: shortfall of the 2007
reduction against 10 % of the excess (all in hundredths of a cent; `excess100` = excess × 100). -/
def transferCut2008 (excess100 reduction : Int) : Int := max 0 (excess100 / 10 - reduction * 100)

/-- Source: Lei 53-A/2006 [decreto] art. 33 n.º 8 (vigor 1900-01-01). FEF cut equal to the excess over the Lei
60-A/2005 art. 33 net-debt limits (input). -/
def fefCut (excessUnder2006Limits : Cents) : Cents := max 0 excessUnder2006Limits

/-- Reducing by at least 10 % of the excess avoids any cut. -/
theorem no_cut_if_reduced (e r : Int) (h : e / 10 ≤ r * 100) : transferCut2008 e r = 0 := by
  unfold transferCut2008; omega

/-! ## Art. 39 — instalments of social-security debts -/

/-- Source: Lei 53-A/2006 [decreto] art. 39 (vigor 1900-01-01). Monthly equal instalments may be requested if the
execution was instituted by 2006-12-31, before the sale of the seized assets, and the debtor never breached an
IGFSS instalment agreement. -/
def instalmentsAvailable (instituted : Date) (beforeSale breachedAgreement : Bool) : Bool :=
  decide (instituted ≤ ⟨2006, 12, 31⟩) && beforeSale && !breachedAgreement

/-! ## Art. 41 — exemption for net job creation in interior areas -/

/-- Source: Lei 53-A/2006 [decreto] art. 41 n.º 1-3 (vigor 1900-01-01). Contribution due in contract year `k`
(1-based), in thirds of the normal contribution: years 1-3 exempt (1-5 for young entrepreneurs), year 4 reduced
by two thirds, year 5 by one third. -/
def dueThirds (youngEntrepreneur : Bool) (k : Nat) : Nat :=
  if k ≤ 3 then 0
  else if youngEntrepreneur && k ≤ 5 then 0
  else if k = 4 then 1
  else if k = 5 then 2
  else 3

theorem young_never_worse (k : Nat) : dueThirds true k ≤ dueThirds false k := by
  unfold dueThirds; split <;> simp_all <;> split <;> omega

/-- Source: Lei 53-A/2006 [decreto] art. 41 n.º 5-6 (vigor 1900-01-01). Net job creation: positive difference of
eligible hires and exits of equivalent workers, household members excluded. -/
def netJobCreation (hires exits familyHires familyExits : Nat) : Nat :=
  (hires - familyHires) - (exits - familyExits)

/-- Source: Lei 53-A/2006 [decreto] art. 41 n.º 1, 4 (vigor 1900-01-01). Eligibility of a hire: open-ended contract
from 2007-01-01 to 2010-12-31 in an interior area (EBF art. 39.º-B), counting as net creation, first grant for that
worker in the entity or related entities. -/
def exemptionEligible (hire : Date) (openEnded interiorArea netCreation firstGrantForWorker : Bool) : Bool :=
  decide (entryIntoForce ≤ hire) && decide (hire ≤ ⟨2010, 12, 31⟩) &&
  openEnded && interiorArea && netCreation && firstGrantForWorker

/-! ## Art. 44 — reallocation within the social-security budget -/

/-- Source: Lei 53-A/2006 [decreto] art. 44 n.º 2-4 (vigor 1900-01-01). Transfer «Formação profissional» →
«Administração» for credit-line charges; «Administração» → «Formação profissional» up to 2 000 000 € if the credit
line is not used; both need the two ministers' authorization. -/
def reallocationAllowed (toAdministration : Bool) (amount : Cents) (forCreditLineCharges creditLineUsed
    ministersAuthorize : Bool) : Bool :=
  ministersAuthorize &&
  if toAdministration then forCreditLineCharges
  else !creditLineUsed && decide (amount ≤ 200000000)

/-! ## Art. 54 — fleet renewal -/

structure FleetSale where
  soldWeightKg : Nat
  soldAcquired : Date
  soldFirstReg : Date
  saleDate : Date
  freightUse : Bool
  newWeightKg : Nat
  newFirstReg : Date
  newFreightUse : Bool
  reinvestYearOffset : Nat  -- exercise of reinvestment − exercise of sale
  reinvested : Cents
  realization : Cents

def cutoff : Date := ⟨2006, 10, 1⟩

/-- Source: Lei 53-A/2006 [decreto] art. 54 n.º 1-2 (vigor 1900-01-01). Conditions of the relief. -/
def fleetQualifies (s : FleetSale) : Bool :=
  decide (s.soldWeightKg ≥ 12000) && decide (s.soldAcquired < cutoff) && decide (s.soldFirstReg < cutoff) &&
  s.freightUse && decide (s.newWeightKg > 12000) && decide (cutoff < s.newFirstReg) && s.newFreightUse &&
  decide (s.reinvestYearOffset ≤ 2) && decide (s.reinvested ≥ s.realization) &&
  decide (s.saleDate ≤ ⟨2008, 12, 31⟩)

/-- Source: Lei 53-A/2006 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Net gain counted (10⁻⁵ cent): 20 % if the
relief applies and the difference is positive, else in full. -/
def countedGain (s : FleetSale) (netGain : Cents) : Int :=
  if fleetQualifies s && decide (netGain > 0) then scaled netGain 20000 else scaled netGain 100000

/-- A 12-tonne vehicle may be sold under the relief but cannot be the replacement. -/
theorem twelve_tonne_asymmetry :
    decide (12000 ≥ 12000) = true ∧ decide (12000 > 12000) = false := by decide

/-! ## Art. 57 — IRC transitional rules -/

/-- Source: Lei 53-A/2006 [decreto] art. 57 n.º 1 (vigor 1900-01-01). Top-ups of the provisions are not deductible
while the end-of-period balance exceeds the art. 35.º-A limits. -/
def provisionTopUpDeductible (balance limit : Cents) : Bool := decide (balance ≤ limit)

/-- Source: Lei 53-A/2006 [decreto] art. 57 n.º 2 a) (vigor 1900-01-01). Fair-value changes of FVTPL instruments are
taxable unless a stake > 5 % of share capital or an unlisted equity instrument. -/
def fairValueTaxable (stake : Rate) (isEquity listed : Bool) : Bool :=
  !(decide (stake > 5000)) && !(isEquity && !listed)

/-- Source: Lei 53-A/2006 [decreto] art. 57 n.º 2 f) (vigor 1900-01-01). Multi-year economic projection charges:
annual deduction at most one third of the charge (equal parts over ≥ 3 years). -/
def projectionDeductionOk (charge annual : Cents) : Bool := decide (annual * 3 ≤ charge)

/-- Source: Lei 53-A/2006 [decreto] art. 57 n.º 2 j) (vigor 1900-01-01). Transition variations: one fifth in each
exercise starting 2006..2010 (10⁻⁵ cent). -/
def transitionShare (exerciseYear : Nat) (variation : Cents) : Int :=
  if 2006 ≤ exerciseYear ∧ exerciseYear ≤ 2010 then scaled variation 20000 else 0

theorem transition_spread_complete (v : Cents) :
    transitionShare 2006 v + transitionShare 2007 v + transitionShare 2008 v + transitionShare 2009 v +
      transitionShare 2010 v = scaled v 100000 := by
  simp [transitionShare, scaled]; omega

/-! ## Art. 62 — IVA, renunciation of the art. 12 n.º 1 d) exemption -/

/-- Source: Lei 53-A/2006 [decreto] art. 62 n.º 2 (vigor 1900-01-01). With the five-year period still running, the
taxpayer may stay taxed until it ends, or return to exemption from the entry into force if requirements are met
and art. 12 n.º 3 a) and b) are complied with. -/
def mayStayTaxed (yearsSinceRenunciation : Nat) : Bool := decide (yearsSinceRenunciation < 5)

def mayReturnToExemption (yearsSinceRenunciation : Nat) (requirementsMet compliedAB : Bool) : Bool :=
  decide (yearsSinceRenunciation < 5) && requirementsMet && compliedAB

/-! ## Art. 70 — grandfathered IEC benefits -/

/-- Source: Lei 53-A/2006 [decreto] art. 70 n.º 2 (vigor 1900-01-01). Quantity (t) still benefiting: acquired under
art. 71 n.º 1 j), recognized pilot project, within validity, capped at 50 000 t per operator. -/
def grandfatheredTonnes (acquiredUnderJ recognizedPilot withinValidity : Bool) (tonnes : Nat) : Nat :=
  if acquiredUnderJ && recognizedPilot && withinValidity then min tonnes 50000 else 0

/-! ## Art. 72 — additional levy on petroleum products -/

/-- Source: Lei 53-A/2006 [decreto] art. 72 n.º 1 (vigor 1900-01-01). Fund revenue in units of 10⁻⁴ €: 0,005 €/l
petrol, 0,0025 €/l diesel (road and coloured), capped at 30 000 000 € a year. -/
def fundRevenue (petrolLitres dieselLitres : Nat) : Nat :=
  min (50 * petrolLitres + 25 * dieselLitres) 300000000000

theorem fundRevenue_capped (p d : Nat) : fundRevenue p d ≤ 300000000000 := Nat.min_le_right _ _

/-! ## Art. 73 — legislative authorization on IEC -/

/-- Source: Lei 53-A/2006 [decreto] art. 73 n.º 1 a)-b) (vigor 1900-01-01). Rates the Government may set (cents per
1000 kg): NC 2701/2702/2704/2713 1100 00 up to 35 €, LPG fuel NC 2711 up to 9 €. -/
def rateWithinAuthorization (coalLike : Bool) (rate : Cents) : Bool :=
  decide (0 ≤ rate) && decide (rate ≤ if coalLike then 3500 else 900)

/-- Source: Lei 53-A/2006 [decreto] art. 73 n.º 1 c) (vigor 1900-01-01). Exemption scope: listed products (fuel oil
only with sulphur ≤ 1 %), consumed in PNALE installations or under an efficiency agreement. -/
def exemptionWithinAuthorization (listedProduct isFuelOil : Bool) (sulphur : Rate) (pnale agreement : Bool) : Bool :=
  listedProduct && (!isFuelOil || decide (sulphur ≤ 1000)) && (pnale || agreement)

/-! ## Art. 81 — IMV update -/

/-- Source: Lei 53-A/2006 [decreto] art. 81 (vigor 1900-01-01). IMV table values updated by 2,1 % (10⁻⁵ cent,
rounding left to the published tables). -/
def imvUpdated (value : Cents) : Int := scaled value 102100

/-! ## Art. 88 — EBF transitional regime -/

/-- Source: Lei 53-A/2006 [decreto] art. 88 a) (vigor 1900-01-01). Benefits of parts II and III kept if acquired by
2006-12-31. -/
def benefitKept (acquired : Date) : Bool := decide (acquired ≤ ⟨2006, 12, 31⟩)

/-- Source: Lei 53-A/2006 [decreto] art. 88 c) (vigor 1900-01-01). Deadline to notify the end of the art. 40 n.º 1 n)
exemption: 180 days after entry into force. -/
def notificationDeadline : Date := entryIntoForce.addDays 180

theorem notificationDeadline_eq : notificationDeadline = ⟨2007, 6, 30⟩ := by
  unfold notificationDeadline entryIntoForce; decide

/-- Source: Lei 53-A/2006 [decreto] art. 88 d) (vigor 1900-01-01). Art. 42 EBF exemption may be requested within 90
days of the notification, if requirements are met and not previously used for the same property. -/
def art42RequestTimely (notified request : Date) (requirements usedBefore : Bool) : Bool :=
  decide (notified ≤ request) && decide (request ≤ notified.addDays 90) && requirements && !usedBefore

/-- Source: Lei 53-A/2006 [decreto] art. 88 e) (vigor 1900-01-01). New art. 17 applies to periods starting after
entry into force. -/
def newArt17Applies (periodStart : Date) : Bool := decide (entryIntoForce < periodStart)

/-- Source: Lei 53-A/2006 [decreto] art. 88 h) (vigor 1900-01-01). Mecenato statute effects after 2007-01-01 only
for recognitions already made. -/
def mecenatoApplies (d : Date) (alreadyRecognized : Bool) : Bool :=
  decide (d < entryIntoForce) || alreadyRecognized

/-- Source: Lei 53-A/2006 [decreto] art. 88 i) (vigor 1900-01-01). Recapture added to the IRS collection: each annual
deduction (amount, year) uplifted by 10 % per year elapsed (10⁻⁵ cent). -/
def cooperativeRecapture (eventYear : Nat) : List (Cents × Nat) → Int
  | [] => 0
  | (a, y) :: rest => scaled a (100000 + 10000 * ((eventYear - y : Nat) : Int)) + cooperativeRecapture eventYear rest

theorem recapture_monotone (e : Nat) (l : List (Cents × Nat)) (h : ∀ p ∈ l, 0 ≤ p.1) :
    cooperativeRecapture e l ≤ cooperativeRecapture (e + 1) l := by
  induction l with
  | nil => simp [cooperativeRecapture]
  | cons p rest ih =>
    obtain ⟨a, y⟩ := p
    have ha : 0 ≤ a := h (a, y) (by simp)
    have ih' := ih (fun q hq => h q (by simp [hq]))
    simp only [cooperativeRecapture, scaled]
    have hk : ((e - y : Nat) : Int) ≤ ((e + 1 - y : Nat) : Int) := by omega
    have : a * (100000 + 10000 * ((e - y : Nat) : Int)) ≤ a * (100000 + 10000 * ((e + 1 - y : Nat) : Int)) :=
      Int.mul_le_mul_of_nonneg_left (by omega) ha
    exact Int.add_le_add this ih'

/-! ## Art. 91 — LGT art. 49 n.º 2 repeal -/

/-- Source: Lei 53-A/2006 [decreto] art. 91 (vigor 1900-01-01). The repeal applies to running, interrupted
prescription periods unless the process had already stopped for more than one year (at entry into force) for a
fact not imputable to the taxpayer. -/
def lgtRepealApplies (running interrupted : Bool) (stoppedSince : Option Date) (nonImputable : Bool) : Bool :=
  running && interrupted &&
  match stoppedSince with
  | none => true
  | some d => !(nonImputable && decide ((⟨d.y + 1, d.m, d.d⟩ : Date) < entryIntoForce))

end Law.Acts.Lei_53_A_2006.P013
