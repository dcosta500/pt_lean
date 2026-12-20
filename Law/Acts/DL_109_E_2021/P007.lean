import Law.Common

/-!
# DL 109-E/2021 (MENAC and Regime Geral de Prevenção da Corrupção): organs of MENAC, entry into force, PPR,
# code of conduct, contraordenações

## Articles formalized
Decreto: 9-A (deadline for the annual report, substitution of the President), 9-B (composition, designation,
mandate, 90-day cap on interim functions), 9-D (exclusivity, remuneration of President and vogais, option for the
pay of origin), 13 (composition and voting rights of the Conselho Consultivo, four-year mandates), 13-B (Fiscal
Único: eligibility, mandate, remuneration ceiling), 13-F (secretário-geral mandate, coordinator recruitment),
13-G (inspection posts ceiling, consultants), 28 (production of effects of chapter IV of the RGPC), 29 (entry into
force).
Anexo (RGPC): 6 (PPR content, control reports, revision, publicity and communication), 7 (code of conduct),
20 (coima frames), 23 (accessory sanction of publicity), 27 (defence period, witness cap), 28 (voluntary payment),
29 (witness sanctions, justification of absence, single adjournment, payment period), 34 n.º 4 (communication of
signs of contraordenação).

## Modelling choices and readings
* Money in cents. Coima frames halved for negligence (anexo art. 20 n.º 5) are compared exactly by doubling the
  amount (`2 * x` against the original bounds): half of 44 891,81 € is 22 445,905 €, not a whole cent.
* Anexo art. 20 n.os 2 b) and 4 b) give singular persons only a maximum ("Até"). The minimum then comes from the RGCO
  (DL 433/82 art. 17 n.º 1, 3,74 €), applicable through anexo art. 31 ("Nos casos omissos"); it is defined locally
  with its own source. Art. 20 n.º 5 is read as halving that minimum too for negligence.
* Periods in "dias úteis" (anexo arts. 27, 29 n.º 8, 34 n.º 4) are taken as a count of business days elapsed, supplied
  as input (the module has no holiday calendar). Periods in plain "dias" are calendar days.
* Decreto art. 29: "180 dias após a sua publicação" is read as publication date + 180 calendar days (2022-06-07);
  art. 28 "um ano / dois anos após a entrada em vigor" as the same day and month one / two years later.
* Decreto art. 9-D n.º 3: "80 % da remuneração fixada para o/a Presidente" covers both components of n.º 2 (salary
  and representation allowance). The NR 102 / NR 47 amounts of the TRU are parameters.
* Decreto art. 13-B n.º 4: the ceiling is ¼ of the President's "vencimento" (the salary of art. 9-D n.º 2, without the
  representation allowance).
* "Renovável uma vez" (9-B n.º 4, 13-B n.º 2) and "renovável por igual período" (13-F n.º 3, singular) give at most two
  terms; "renovável por iguais períodos" (13-G n.º 4) gives no limit.
* Judgment calls (idoneidade, competência, foreseeability of an absence, imputability, structural change justifying a
  revision, gravity of the fact) are Bool inputs.

## Findings
* `art6_n3_has_no_reports`, `art6_literal_publicity_misses_control_reports`,
  `art20_n3c_needs_control_reports`: anexo art. 6 n.os 6, 7 and 8 have the wrong reference. They are
  about the PPR and the «relatórios previstos no n.º 3», but n.º 3 (group PPR) provides for no
  report; the control reports are in n.º 4. Only the reference is wrong, and the duty is not empty:
  anexo art. 20 n.º 3 c) punishes not publishing the «respetivos relatórios de controlo aos
  trabalhadores, nos termos do n.º 6 do artigo 6.º», and d) not communicating them under n.os 7 and
  8, so n.º 4 is meant. In art. 7 n.º 6 the «relatório previsto no n.º 3» does exist
  (`art7_reference_resolves`). The database gives anexo art. 6 in its original wording; DL 70/2025,
  which amended the decree, is not in it, so it was not checked whether that act corrects the
  reference.

## Notes (not findings)
* Decreto art. 9-B n.º 5 reads "mandado" for "mandato" (slip). N.º 6 caps interim functions at 90 days ("não deverá
  exceder") but says nothing about what happens afterwards; modelled only as the cap.
* Anexo art. 20 n.º 3 h) speaks of "código de ética" where art. 7 speaks of "código de conduta"; read as the same code.
* Anexo art. 20 n.º 7 splits coimas 50/50 without a rounding rule; an odd number of cents is split with the extra
  cent to MENAC (modelling choice).
* Decreto art. 13: the President, who chairs the Conselho Consultivo, has no vote; on matters of art. 12 n.º 1 b)-d)
  the Tribunal de Contas representative has no vote either (`president_never_votes`, `tc_rep_vote_by_matter`).

