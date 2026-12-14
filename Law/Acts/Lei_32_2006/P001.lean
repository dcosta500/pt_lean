import Law.Common

/-!
# Lei 32/2006 (procriação medicamente assistida, PMA), batch 001

## Articles formalized
* art. 6 (who may use PMA: couples/women, age 18, no court bar).
* art. 15 (confidentiality; what a person born of gamete or embryo donation may obtain, by age; birth record).
* art. 16-A (cryopreservation of sperm, oocytes, testicular and ovarian tissue: 5-year term, 5-year renewals,
  destruction/donation, consent, elimination).
* art. 22 (post mortem insemination / embryo transfer: consent, reflection period, 3-year window, attempts, single
  pregnancy, destruction of semen collected without consent).
* art. 23 (filiation, estate in repose for 3 years, duty to indemnify).
* art. 25 (fate of embryos: 3-year term, one extension, donation, elimination).
* art. 34, 35, 36, 37, 38, 39, 40, 42, 42-A, 43 (crime frames) and art. 44 (coimas).

## Modelling choices and readings
* Time is counted in whole years (cryopreservation) or whole months (post mortem), supplied by the caller.
  "Prazo de três anos contados da morte" is read as ending 36 months after the death, the 36th month included.
* Penalties: a `Frame` has an optional prison frame (months; `minMonths = none` when the statute says only "até")
  and an optional maximum of days of multa. A sentence is ONE of prison or multa ("pena de prisão ... ou multa").
  The statute fixes no minimum for "até" frames; we do not invent one (the Código Penal's general minimum is not
  in this act). Art. 42-A says "multa de 240 dias" without "até"; it is read as a maximum, as in arts. 37, 43.
  Art. 39 n.º 7 makes the attempt punishable; this act states no reduction, so the same frame is returned.
* Art. 6: "casados ou casadas ou que vivam em condições análogas" is the Bool `unionOrMarriage` of a couple. The
  age/accompaniment condition of n.º 2 is applied to every member of a couple ("em benefício de quem").
* Art. 16-A: the term of n.º 1 and the n.º 2 renewals are `5 + 5 k` years (k renewals, "sucessivamente renovável").
  A renewal needs request + justified situation + the director assuming responsibility (all three, Bool inputs;
  "situações devidamente justificadas" is judgment). Art. 16-A n.º 3 "decorrido o prazo de cinco anos ...
  sem prejuízo do alargamento" is read as: the term that currently applies (5 + 5 k) must have elapsed.
  Art. 16-A n.º 6 "logo que decorrido qualquer um dos prazos indicados no n.º 1 ou no n.º 2" has a literal reading
  (any of the terms, so already after the first 5 years even when renewed) and a reading consistent with n.º 2
  (the current term). Both are defined (`mayEliminateNoDonationLiteral`, `mayEliminateNoDonation`) and compared.
  The same two readings exist for art. 25 n.º 7.
* Art. 22 n.º 1 "prazo considerado ajustado" is a parameter `reflectionMonths`, subject to n.º 4 (at least 6 months
  unless attested clinical reasons). Art. 22 n.º 5 maximum attempts "idêntico ao dos centros públicos" is a parameter.
  Art. 22 n.º 6 is read as: no further procedure once a pregnancy has produced a complete live birth.
* Art. 23: n.º 3 appears in the DB only as "(Anterior n.º 2.)" without text, and n.º 4 and n.º 2 refer to it.
  Its content is a data gap; it enters as the input `art23n3Exception` (never decided here).
* Art. 25 n.º 2 allows "um novo período de três anos" (one extension, unlike art. 16-A); so `extended : Bool`.
  "Consentimento dos beneficiários originários ou do que seja sobrevivo" is `consentOfOriginalOrSurvivor`.
* Art. 44: the minimum of 10 000 € is applied to both natural and legal persons; negligence halves only the maxima.

## Findings
None. Overlaps between crimes (arts. 34, 35) and coimas (art. 44 n.º 1 b), c)) exist for the same conduct
(`overlap_art34_art44b`, `overlap_art35_art44c`); this act does not rank them and the general regime for concurrence
is not in the DB text, so it is not reported as a defect.

## Left out
Art. 15 n.º 1 (duty of secrecy, no decidable condition beyond Art. 43), art. 16-A n.º 2's discretion, art. 22 n.º 7
(psychological support, only a Bool), art. 23 n.º 4 (depends on the missing n.º 3), art. 31 and art. 48 (triaged).
-/