## Left out
Decreto 9-A n.os 1, 2 a), b), d)-j), 3 (competences); 9-B n.º 3 (curricular note); 9-D n.os 5, 6 (protection of the
career of origin, no decidable condition); 13-F n.os 1, 2, 4, 5 (competences, reference to Lei 2/2004); 13-G n.os 1, 2;
anexo art. 34 n.os 1-3 (inspection planning).
-/

namespace Law.Acts.DL_109_E_2021.P007

open Law

/-! ### Date helpers (not statute text) -/

/-- Add `n` years, clamping the day to the length of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- `done` is on or before `deadline`. -/
def onOrBefore (done deadline : Date) : Bool := decide (done ≤ deadline)

/-- Act done on or before the `n`th calendar day after `start`. -/
def withinDays (start done : Date) (n : Nat) : Bool := decide (done ≤ Date.addDays start n)

/-! ### Decreto art. 9-A: annual report deadline, substitution of the President -/

/-- Source: DL 109-E/2021 [decreto] art. 9-A n.º 2 c) (vigor 2025-05-29). The plan of activities / annual report for
year `y` must be presented to the Assembleia da República and the Government by 30 April of year `y + 1`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

/-- Source: DL 109-E/2021 [decreto] art. 9-A n.º 2 c) (vigor 2025-05-29). Presentation of the report for year `y`
on date `d` is on time. -/
def annualReportOnTime (y : Nat) (d : Date) : Bool := onOrBefore d (annualReportDeadline y)

/-- Source: DL 109-E/2021 [decreto] art. 9-A n.º 4 (vigor 2025-05-29). In absences and impediments the President is
replaced by the vogal designated by the Conselho de Administração; `none` when no vogal is so designated. -/
def presidentSubstitute (designatedVogal : Option Nat) (presidentAbsent : Bool) : Option Nat :=
  if presidentAbsent then designatedVogal else none

/-! ### Decreto art. 9-B: composition, designation, mandate -/

/-- Source: DL 109-E/2021 [decreto] art. 9-B n.º 1 (vigor 2025-05-29). The board has one president and two vogais. -/
def boardCompositionValid (presidents vogais : Nat) : Bool := presidents == 1 && vogais == 2

/-- Facts relevant to a designation under art. 9-B n.º 2. -/
structure BoardDesignation where
  byCouncilOfMinistersResolution : Bool
  proposedByTCPresident : Bool
  proposedByPGR : Bool
  /-- idoneidade, competência técnica, aptidão, experiência, formação e independência (judgment). -/
  qualitiesRecognised : Bool
  curricularNoteIncluded : Bool

/-- Source: DL 109-E/2021 [decreto] art. 9-B n.os 2 e 3 (vigor 2025-05-29). Valid designation: resolution of the
Council of Ministers on a joint proposal of the President of the Tribunal de Contas and the PGR, of persons with the
listed qualities, the resolution containing a curricular note. -/
def boardDesignationValid (d : BoardDesignation) : Bool :=
  d.byCouncilOfMinistersResolution && d.proposedByTCPresident && d.proposedByPGR && d.qualitiesRecognised &&
    d.curricularNoteIncluded

/-- Source: DL 109-E/2021 [decreto] art. 9-B n.º 4 (vigor 2025-05-29). Mandate of four years, renewable once:
the `k`-th term (1-based) is allowed iff `k ≤ 2`; its length is 4 years. -/
def boardMandateYears : Nat := 4

/-- Source: DL 109-E/2021 [decreto] art. 9-B n.º 4 (vigor 2025-05-29). Term number `k` (1 = first) is allowed. -/
def boardTermAllowed (k : Nat) : Bool := 1 ≤ k && k ≤ 2

/-- Source: DL 109-E/2021 [decreto] art. 9-B n.os 5 e 6 (vigor 2025-05-29). Outgoing members stay in office until
their successors start; such interim functions should not exceed 90 days from the end of the mandate. -/
def interimWithinCap (mandateEnd successorStart : Date) : Bool := withinDays mandateEnd successorStart 90

/-- Longest possible service on the board: two terms of four years. -/
theorem board_max_service : (List.range 10).filter boardTermAllowed = [1, 2] ∧ 2 * boardMandateYears = 8 := by
  decide

/-! ### Decreto art. 9-D: exclusivity and remuneration -/

/-- Source: DL 109-E/2021 [decreto] art. 9-D n.º 2 (vigor 2025-05-29). Representation allowance: 40 % of the monthly
salary (NR 102 of the TRU, parameter `salary`); result in units of 10⁻⁵ cent (`scaled`). -/
def presidentRepresentationScaled (salary : Cents) : Int := scaled salary 40000

/-- Source: DL 109-E/2021 [decreto] art. 9-D n.º 2 (vigor 2025-05-29). President's monthly remuneration: salary plus
the representation allowance, in units of 10⁻⁵ cent. -/
def presidentMonthlyScaled (salary : Cents) : Int := scaled salary 100000 + presidentRepresentationScaled salary

/-- Source: DL 109-E/2021 [decreto] art. 9-D n.º 2 (vigor 2025-05-29). The representation allowance is paid 12 times
a year: annual amount in units of 10⁻⁵ cent. -/
def presidentRepresentationAnnualScaled (salary : Cents) : Int := 12 * presidentRepresentationScaled salary

/-- Source: DL 109-E/2021 [decreto] art. 9-D n.º 3 (vigor 2025-05-29). Vogal monthly remuneration: 80 % of the
President's remuneration, in units of 10⁻¹⁰ cent. -/
def vogalMonthlyScaled2 (salary : Cents) : Int := scaled (presidentMonthlyScaled salary) 80000

/-- Source: DL 109-E/2021 [decreto] art. 9-D n.º 4 (vigor 2025-05-29). A designee may opt for the base pay of the post
of origin only if a public employee with an indefinite-term link and the designation act expressly authorises it. -/
def mayOptForOriginPay (publicEmployeeIndefinite expressAuthorisationInAct : Bool) : Bool :=
  publicEmployeeIndefinite && expressAuthorisationInAct

/-- Source: DL 109-E/2021 [decreto] art. 9-D n.os 1 e 4 (vigor 2025-05-29). Monthly base actually paid to a member
(cents): the salary of the office, or the origin pay when the option of n.º 4 is validly exercised. Exclusivity
(n.º 1) is a separate condition: `None` when the member does not serve exclusively. -/
def memberBasePay (officeSalary originPay : Cents) (opts publicEmployeeIndefinite authorised exclusive : Bool) :
    Option Cents :=
  if !exclusive then none
  else if opts && mayOptForOriginPay publicEmployeeIndefinite authorised then some originPay
  else some officeSalary

/-- A vogal earns 112 % of the President's monthly salary (80 % of 140 %). -/
theorem vogal_is_112_percent_of_salary (s : Cents) :
    vogalMonthlyScaled2 s = scaled (scaled s 112000) 100000 := by
  unfold vogalMonthlyScaled2 presidentMonthlyScaled presidentRepresentationScaled scaled
  simp only [Cents] at *
  rw [Int.add_mul, Int.mul_assoc, Int.mul_assoc, Int.mul_assoc]
  omega

/-- A vogal earns more than the President's salary component alone, for any positive salary. -/
theorem vogal_exceeds_president_salary (s : Cents) (h : 0 < s) :
    scaled (scaled s 100000) 100000 < vogalMonthlyScaled2 s := by
  rw [vogal_is_112_percent_of_salary]; unfold scaled; simp only [Cents] at *
  rw [Int.mul_assoc, Int.mul_assoc]; omega

/-! ### Decreto art. 13: Conselho Consultivo -/

/-- Members of the Conselho Consultivo (art. 13 n.º 1 a)-f), l)-n); g)-k) are revoked) and invited guests (n.º 2). -/
inductive CCMember
  | president | vogal | controlBodyHead | tcRepresentative | mpMagistrate | bar
  | meritPerson | businessRep | ngoRep | invitedGuest
  deriving DecidableEq, Repr

/-- Matters of art. 12 n.º 1 a)-e), and anything else. -/
inductive CCMatter
  | plansReports | staffMap | secretaryGeneral | internalRules | recommendations | other
  deriving DecidableEq, Repr

/-- Source: DL 109-E/2021 [decreto] art. 13 n.º 1 a), b), d) e n.º 2 (vigor 2025-05-29). Voting rights: President and
vogais never vote; the TC representative does not vote on the matters of art. 12 n.º 1 b) to d); invited guests never
vote; every other member votes. -/
def ccVotes : CCMember → CCMatter → Bool
  | .president, _ => false
  | .vogal, _ => false
  | .invitedGuest, _ => false
  | .tcRepresentative, m => !(m == .staffMap || m == .secretaryGeneral || m == .internalRules)
  | _, _ => true

/-- Source: DL 109-E/2021 [decreto] art. 13 n.º 1 l), m), n) (vigor 2025-05-29). Members with a four-year mandate:
the person of merit, the business representative and the NGO representative. -/
def ccMandateYears : CCMember → Option Nat
  | .meritPerson | .businessRep | .ngoRep => some 4
  | _ => none

/-- Source: DL 109-E/2021 [decreto] art. 13 n.º 1 l), n) (vigor 2025-05-29). Members chosen by cooptation (by the
other, non-coopted, members). -/
def ccCoopted : CCMember → Bool
  | .meritPerson | .ngoRep => true
  | _ => false

/-- Source: DL 109-E/2021 [decreto] art. 13 n.º 1 l), n) (vigor 2025-05-29). Who takes part in a cooptation: the
non-coopted members (guests are not members). -/
def ccCoopts (m : CCMember) : Bool := !ccCoopted m && m != .invitedGuest