namespace Law.Acts.Lei_32_2006.P001

open Law

/-! ## Art. 6: beneficiaries -/

inductive Sex | female | male
  deriving DecidableEq, Repr

structure Person where
  sex : Sex
  age : Nat
  /-- a "sentença de acompanhamento" forbids the use of PMA techniques -/
  accompanimentBar : Bool
  deriving DecidableEq, Repr

inductive Applicants
  | single (p : Person)
  | couple (p q : Person) (unionOrMarriage : Bool)
  deriving DecidableEq, Repr

def Applicants.persons : Applicants → List Person
  | .single p => [p]
  | .couple p q _ => [p, q]

/-- Source: Lei 32/2006 [corpo] art. 6 n.º 1 (vigor 2019-02-10). Different-sex couples or couples of women, married
or in analogous conditions, or any woman regardless of civil status. -/
def art6n1Admitted : Applicants → Bool
  | .single p => p.sex == .female
  | .couple p q u => u && (p.sex != q.sex || (p.sex == .female && q.sex == .female))

/-- Source: Lei 32/2006 [corpo] art. 6 n.º 2 (vigor 2019-02-10). Every beneficiary is at least 18 and no
sentença de acompanhamento forbids the techniques. -/
def art6n2Ok (a : Applicants) : Bool :=
  a.persons.all fun p => decide (18 ≤ p.age) && !p.accompanimentBar

/-- Source: Lei 32/2006 [corpo] art. 6 (vigor 2019-02-10). PMA is open to the applicants iff n.º 1 and n.º 2 hold. -/
def art6Eligible (a : Applicants) : Bool := art6n1Admitted a && art6n2Ok a

theorem male_couple_never_eligible (p q : Person) (u : Bool) (hp : p.sex = .male) (hq : q.sex = .male) :
    art6Eligible (.couple p q u) = false := by
  simp [art6Eligible, art6n1Admitted, hp, hq]

theorem single_man_never_eligible (p : Person) (h : p.sex = .male) :
    art6Eligible (.single p) = false := by
  simp [art6Eligible, art6n1Admitted, h]

theorem couple_needs_union (p q : Person) : art6Eligible (.couple p q false) = false := by
  simp [art6Eligible, art6n1Admitted]

theorem minor_never_eligible (a : Applicants) (p : Person) (hp : p ∈ a.persons) (h : p.age < 18) :
    art6Eligible a = false := by
  have : art6n2Ok a = false := by
    unfold art6n2Ok
    rw [Bool.eq_false_iff]
    intro hall
    have := List.all_eq_true.mp hall p hp
    simp at this
    omega
  simp [art6Eligible, this]

/-! ## Art. 15: confidentiality -/

/-- What a person asks about the donor. Art. 15 n.º 4: "identificação civil" is the donor's full name. -/
inductive DonorField
  | fullName
  | otherIdentityData
  deriving DecidableEq, Repr

/-- Source: Lei 32/2006 [corpo] art. 15 n.º 2 (vigor 1900-01-01). A person born of donation may obtain genetic
information about themself at any age from the health services. -/
def mayObtainGeneticInfo (bornOfDonation : Bool) : Bool := bornOfDonation

/-- Source: Lei 32/2006 [corpo] art. 15 n.º 2, 4 and 5 (vigor 1900-01-01). Donor identity: the full name from the CNPMA
if born of donation and aged at least 18 (n.º 2, 4); any identity information by court sentence for weighty reasons
(n.º 5). -/
def mayObtainDonorField (bornOfDonation : Bool) (age : Nat) (courtSentence : Bool) : DonorField → Bool
  | .fullName => (bornOfDonation && decide (18 ≤ age)) || courtSentence
  | .otherIdentityData => courtSentence

/-- Source: Lei 32/2006 [corpo] art. 15 n.º 3 (vigor 1900-01-01). From age 16 a person born of donation may learn
whether a legal impediment to a planned marriage exists. -/
def mayObtainMarriageImpediment (bornOfDonation : Bool) (age : Nat) : Bool :=
  bornOfDonation && decide (16 ≤ age)

/-- Source: Lei 32/2006 [corpo] art. 15 n.º 6 (vigor 1900-01-01). The birth record may never state PMA origin,
surrogacy included. -/
def birthRecordMayStatePMA (_surrogacy : Bool) : Bool := false