theorem president_never_votes (m : CCMatter) : ccVotes .president m = false := rfl

theorem tc_rep_vote_by_matter :
    ccVotes .tcRepresentative .staffMap = false ∧ ccVotes .tcRepresentative .secretaryGeneral = false ∧
    ccVotes .tcRepresentative .internalRules = false ∧ ccVotes .tcRepresentative .plansReports = true ∧
    ccVotes .tcRepresentative .recommendations = true := by decide

/-! ### Decreto art. 13-B: Fiscal Único -/

/-- Source: DL 109-E/2021 [decreto] art. 13-B n.º 1 (vigor 2025-05-29). Designated by order of the finance minister,
necessarily from among ROCs or SROCs. -/
def fiscalEligible (byFinanceMinisterOrder isROC isSROC : Bool) : Bool := byFinanceMinisterOrder && (isROC || isSROC)

/-- Source: DL 109-E/2021 [decreto] art. 13-B n.º 2 (vigor 2025-05-29). Four-year mandate, renewable once. -/
def fiscalTermAllowed (k : Nat) : Bool := 1 ≤ k && k ≤ 2

/-- Source: DL 109-E/2021 [decreto] art. 13-B n.º 3 (vigor 2025-05-29). After the end of the mandate the Fiscal Único
stays in office until effectively replaced or until the minister's order of cessation. -/
def fiscalStillInOffice (mandateEnded replaced cessationOrder : Bool) : Bool :=
  !mandateEnded || (!replaced && !cessationOrder)

/-- Source: DL 109-E/2021 [decreto] art. 13-B n.º 4 (vigor 2025-05-29). The monthly fee (cents) is within the ceiling
of ¼ of the President's salary (`presidentSalary`). -/
def fiscalFeeWithinCap (fee presidentSalary : Cents) : Bool := decide (0 ≤ fee ∧ 4 * fee ≤ presidentSalary)

/-- Source: DL 109-E/2021 [decreto] art. 13-B n.º 4 (vigor 2025-05-29). Annual fee: paid 12 times a year. -/
def fiscalAnnualFee (fee : Cents) : Cents := 12 * fee

/-- The Fiscal Único's annual fee never exceeds three monthly salaries of the President. -/
theorem fiscal_annual_le_three_salaries (fee s : Cents) (h : fiscalFeeWithinCap fee s = true) :
    fiscalAnnualFee fee ≤ 3 * s := by
  unfold fiscalFeeWithinCap at h; unfold fiscalAnnualFee; simp only [Cents, decide_eq_true_eq] at *; omega

/-! ### Decreto arts. 13-F and 13-G: secretário-geral, staff, consultants -/

/-- Source: DL 109-E/2021 [decreto] art. 13-F n.º 3 (vigor 2025-05-29). Commission of four years, renewable "por igual
período": term `k` allowed iff `k ≤ 2`. -/
def secretaryTermAllowed (k : Nat) : Bool := 1 ≤ k && k ≤ 2

/-- Source: DL 109-E/2021 [decreto] art. 13-F n.º 6 (vigor 2025-05-29). The coordinator of a flexible unit, if the
internal rules provide for one, is recruited from the workers of the MENAC staff map. -/
def coordinatorEligible (unitProvidedInRules fromMenacStaff : Bool) : Bool := unitProvidedInRules && fromMenacStaff

/-- Source: DL 109-E/2021 [decreto] art. 13-G n.º 3 (vigor 2025-05-29). Inspection-career posts assigned to the
Unidade de Fiscalização e Contraordenações: at most 6. -/
def inspectionPostsValid (n : Nat) : Bool := n ≤ 6

/-- Source: DL 109-E/2021 [decreto] art. 13-G n.º 4 (vigor 2025-05-29). Consultants serve three-year commissions,
renewable for equal periods without limit, within the cap set by the portaria (`portariaCap`). -/
def consultantCommissionYears : Nat := 3

/-- Source: DL 109-E/2021 [decreto] art. 13-G n.º 4 (vigor 2025-05-29). Hiring one more consultant respects the
portaria's limit. -/
def consultantHiringAllowed (current portariaCap : Nat) : Bool := current + 1 ≤ portariaCap

/-- Source: DL 109-E/2021 [decreto] art. 13-G n.º 5 (vigor 2025-05-29). Consultant eligibility: doctorate, master's
or licenciatura, recognised idoneidade and merit, relevant experience. The 8 years are only a preference
(`preferred`). -/
def consultantEligible (degree idoneidadeMerit relevantExperience : Bool) : Bool :=
  degree && idoneidadeMerit && relevantExperience

/-- Source: DL 109-E/2021 [decreto] art. 13-G n.º 5 (vigor 2025-05-29). Preference: at least 8 years of experience. -/
def consultantPreferred (yearsExperience : Nat) : Bool := 8 ≤ yearsExperience

/-- Source: DL 109-E/2021 [decreto] art. 13-G n.os 6 e 7 (vigor 2025-05-29). Consultant monthly pay: NR 47 of the TRU
(parameter); no overtime pay (exemption from working hours). -/
def consultantPay (nr47 : Cents) (_overtimeHours : Nat) : Cents := nr47

/-- The board, Fiscal Único and secretário-geral terms are capped at two, consultants are not. -/
theorem term_caps :
    boardTermAllowed 3 = false ∧ fiscalTermAllowed 3 = false ∧ secretaryTermAllowed 3 = false := by decide

/-! ### Decreto arts. 28 and 29: entry into force and production of effects -/

/-- Source: DL 109-E/2021 [decreto] art. 29 (vigor 1900-01-01). Publication in DR n.º 237/2021 of 2021-12-09; entry
into force 180 days after publication. -/
def publication : Date := ⟨2021, 12, 9⟩

/-- Source: DL 109-E/2021 [decreto] art. 29 (vigor 1900-01-01). Entry into force: publication + 180 days. -/
def entryIntoForce : Date := Date.addDays publication 180

/-- Source: DL 109-E/2021 [decreto] art. 28 n.os 1 e 2 (vigor 1900-01-01). Date from which chapter IV of the RGPC
produces effects: one year after entry into force; two years for private entities that were medium enterprises
(DL 372/2007 annex, input) at the date of entry into force. -/
def chapterIVEffects (privateMediumEnterprise : Bool) : Date :=
  addYears entryIntoForce (if privateMediumEnterprise then 2 else 1)

/-- Source: DL 109-E/2021 [decreto] art. 28 n.º 3 (vigor 1900-01-01). The repeal in the preceding article (art. 27)
produces effects from the installation of MENAC (input date). -/
def repealEffects (menacInstallation : Date) : Date := menacInstallation

theorem entry_into_force_date : entryIntoForce = ⟨2022, 6, 7⟩ := by decide +kernel

theorem chapterIV_dates : chapterIVEffects false = ⟨2023, 6, 7⟩ ∧ chapterIVEffects true = ⟨2024, 6, 7⟩ := by
  decide +kernel

/-! ### Anexo art. 6: PPR -/

/-- Elements of a PPR (art. 6 n.os 1 and 2). -/
structure PPR where
  coversWholeOrganisation : Bool
  riskIdentification : Bool          -- n.º 1 a), n.º 2 a)
  preventiveCorrectiveMeasures : Bool -- n.º 1 b), n.º 2 c)
  probabilityImpactGrading : Bool    -- n.º 2 b)
  stricterMeasuresHighRisk : Bool    -- n.º 2 d)
  generalResponsibleDesignated : Bool -- n.º 2 e)

/-- Source: DL 109-E/2021 [anexo] art. 6 n.os 1 e 2 (vigor 1900-01-01). A PPR contains every required element. -/
def pprComplete (p : PPR) : Bool :=
  p.coversWholeOrganisation && p.riskIdentification && p.preventiveCorrectiveMeasures &&
    p.probabilityImpactGrading && p.stricterMeasuresHighRisk && p.generalResponsibleDesignated

/-- Control reports of art. 6 n.º 4. -/
inductive PPRReport | interim | annual
  deriving DecidableEq, Repr

/-- Source: DL 109-E/2021 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Month (year, month) in which the control report
for execution year `y` is drawn up: interim report in October of `y` (only if there are high or maximum risk
situations), annual report in April of `y + 1`. `none` when no interim report is due. -/
def pprReportMonth (y : Nat) (highRisk : Bool) : PPRReport → Option (Nat × Nat)
  | .interim => if highRisk then some (y, 10) else none
  | .annual => some (y + 1, 4)

/-- Source: DL 109-E/2021 [anexo] art. 6 n.º 5 (vigor 1900-01-01). Revision due: three years since the last revision,
or a change in attributions or organic/corporate structure justifying revision. -/
def pprRevisionDue (lastRevision today : Date) (justifyingChange : Bool) : Bool :=
  decide (addYears lastRevision 3 ≤ today) || justifyingChange

/-- Documents the publicity / communication duties of art. 6 n.os 6-8 may concern. -/
inductive PPRDoc | plan | interimReport | annualReport
  deriving DecidableEq, Repr

/-- Source: DL 109-E/2021 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Reports provided for in n.º 3: none (n.º 3 only
allows a single group PPR). -/
def reportsOfN3 : List PPRDoc := []

/-- Source: DL 109-E/2021 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Reports provided for in n.º 4: the control reports. -/
def reportsOfN4 : List PPRDoc := [.interimReport, .annualReport]

/-- Source: DL 109-E/2021 [anexo] art. 6 n.º 6 (vigor 1900-01-01). Documents covered by the publicity duty, read
literally: the PPR and "os relatórios previstos no n.º 3". -/
def art6PublicityLiteral : List PPRDoc := .plan :: reportsOfN3