/-- A 16 or 17 year old may learn of a marriage impediment but not the donor's name (without a court sentence). -/
theorem age16_17_impediment_but_no_name (age : Nat) (h1 : 16 ≤ age) (h2 : age < 18) :
    mayObtainMarriageImpediment true age = true ∧ mayObtainDonorField true age false .fullName = false := by
  have : ¬ (18 ≤ age) := by omega
  simp [mayObtainMarriageImpediment, mayObtainDonorField, h1, this]

theorem donor_name_monotone_in_age (a b : Nat) (h : a ≤ b) (s : Bool) :
    mayObtainDonorField true a s .fullName = true → mayObtainDonorField true b s .fullName = true := by
  simp only [mayObtainDonorField]
  intro h'
  simp only [Bool.true_and, Bool.or_eq_true, decide_eq_true_eq] at h' ⊢
  rcases h' with h' | h'
  · exact Or.inl (by omega)
  · exact Or.inr h'

/-! ## Art. 16-A: cryopreservation of gametes and gonadal tissue -/

/-- Source: Lei 32/2006 [corpo] art. 16-A n.º 1 and 2 (vigor 1900-01-01). Maximum cryopreservation term in years
after `renewals` successive renewals of five years. -/
def tissueTermYears (renewals : Nat) : Nat := 5 + 5 * renewals

/-- Source: Lei 32/2006 [corpo] art. 16-A n.º 2 (vigor 1900-01-01). A renewal needs the beneficiaries' request, a
duly justified situation and the director assuming responsibility. -/
def tissueRenewalGranted (requested justified directorAssumes : Bool) : Bool :=
  requested && justified && directorAssumes

/-- Source: Lei 32/2006 [corpo] art. 16-A n.º 4 (vigor 1900-01-01). Donation to research needs free, informed,
express written consent of the original beneficiaries, on the CNPMA model, before the responsible physician. -/
def tissueResearchConsentValid (free informed express writtenOnCNPMAModel originalBeneficiaries beforePhysician : Bool) :
    Bool :=
  free && informed && express && writtenOnCNPMAModel && originalBeneficiaries && beforePhysician

/-- Source: Lei 32/2006 [corpo] art. 16-A n.º 3 (vigor 1900-01-01). After the applicable term has elapsed and no other
destination was given, the material may be destroyed or donated to research (the latter also needs n.º 4 consent). -/
def tissueMayBeDestroyedOrDonated (yearsStored renewals : Nat) (otherDestinationGiven : Bool) : Bool :=
  decide (tissueTermYears renewals ≤ yearsStored) && !otherDestinationGiven

/-- Source: Lei 32/2006 [corpo] art. 16-A n.º 5 (vigor 1900-01-01). Donation consented but not used in a research
project within 10 years of cryopreservation: may be thawed and eliminated by decision of the director. -/
def mayEliminateAfterConsentedDonation (yearsStored : Nat) (usedInResearch : Bool) : Bool :=
  decide (10 ≤ yearsStored) && !usedInResearch

/-- Source: Lei 32/2006 [corpo] art. 16-A n.º 6 (vigor 1900-01-01). Donation not consented: elimination possible once
the term that applies has elapsed (reading: the current term, `5 + 5 k`). -/
def mayEliminateNoDonation (yearsStored renewals : Nat) : Bool :=
  decide (tissueTermYears renewals ≤ yearsStored)

/-- Source: Lei 32/2006 [corpo] art. 16-A n.º 6 (vigor 1900-01-01). Literal reading: "qualquer um dos prazos
indicados no n.º 1 ou no n.º 2": the 5-year term of n.º 1 alone suffices even if renewed. -/
def mayEliminateNoDonationLiteral (yearsStored _renewals : Nat) : Bool :=
  decide (5 ≤ yearsStored)

/-- The two readings of n.º 6 differ exactly when a renewal was granted and the stored time is in `[5, 5+5k)`. -/
theorem art16A_readings_differ (y k : Nat) :
    mayEliminateNoDonationLiteral y k ≠ mayEliminateNoDonation y k ↔ 1 ≤ k ∧ 5 ≤ y ∧ y < tissueTermYears k := by
  simp only [mayEliminateNoDonationLiteral, mayEliminateNoDonation, tissueTermYears]
  constructor
  · intro h
    by_cases h5 : 5 ≤ y <;> by_cases hk : 5 + 5 * k ≤ y <;> simp [h5, hk] at h <;> omega
  · rintro ⟨hk, h5, hy⟩
    have : ¬ (5 + 5 * k ≤ y) := by omega
    simp [h5, this]