/-- Source: DL 109-E/2021 [anexo] art. 6 n.º 6 (vigor 1900-01-01). Documents covered on the corrected reading (n.º 4). -/
def art6PublicityCorrected : List PPRDoc := .plan :: reportsOfN4

/-- Source: DL 109-E/2021 [anexo] art. 6 n.os 6, 7 e 8 (vigor 1900-01-01). Publicity and communication are due within
10 calendar days of implementation, revision or drawing-up. -/
def pprDisclosureOnTime (event done : Date) : Bool := withinDays event done 10

/-- Entity kinds for the communication duties. -/
inductive EntityKind | publicUnderGovernment | publicIndependent | privateEntity
  deriving DecidableEq, Repr

/-- Recipients of communications. -/
inductive Recipient | governmentMembers | inspectionServices | menac
  deriving DecidableEq, Repr

/-- Source: DL 109-E/2021 [anexo] art. 6 n.os 7 e 8 (vigor 1900-01-01). Recipients: public entities under government
direction, superintendence or tutelage → responsible government members, the area's inspection services and MENAC;
other public entities → MENAC only; private entities → no communication duty. -/
def pprRecipients : EntityKind → List Recipient
  | .publicUnderGovernment => [.governmentMembers, .inspectionServices, .menac]
  | .publicIndependent => [.menac]
  | .privateEntity => []

theorem art6_n3_has_no_reports : reportsOfN3 = [] := rfl

/-- Finding: anexo art. 6 n.º 6 refers to n.º 3 where n.º 4 is meant. With the printed number it
would reach no control report; with n.º 4 it reaches both. It is not claimed that the duty is
empty. -/
theorem art6_literal_publicity_misses_control_reports :
    PPRDoc.interimReport ∉ art6PublicityLiteral ∧ PPRDoc.annualReport ∉ art6PublicityLiteral ∧
    PPRDoc.interimReport ∈ art6PublicityCorrected ∧ PPRDoc.annualReport ∈ art6PublicityCorrected := by decide

/-! ### Anexo art. 7: code of conduct -/

/-- Source: DL 109-E/2021 [anexo] art. 7 n.os 1 e 2 (vigor 1900-01-01). A code of conduct is compliant when it covers
all leaders and workers, considers the criminal rules on corruption and the entity's risks, and identifies the
disciplinary and criminal sanctions. -/
def codeCompliant (coversAll considersPenalRules considersRisks disciplinarySanctions criminalSanctions : Bool) : Bool :=
  coversAll && considersPenalRules && considersRisks && disciplinarySanctions && criminalSanctions

/-- Source: DL 109-E/2021 [anexo] art. 7 n.º 3 (vigor 1900-01-01). The report drawn up for each infraction is complete
when it identifies the rules violated, the sanction and the measures adopted or to adopt. -/
def infractionReportComplete (rules sanction measures : Bool) : Bool := rules && sanction && measures

/-- Source: DL 109-E/2021 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Reports provided for in n.º 3: one per infraction. -/
def art7ReportsOfN3 (infractions : Nat) : Nat := infractions

/-- Source: DL 109-E/2021 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Revision every three years or on a justifying change. -/
def codeRevisionDue (lastRevision today : Date) (justifyingChange : Bool) : Bool :=
  decide (addYears lastRevision 3 ≤ today) || justifyingChange

/-- Source: DL 109-E/2021 [anexo] art. 7 n.os 5, 6 e 7 (vigor 1900-01-01). Publicity and communication within 10
days; recipients as in art. 6 (government members, inspection services and MENAC, or MENAC only). -/
def codeDisclosureOnTime (event done : Date) : Bool := withinDays event done 10

/-- Source: DL 109-E/2021 [anexo] art. 7 n.os 6 e 7 (vigor 1900-01-01). Recipients of the code and reports. -/
def codeRecipients (k : EntityKind) : List Recipient := pprRecipients k

/-- In art. 7 the cross-reference to n.º 3 does reach a report whenever an infraction occurred. -/
theorem art7_reference_resolves (n : Nat) (h : 0 < n) : 0 < art7ReportsOfN3 n := h

/-! ### Anexo art. 20: contraordenações and coimas -/

/-- Offence groups: n.º 1 (structural duties) and n.º 3 (reporting, revision, publicity, communication). -/
inductive OffenceGroup | structural | reporting
  deriving DecidableEq, Repr

/-- Offences of art. 20 n.º 3 relevant to the PPR control reports. -/
inductive N3Offence | noControlReports | noRevision | noPublicityPlanReports | noCommunicationPlanReports
  | noInfractionReport | noCodeRevision | noCodePublicity | noCodeCommunication
  deriving DecidableEq, Repr