/-- Without renewals the two readings coincide. -/
theorem art16A_readings_agree_without_renewal (y : Nat) :
    mayEliminateNoDonationLiteral y 0 = mayEliminateNoDonation y 0 := by
  simp [mayEliminateNoDonationLiteral, mayEliminateNoDonation, tissueTermYears]

/-- A consented donation keeps the material between 5 and 10 years: in that range it may not be eliminated under
n.º 5 although the n.º 1 term has elapsed (destruction under n.º 3 needs that no other destination was given). -/
theorem consented_donation_blocks_elimination_before_10 (y : Nat) (h : y < 10) :
    mayEliminateAfterConsentedDonation y false = false := by
  simp [mayEliminateAfterConsentedDonation]
  omega

/-! ## Art. 22: post mortem insemination and embryo transfer -/

structure PostMortemCase where
  /-- project parental clearly established and consented by the deceased -/
  consentedProject : Bool
  /-- the reflection period considered adequate (art. 22 n.º 1), in months after the death -/
  reflectionMonths : Nat
  /-- clinical reasons attested by the physician (art. 22 n.º 4) -/
  clinicalReasonsAttested : Bool
  /-- months elapsed from the death to the start of the procedures -/
  monthsAtStart : Nat
  /-- attempts including the one now requested -/
  attempts : Nat
  /-- maximum attempts fixed for public centres (outside the text) -/
  publicMaxAttempts : Nat
  /-- pregnancies from these procedures that already ended in a complete live birth -/
  liveBirthsAlready : Nat
  deriving Repr

/-- Source: Lei 32/2006 [corpo] art. 22 n.º 4 (vigor 2021-11-13). The reflection period may not be under six months
unless weighty clinical reasons are attested by the physician. -/
def reflectionPeriodValid (months : Nat) (clinicalReasonsAttested : Bool) : Bool :=
  decide (6 ≤ months) || clinicalReasonsAttested

/-- Source: Lei 32/2006 [corpo] art. 22 n.º 5 (vigor 2021-11-13). Procedures must begin within three years of the
death (36 months, included). -/
def startsWithinThreeYears (monthsAtStart : Nat) : Bool := decide (monthsAtStart ≤ 36)

/-- Source: Lei 32/2006 [corpo] art. 22 n.º 6 (vigor 2021-11-13). Only for a single pregnancy ending in a complete
live birth: no procedure once such a birth has occurred. -/
def singlePregnancyRespected (liveBirthsAlready : Nat) : Bool := decide (liveBirthsAlready = 0)

/-- Source: Lei 32/2006 [corpo] art. 22 n.º 1, 4, 5 and 6 (vigor 2021-11-13). Lawfulness of a post mortem embryo
transfer or insemination: consented project, valid reflection period elapsed, start within 3 years, attempts not
above the public-centre maximum, no live birth yet. -/
def postMortemLawful (c : PostMortemCase) : Bool :=
  c.consentedProject
  && reflectionPeriodValid c.reflectionMonths c.clinicalReasonsAttested
  && decide (c.reflectionMonths ≤ c.monthsAtStart)
  && startsWithinThreeYears c.monthsAtStart
  && decide (c.attempts ≤ c.publicMaxAttempts)
  && singlePregnancyRespected c.liveBirthsAlready

/-- Source: Lei 32/2006 [corpo] art. 22 n.º 2 (vigor 2021-11-13). Semen collected for fear of future sterility: n.º 1
applies if the man died during the conservation period (the same conditions then apply). -/
def semenCollectedForSterilityCovered (diedDuringConservation : Bool) : Bool := diedDuringConservation

/-- Source: Lei 32/2006 [corpo] art. 22 n.º 3 (vigor 2021-11-13). Semen collected for fear of sterility without consent
to post mortem insemination is destroyed if the person dies during the conservation period. -/
def semenMustBeDestroyed (consentToPostMortem diedDuringConservation : Bool) : Bool :=
  !consentToPostMortem && diedDuringConservation