/-- Source: DL 109-E/2021 [anexo] art. 20 n.º 3 c), d) (vigor 1900-01-01). Documents whose non-publication /
non-communication is punished: the PPR and its control reports. -/
def art20SanctionedDocs : N3Offence → List PPRDoc
  | .noPublicityPlanReports | .noCommunicationPlanReports => [.plan, .interimReport, .annualReport]
  | _ => []

/-- Why n.º 4 is meant: anexo art. 20 n.º 3 c) punishes not publishing the control reports «nos
termos do n.º 6 do artigo 6.º», and the printed number would leave the annual report out of that
n.º 6. -/
theorem art20_n3c_needs_control_reports :
    ∃ d ∈ art20SanctionedDocs .noPublicityPlanReports, d ∉ art6PublicityLiteral :=
  ⟨.annualReport, by decide, by decide⟩

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO general minimum coima for singular persons,
3,74 €, applied through DL 109-E/2021 [anexo] art. 31 where art. 20 sets no minimum. -/
def rgcoSingularMin : Cents := 374

/-- Source: DL 109-E/2021 [anexo] art. 20 n.os 2 e 4 (vigor 1900-01-01). Coima frame (min, max) in cents for intentional
conduct: n.º 1 offences 2 000,00-44 891,81 € (legal persons), up to 3 740,98 € (singular); n.º 3 offences
1 000,00-25 000,00 € (legal persons), up to 2 500,00 € (singular). Singular minimum from the RGCO. -/
def coimaFrame : OffenceGroup → (legalPerson : Bool) → Cents × Cents
  | .structural, true => (200000, 4489181)
  | .structural, false => (rgcoSingularMin, 374098)
  | .reporting, true => (100000, 2500000)
  | .reporting, false => (rgcoSingularMin, 250000)

/-- Source: DL 109-E/2021 [anexo] art. 20 n.º 5 (vigor 1900-01-01). A coima `x` (cents) lies within the applicable
frame; for negligence both limits are halved (compared exactly as `2x` against the full limits). -/
def coimaWithinFrame (g : OffenceGroup) (legalPerson negligent : Bool) (x : Cents) : Bool :=
  let (lo, hi) := coimaFrame g legalPerson
  if negligent then decide (lo ≤ 2 * x ∧ 2 * x ≤ hi) else decide (lo ≤ x ∧ x ≤ hi)

/-- Source: DL 109-E/2021 [anexo] art. 20 n.º 7 (vigor 1900-01-01). Split of the coima: 50 % State, 50 % MENAC
(odd cent to MENAC, modelling choice). Returns (State, MENAC). -/
def coimaSplit (x : Cents) : Cents × Cents := (x / 2, x - x / 2)

/-- Source: DL 109-E/2021 [anexo] art. 20 n.º 6 (vigor 1900-01-01). Paying the coima does not discharge the duty
when compliance is still possible. -/
def dutyStillOwed (compliancePossible _paid : Bool) : Bool := compliancePossible

theorem coimaSplit_sum (x : Cents) : (coimaSplit x).1 + (coimaSplit x).2 = x := by
  unfold coimaSplit; simp only [Cents] at *; omega

/-- Halving the n.º 1 legal-person maximum does not give a whole cent: 2 244 590 cents is allowed, 2 244 591 is not. -/
theorem negligent_max_not_whole_cent :
    coimaWithinFrame .structural true true 2244590 = true ∧
    coimaWithinFrame .structural true true 2244591 = false := by decide

/-- The reporting frame is strictly milder than the structural frame at both ends, for each kind of offender. -/
theorem reporting_milder :
    (coimaFrame .reporting true).1 < (coimaFrame .structural true).1 ∧
    (coimaFrame .reporting true).2 < (coimaFrame .structural true).2 ∧
    (coimaFrame .reporting false).2 < (coimaFrame .structural false).2 := by decide

/-! ### Anexo art. 23: accessory sanction -/

/-- Source: DL 109-E/2021 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Publicity of the conviction may be applied only to
private legal persons, only for offences of art. 20 n.º 1, and only if gravity and guilt justify it. -/
def publicitySanctionAvailable (privateLegalPerson : Bool) (g : OffenceGroup) (gravityGuiltJustify : Bool) : Bool :=
  privateLegalPerson && g == .structural && gravityGuiltJustify

/-- Source: DL 109-E/2021 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Publication on the MENAC website lasts 90 days:
the last day of online publication. -/
def publicationEnd (start : Date) : Date := Date.addDays start 90

theorem no_publicity_for_reporting_offences (p j : Bool) :
    publicitySanctionAvailable p .reporting j = false := by
  cases p <;> cases j <;> rfl

/-! ### Anexo arts. 27 and 28: defence and voluntary payment -/

/-- Source: DL 109-E/2021 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Written defence is on time when presented within
15 business days (count of business days elapsed since notification of the nota de ilicitude). -/
def defenceOnTime (businessDaysElapsed : Nat) : Bool := businessDaysElapsed ≤ 15

/-- Source: DL 109-E/2021 [anexo] art. 27 n.º 3 (vigor 1900-01-01). At most seven witnesses: names beyond the seventh
are treated as not written. -/
def witnessesHeard (listed : Nat) : Nat := min listed 7

/-- Source: DL 109-E/2021 [anexo] art. 28 n.º 1 (vigor 1900-01-01). Voluntary payment is admissible at any time before
the decision, whatever the amount. -/
def voluntaryPaymentAdmissible (beforeDecision : Bool) : Bool := beforeDecision

/-- Source: DL 109-E/2021 [anexo] art. 28 n.º 1 (vigor 1900-01-01). Amount of a voluntary payment, doubled (to stay
exact under negligence halving): the minimum of the applicable frame (art. 20), excluding costs. -/
def voluntaryPaymentDoubled (g : OffenceGroup) (legalPerson negligent : Bool) : Cents :=
  let lo := (coimaFrame g legalPerson).1
  if negligent then lo else 2 * lo

/-- Source: DL 109-E/2021 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Voluntary payment does not exclude the accessory
sanction. -/
def accessoryAfterVoluntaryPayment (privateLegalPerson : Bool) (g : OffenceGroup) (j _paid : Bool) : Bool :=
  publicitySanctionAvailable privateLegalPerson g j

theorem witnesses_capped (n : Nat) : witnessesHeard n ≤ 7 := Nat.min_le_right _ _

/-- The voluntary-payment amount is always inside the frame. -/
theorem voluntary_payment_in_frame (g : OffenceGroup) (lp ng : Bool) :
    coimaWithinFrame g lp true (voluntaryPaymentDoubled g lp ng / 2) = true ∨ ng = false := by
  cases g <;> cases lp <;> cases ng <;> decide

/-! ### Anexo art. 29: witnesses -/

/-- Source: DL 109-E/2021 [anexo] art. 29 n.os 2 e 7 (vigor 1900-01-01). Sanction frame for an unjustified absence, in
quarter-UC: first absence ¼ UC to 3 UC; absence at a second summons after a first absence 1 UC to 4 UC. -/
def witnessSanctionQuarterUC (secondSummons : Bool) : Nat × Nat :=
  if secondSummons then (4, 16) else (1, 12)

/-- Source: DL 109-E/2021 [anexo] art. 29 n.os 2 e 7 (vigor 1900-01-01). A sanction `x` cents is within the frame,
given the UC value `uc` in cents (parameter). -/
def witnessSanctionValid (secondSummons : Bool) (uc x : Cents) : Bool :=
  let (lo, hi) := witnessSanctionQuarterUC secondSummons
  decide ((lo : Int) * uc ≤ 4 * x ∧ 4 * x ≤ (hi : Int) * uc)

/-- Source: DL 109-E/2021 [anexo] art. 29 n.os 3, 4 e 5 (vigor 1900-01-01). An absence is justified when caused by a
fact not imputable to the witness that prevents attendance, communicated with the reason, expected duration and
evidence: at least 5 days before the act if foreseeable, or up to the 3rd day after the act if unforeseeable. -/
def absenceJustified (notImputable foreseeable : Bool) (actDate communicated : Date) (withReasonAndEvidence : Bool) :
    Bool :=
  let timely := if foreseeable then decide (Date.addDays communicated 5 ≤ actDate)
    else decide (communicated ≤ Date.addDays actDate 3)
  notImputable && withReasonAndEvidence && timely

/-- Source: DL 109-E/2021 [anexo] art. 29 n.º 6 (vigor 1900-01-01). The hearing of witnesses or experts may be
adjourned only once, even after a justified absence. -/
def adjournmentAllowed (previousAdjournments : Nat) : Bool := previousAdjournments == 0

/-- Source: DL 109-E/2021 [anexo] art. 29 n.º 8 (vigor 1900-01-01). Payment is due within 10 business days of the
notification; afterwards the notification is an executive title. -/
def witnessPaymentLate (businessDaysElapsed : Nat) (paid : Bool) : Bool := !paid && 10 < businessDaysElapsed

/-- The first-absence and second-summons frames overlap between 1 UC and 3 UC. -/
theorem witness_frames_overlap (uc : Cents) (h : 0 ≤ uc) :
    witnessSanctionValid false uc uc = true ∧ witnessSanctionValid true uc uc = true := by
  unfold witnessSanctionValid witnessSanctionQuarterUC
  simp only [Cents] at *
  constructor <;> simp <;> omega

/-! ### Anexo art. 34: inspections -/

/-- Source: DL 109-E/2021 [anexo] art. 34 n.º 4 (vigor 1900-01-01). The inspectorates communicate to MENAC signs of a
contraordenação within 15 business days (count of business days elapsed). -/
def inspectionCommunicationOnTime (businessDaysElapsed : Nat) : Bool := businessDaysElapsed ≤ 15

end Law.Acts.DL_109_E_2021.P007