/-- Source: Lei 32/2006 [corpo] art. 22 n.º 7 (vigor 2021-11-13). Psychological support is assured to whoever requests
it, before, during and after the procedure. -/
def psychologicalSupportOwed (requested : Bool) : Bool := requested

/-- Without clinical reasons, a lawful start lies in the window `[max 6 reflection, 36]` months. -/
theorem lawful_start_window (c : PostMortemCase) (h : postMortemLawful c = true) (hc : c.clinicalReasonsAttested = false) :
    6 ≤ c.monthsAtStart ∧ c.monthsAtStart ≤ 36 := by
  simp [postMortemLawful, reflectionPeriodValid, startsWithinThreeYears, hc] at h
  omega

/-- If the reflection period chosen exceeds 36 months, no procedure is ever lawful: the "prazo ajustado" (n.º 1) and
the 3-year limit (n.º 5) can empty each other. -/
theorem reflection_over_three_years_blocks (c : PostMortemCase) (h : 36 < c.reflectionMonths) :
    postMortemLawful c = false := by
  simp only [postMortemLawful, startsWithinThreeYears, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  omega

/-- Clinical reasons lift the 6-month floor: with attestation, a start in month 0 is lawful (all else in order). -/
theorem clinical_reasons_allow_immediate :
    postMortemLawful ⟨true, 0, true, 0, 1, 3, 0⟩ = true := by decide

/-- Without them the same case is unlawful. -/
theorem no_clinical_reasons_no_immediate :
    postMortemLawful ⟨true, 0, false, 0, 1, 3, 0⟩ = false := by decide

/-! ## Art. 23: filiation, estate, indemnity -/

/-- Source: Lei 32/2006 [corpo] art. 23 n.º 1 and 2 (vigor 2021-11-13). The child born of a post mortem insemination
is the deceased's child, also when the insemination breached the preceding articles (n.º 2), without prejudice to
n.º 3 (text absent from the DB: input `art23n3Exception`) and n.º 7. -/
def childOfDeceased (pregnancyFromInsemination lawful art23n3Exception : Bool) : Bool :=
  pregnancyFromInsemination && (lawful || !art23n3Exception)

/-- Source: Lei 32/2006 [corpo] art. 23 n.º 5 and 6 (vigor 2021-11-13). With consent to post mortem insemination, the
estate stays in repose for three years after the death (36 months), extended until the complete live birth if the
procedures of art. 22 n.º 5 are pending; during it, it is put under administration. -/
def estateInRepose (consent : Bool) (monthsSinceDeath : Nat) (procedurePending birthOccurred : Bool) : Bool :=
  consent && (decide (monthsSinceDeath ≤ 36) || (procedurePending && !birthOccurred))

/-- Source: Lei 32/2006 [corpo] art. 23 n.º 7 (vigor 2021-11-13). Post mortem procedures without the donor's consent that
harm third parties' patrimonial interests oblige their authors to indemnify (criminal liability is separate). -/
def mustIndemnify (withoutDonorConsent harmsThirdPartyPatrimony : Bool) : Bool :=
  withoutDonorConsent && harmsThirdPartyPatrimony

/-- A lawful post mortem start by a consenting deceased always falls while the estate is in repose. -/
theorem lawful_start_estate_in_repose (c : PostMortemCase) (h : postMortemLawful c = true) :
    estateInRepose true c.monthsAtStart false false = true := by
  simp [postMortemLawful, startsWithinThreeYears] at h
  simp [estateInRepose]
  omega

/-! ## Art. 25: fate of embryos -/

/-- Source: Lei 32/2006 [corpo] art. 25 n.º 1 and 2 (vigor 2016-08-01). Embryo cryopreservation term: 3 years, plus
one new period of 3 years if the director assumes responsibility at the request of the beneficiaries. -/
def embryoTermYears (extended : Bool) : Nat := if extended then 6 else 3

/-- Source: Lei 32/2006 [corpo] art. 25 n.º 5 (vigor 2016-08-01). Embryos without minimal morphological viability
conditions are not subject to the n.º 1 duty to cryopreserve/use. -/
def embryoSubjectToCryopreservation (minimalViability : Bool) : Bool := minimalViability

/-- Source: Lei 32/2006 [corpo] art. 25 n.º 3 and 4 (vigor 2016-08-01). After the term, an embryo may be donated to
other beneficiaries with a medical indication of infertility (facts recorded) or donated to research under art. 9,
only with the consent of the original beneficiaries or the survivor. -/
def embryoMayBeDonated (yearsStored : Nat) (extended consentOfOriginalOrSurvivor : Bool) : Bool :=
  decide (embryoTermYears extended ≤ yearsStored) && consentOfOriginalOrSurvivor

/-- Source: Lei 32/2006 [corpo] art. 25 n.º 6 (vigor 2016-08-01). Donation consented but the embryos not used by other
beneficiaries or in an approved project within six years of cryopreservation: may be thawed and eliminated. -/
def embryoMayEliminateAfterDonation (yearsStored : Nat) (used : Bool) : Bool :=
  decide (6 ≤ yearsStored) && !used

/-- Source: Lei 32/2006 [corpo] art. 25 n.º 7 (vigor 2016-08-01). Donation not consented: once the term has elapsed
(reading: the current term), by the director's decision previously communicated to the CNPMA. -/
def embryoMayEliminateNoDonation (yearsStored : Nat) (extended communicatedToCNPMA : Bool) : Bool :=
  decide (embryoTermYears extended ≤ yearsStored) && communicatedToCNPMA

/-- Source: Lei 32/2006 [corpo] art. 25 n.º 7 (vigor 2016-08-01). Literal reading: "qualquer um dos prazos" of n.º 1 or
n.º 2: the 3-year term alone suffices even after an extension. -/
def embryoMayEliminateNoDonationLiteral (yearsStored : Nat) (communicatedToCNPMA : Bool) : Bool :=
  decide (3 ≤ yearsStored) && communicatedToCNPMA

theorem art25_readings_differ (y : Nat) :
    embryoMayEliminateNoDonationLiteral y true ≠ embryoMayEliminateNoDonation y true true ↔ 3 ≤ y ∧ y < 6 := by
  simp only [embryoMayEliminateNoDonationLiteral, embryoMayEliminateNoDonation, embryoTermYears]
  constructor
  · intro h
    by_cases h3 : 3 ≤ y <;> by_cases h6 : 6 ≤ y <;> simp [h3, h6] at h <;> omega
  · rintro ⟨h3, h6⟩
    have : ¬ (6 ≤ y) := by omega
    simp [h3, this]

/-- With donation consented and an extension granted, the embryo may be donated and eliminated exactly from the same
instant (six years). Without extension, between 3 and 6 years it may be donated but not eliminated. -/
theorem embryo_donation_then_elimination_gap (y : Nat) (h3 : 3 ≤ y) (h6 : y < 6) :
    embryoMayBeDonated y false true = true ∧ embryoMayEliminateAfterDonation y false = false := by
  simp [embryoMayBeDonated, embryoTermYears, embryoMayEliminateAfterDonation]
  omega

/-- Embryo extension is a single period (6 years at most), tissue renewals are unbounded: at 11 years the tissue term
can still run, the embryo's cannot. -/
theorem embryo_term_bounded_tissue_not : (∀ e, embryoTermYears e ≤ 6) ∧ (∀ n, n < tissueTermYears n) := by
  refine ⟨fun e => by cases e <;> simp [embryoTermYears], fun n => by simp [tissueTermYears]; omega⟩

/-! ## Penal frames (arts. 34 to 43) -/

structure PrisonFrame where
  /-- `none` when the statute states only a maximum ("até") -/
  minMonths : Option Nat
  maxMonths : Nat
  deriving DecidableEq, Repr

structure Frame where
  prison : Option PrisonFrame
  /-- maximum days of multa; `none` when multa is not provided -/
  multaMaxDays : Option Nat
  deriving DecidableEq, Repr

inductive Sentence
  | prison (months : Nat)
  | multa (days : Nat)

def Frame.admits (f : Frame) : Sentence → Bool
  | .prison m =>
    match f.prison with
    | none => false
    | some p => (match p.minMonths with | none => true | some lo => decide (lo ≤ m)) && decide (m ≤ p.maxMonths)
  | .multa d =>
    match f.multaMaxDays with
    | none => false
    | some mx => decide (d ≤ mx)

/-- Frame with prison only, from `lo` to `hi` months. -/
def prisonBetween (lo hi : Nat) : Frame := ⟨some ⟨some lo, hi⟩, none⟩
/-- Frame with prison up to `hi` months only. -/
def prisonUpTo (hi : Nat) : Frame := ⟨some ⟨none, hi⟩, none⟩
/-- Frame with prison up to `hi` months or multa up to `d` days. -/
def prisonUpToOrMulta (hi d : Nat) : Frame := ⟨some ⟨none, hi⟩, some d⟩
/-- Frame with multa only, up to `d` days. -/
def multaUpTo (d : Nat) : Frame := ⟨none, some d⟩

/-- Source: Lei 32/2006 [corpo] art. 34 (vigor 2016-09-01). Applying PMA (surrogacy included) outside authorized
centres: prison up to 3 years. -/
def art34Frame (outsideAuthorizedCentre : Bool) : Option Frame :=
  if outsideAuthorizedCentre then some (prisonUpTo 36) else none

/-- Source: Lei 32/2006 [corpo] art. 35 (vigor 1900-01-01). Applying PMA in breach of art. 6 n.º 2 (age, court bar):
prison 2 to 8 years. -/
def art35Frame (breachesArt6n2 : Bool) : Option Frame :=
  if breachesArt6n2 then some (prisonBetween 24 96) else none

/-- Source: Lei 32/2006 [corpo] art. 36 n.º 1 and 2 (vigor 1900-01-01). Transferring to the uterus an embryo obtained
by nuclear transfer (unless necessary for applying PMA) or by embryo splitting: prison 1 to 5 years. -/
def art36Frame (nuclearTransferEmbryo necessaryForPMA splitEmbryo : Bool) : Option Frame :=
  if (nuclearTransferEmbryo && !necessaryForPMA) || splitEmbryo then some (prisonBetween 12 60) else none

/-- Source: Lei 32/2006 [corpo] art. 37 (vigor 1900-01-01). Using PMA to improve non-medical traits (e.g. sex) outside
the permitted cases: prison up to 2 years or multa up to 240 days. -/
def art37Frame (nonMedicalSelection permittedByLaw : Bool) : Option Frame :=
  if nonMedicalSelection && !permittedByLaw then some (prisonUpToOrMulta 24 240) else none

/-- Source: Lei 32/2006 [corpo] art. 38 (vigor 1900-01-01). Creating chimeras or hybrids for PMA: prison 1 to 5 years. -/
def art38Frame (createsChimeraOrHybrid : Bool) : Option Frame :=
  if createsChimeraOrHybrid then some (prisonBetween 12 60) else none

structure Art39Facts where
  asBeneficiary : Bool
  asGestante : Bool
  promoted : Bool
  profited : Bool
  onerous : Bool
  /-- within the cases of art. 8 n.os 2, 4, 5, 7 and 8 -/
  withinArt8Cases : Bool
  deriving Repr

/-- Source: Lei 32/2006 [corpo] art. 39 n.º 1 to 6 (vigor 2022-01-01). Frames applicable to the facts: beneficiary
onerous (prison ≤ 2 y or multa ≤ 240 d); gestante onerous (multa ≤ 240 d); beneficiary gratuitous outside art. 8
(prison ≤ 1 y or multa ≤ 120 d); gestante gratuitous outside art. 8 (multa ≤ 120 d); promoting outside art. 8
(prison ≤ 2 y); economic benefit in any circumstance (prison ≤ 5 y). Art. 39 n.º 7: the attempt is punishable
(same frames; this act states no reduction). -/
def art39Frames (f : Art39Facts) : List Frame :=
  (if f.asBeneficiary && f.onerous then [prisonUpToOrMulta 24 240] else [])
  ++ (if f.asGestante && f.onerous then [multaUpTo 240] else [])
  ++ (if f.asBeneficiary && !f.onerous && !f.withinArt8Cases then [prisonUpToOrMulta 12 120] else [])
  ++ (if f.asGestante && !f.onerous && !f.withinArt8Cases then [multaUpTo 120] else [])
  ++ (if f.promoted && !f.withinArt8Cases then [prisonUpTo 24] else [])
  ++ (if f.profited then [prisonUpTo 60] else [])

/-- The gestante alone is never exposed to prison. -/
theorem gestante_alone_no_prison (onerous within : Bool) :
    ∀ fr ∈ art39Frames ⟨false, true, false, false, onerous, within⟩, fr.prison = none := by
  intro fr h
  cases onerous <;> cases within <;> simp [art39Frames, multaUpTo] at h <;> simp [h]

/-- Onerous surrogacy is punished whether or not the case is within art. 8: `withinArt8Cases` is irrelevant. -/
theorem onerous_beneficiary_ignores_art8 (w1 w2 : Bool) :
    art39Frames ⟨true, false, false, false, true, w1⟩ = art39Frames ⟨true, false, false, false, true, w2⟩ := by
  simp [art39Frames]

/-- Source: Lei 32/2006 [corpo] art. 40 n.º 1 and 2 (vigor 1900-01-01). Using embryos in research outside the permitted
cases, or transferring to the uterus an embryo so used: prison 1 to 5 years. -/
def art40Frame (usedInResearchOutsideLaw transferredEmbryoSoUsed : Bool) : Option Frame :=
  if usedInResearchOutsideLaw || transferredEmbryoSoUsed then some (prisonBetween 12 60) else none

/-- Source: Lei 32/2006 [corpo] art. 42 (vigor 1900-01-01). Collecting genetic material without consent and using it
in PMA: prison 1 to 8 years. -/
def art42Frame (collectedWithoutConsent usedInPMA : Bool) : Option Frame :=
  if collectedWithoutConsent && usedInPMA then some (prisonBetween 12 96) else none

/-- Source: Lei 32/2006 [corpo] art. 42-A (vigor 2021-11-13). Taking part, with intent to gain or to harm, in post
mortem insemination or embryo transfer without due consent: prison up to 2 years or multa (read: up to 240 days). -/
def art42AFrame (intentGainOrHarm participates withoutDueConsent : Bool) : Option Frame :=
  if intentGainOrHarm && participates && withoutDueConsent then some (prisonUpToOrMulta 24 240) else none

/-- Source: Lei 32/2006 [corpo] art. 43 (vigor 1900-01-01). Breach of art. 15 (secrecy/confidentiality): prison up to
1 year or multa up to 240 days. -/
def art43Frame (breachesArt15 : Bool) : Option Frame :=
  if breachesArt15 then some (prisonUpToOrMulta 12 240) else none

/-- The prison frames of art. 34 (up to 36 months) and art. 35 (24 to 96 months) overlap: 30 months fits both. -/
theorem art34_art35_prison_overlap :
    (art34Frame true).map (·.admits (.prison 30)) = some true ∧ (art35Frame true).map (·.admits (.prison 30)) = some true := by
  decide

/-! ## Art. 44: contra-ordenações -/

/-- Source: Lei 32/2006 [corpo] art. 44 n.º 1 and 2 (vigor 2016-09-01). Coima in cents: 10 000 € minimum; maximum
50 000 € for natural persons, 500 000 € for legal persons; negligence halves the maxima. -/
def coimaBounds (naturalPerson negligent : Bool) : Cents × Cents :=
  let mx : Cents := if naturalPerson then 5000000 else 50000000
  (1000000, if negligent then mx / 2 else mx)

/-- Source: Lei 32/2006 [corpo] art. 44 n.º 1 a) to d) (vigor 2016-09-01). The conduct is a contra-ordenação when
art. 4 conditions are missing (a), outside authorized centres (b), art. 6 requirements missing (c), or consent not in a
document meeting art. 14 (d). -/
def art44Applies (missingArt4 outsideCentres missingArt6 consentDocDefective : Bool) : Bool :=
  missingArt4 || outsideCentres || missingArt6 || consentDocDefective

theorem coima_bounds_not_inverted (n g : Bool) : (coimaBounds n g).1 ≤ (coimaBounds n g).2 := by
  cases n <;> cases g <;> simp [coimaBounds] <;> decide

theorem legal_person_max_tenfold (g : Bool) : (coimaBounds false g).2 = 10 * (coimaBounds true g).2 := by
  cases g <;> simp [coimaBounds]

/-- Same conduct (outside authorized centres) is both a crime (art. 34) and a contra-ordenação (art. 44 n.º 1 b)). -/
theorem overlap_art34_art44b :
    (art34Frame true).isSome = true ∧ art44Applies false true false false = true := by decide

/-- Breach of art. 6 n.º 2 is a crime (art. 35) and, as a breach of art. 6, a contra-ordenação (art. 44 n.º 1 c)). -/
theorem overlap_art35_art44c :
    (art35Frame true).isSome = true ∧ art44Applies false false true false = true := by decide

end Law.Acts.Lei_32_2006.P001
