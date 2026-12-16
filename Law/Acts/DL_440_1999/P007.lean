import Law.Common

/-!
# DL 440/1999 (serviços de apoio do Tribunal de Contas), batch 007

## Articles formalized
* 3 (Gabinete): n.º 6, designations and service contracts in the Gabinete lapse when the Presidente ceases
  functions; n.º 4, the chefe do Gabinete may be the director-geral.
* 9 (serviços de apoio regionais): n.º 4 g) and m), the subdirector-geral's competence to grant licences by duration
  (more than 30 days, with the listed exclusions; up to 30 days only to directly dependent dirigentes).
* 12 (auditor-coordenador): n.º 1 b) licences up to 30 days; n.º 2 recruitment pools.
* 13 (auditor-chefe): n.º 2 recruitment pools.
* 14 (carreira especial de auditor): n.º 5 minimum length of the training course (one year); n.º 2-3 entry to
  auditor verificador; n.º 7 requirements to compete for auditor (5 / 5-of-last-10 / 9 years).
* 21 (período experimental): minimum lengths (one year / six months), cessation at any time on manifest
  inadequacy, suspensive appeal, counting of the period in the career.
* 23 (oficiais de justiça): three-year renewable comissão de serviço, same category.
* 24 (estatuto remuneratório): n.º 2 base pay of auditor-coordenador / auditor-chefe (last / penultimate escalão of
  juiz de direito) and the n.º 7 ceiling of 90 % of the juiz conselheiro's base pay.
* 27-A (deveres especiais): n.º 2 lifting of secrecy for own defence, n.º 3 survival after cessation, n.º 4
  three-year permanence after the experimental period unless the training costs are compensated.
* 48 (entrada em vigor): n.º 1 first day of the month after publication (published 1999-11-02, DR n.º 255/1999,
  as shown in the DB header), n.º 2 fill caps of 75 / 80 / 85 % in years 1-3.

## Modelling choices and readings
* Judgment facts ("licenciatura adequada", "manifesta inadequação", "reconhecido mérito") are `Bool` inputs.
  Service times are in whole months or years as stated; money in cents, rates in milli-percent.
* 12 n.º 2: the DB text has two alíneas a): "Auditores-chefes com, pelo menos, três anos de serviço no cargo" and
  "Auditores-chefes". This looks like a consolidation artefact (old and new wording kept side by side), not a
  rule; both readings are kept (`Reading12a`) and `readings12a_differ` gives the exact cases where they differ.
  Under the strict reading the three-year condition is bypassed by any auditor-chefe who is also a career auditor
  or consultor (alínea c) has no seniority for them): `strict12a_bypassed_by_c`. Note only.
* 12 n.º 2 c): "estes com, pelo menos, três anos" is read as applying only to auditores verificadores.
* 24 n.º 2 vs n.º 7: the escalão values of juiz de direito and the juiz conselheiro base pay are outside the DB
  text, so they are parameters. n.º 7 says "em caso algum", so the effective pay is the n.º 2 value capped at 90 %
  (`effectivePay`); `cap_binds_iff` says when the cap bites. Whether it bites in practice depends on values
  outside this act: not a finding.
* 27-A n.º 3 names only "auditores e consultores"; whether it covers auditores verificadores (a category of the
  auditor career) is a flag (`verificadorIncluded`). Note only.
* 48 n.º 2: the caps are on the fill rate of the sede staff quadro; spent by its own terms after the third year
  of vigência (from 2002-12-01 no cap applies), formalized anyway with the computed dates.

## Notes (not findings)
* 9 n.º 4 skips alínea i) (h then j): drafting/DB numbering, no effect.
* 9 n.º 4 g)/m): read literally, the subdirector-geral's own general competence covers licences of more than 30
  days for any staff but licences of up to 30 days only for directly dependent dirigentes
  (`short_licence_nondirigente_not_general`). The text adds "para além das competências ... delegadas", so this is
  a gap only in the general list, not in the law. Note only.
* 14 n.º 5 / 21 n.º 1: course of at least one year inside an experimental period of at least one year; consistent
  (`course_fits_minimum_period`).

## Findings
None.

## Left out
Organisational provisions: composition of the Gabinete (3 n.º 1-2, 5, 7), organisation by despacho (9 n.º 1-3),
the remaining general competences (9 n.º 4, 5; 12 n.º 1 a), c), d); 13 n.º 1), selection methods (14 n.º 8-10),
negotiation of pay position (14 n.º 11), anexo i pay table and index 100 (24 n.º 1, 4, 6), the list of duties in
27-A n.º 1, and 12 n.º 3 (equiparação for art. 19 of Lei 98/97, not read).
-/

namespace Law.Acts.DL_440_1999.P007

open Law

/-! ## Article 3 -/

/-- Source: DL 440/1999 [decreto] art. 3 n.º 6 (vigor 2023-12-27). A designation or service contract for the
Gabinete exists only while the Presidente who made it is still in functions ("caducando ... com a cessação de
funções do Presidente"). -/
def gabineteSituationSubsists (madeByPresident presidentStillInFunctions : Bool) : Bool :=
  madeByPresident && presidentStillInFunctions

/-- Source: DL 440/1999 [decreto] art. 3 n.º 4 (vigor 2023-12-27). Appointment of the chefe do Gabinete: by
despacho of the Presidente; the appointee may be the director-geral (or anyone the Presidente chooses). -/
def chefeGabineteValid (byDespachoPresidente : Bool) : Bool := byDespachoPresidente

theorem cessation_ends_all (m : Bool) : gabineteSituationSubsists m false = false := by
  cases m <;> rfl

/-! ## Article 9 n.º 4 g), m) -/

/-- Licence types excluded from 9 n.º 4 g). -/
inductive LicenceKind
  | ordinary
  | semVencimentoUmAnoInteressePublico
  | longaDuracao
  | regressoAtividade
  deriving DecidableEq, Repr

/-- Source: DL 440/1999 [decreto] art. 9 n.º 4 g) m) (vigor 1900-01-01). General competence of the
subdirector-geral of a regional support service to grant a licence of `days` days: g) more than 30 days, except
the excluded kinds; m) up to 30 days, only to dirigentes directly dependent on him. -/
def subdirectorMayGrantLicence (days : Nat) (kind : LicenceKind) (directlyDependentDirigente : Bool) : Bool :=
  if days > 30 then kind == LicenceKind.ordinary
  else directlyDependentDirigente

theorem short_licence_nondirigente_not_general (d : Nat) (h : d ≤ 30) (k : LicenceKind) :
    subdirectorMayGrantLicence d k false = false := by
  unfold subdirectorMayGrantLicence
  simp [show ¬ d > 30 by omega]

/-! ## Article 12 -/

/-- Source: DL 440/1999 [decreto] art. 12 n.º 1 b) (vigor 2023-12-27). The auditor-coordenador may grant licences
to DAT staff for up to 30 days. -/
def coordinatorMayGrantLicence (days : Nat) : Bool := days ≤ 30

/-- Profile of a candidate for the auditor recruitment pools (articles 12 n.º 2 and 13 n.º 2). -/
structure Candidate where
  isAuditorChefe : Bool
  yearsAsAuditorChefe : Nat
  publicEmployee : Bool
  licenciatura : Bool
  /-- years of dirigente functions in operative inspection/audit, financial/patrimonial or ICT services -/
  yearsDirigenteAudit : Nat
  isCareerAuditorOrConsultor : Bool
  isAuditorVerificador : Bool
  yearsAsVerificador : Nat
  inInspectionCareer : Bool
  yearsAuditConsulting : Nat
  /-- not bound to the public service -/
  external : Bool
  yearsMeritAuditPrivate : Nat
  meritRecognised : Bool
  deriving Repr

/-- The two DB versions of 12 n.º 2 a). -/
inductive Reading12a
  | strict  -- "Auditores-chefes com, pelo menos, três anos de serviço no cargo"
  | plain   -- "Auditores-chefes"
  deriving DecidableEq, Repr

/-- Source: DL 440/1999 [decreto] art. 12 n.º 2 (vigor 2023-12-27). Eligibility for auditor-coordenador:
a) auditores-chefes (with or without three years, per reading); b) public employees with licenciatura and at
least three years of dirigente audit functions; c) auditores/consultores of the TC, or auditores verificadores with
at least three years; d) inspection careers, licenciatura, six years of audit; e) external, licenciatura, ten years
of recognised merit. -/
def eligibleCoordinator (r : Reading12a) (c : Candidate) : Bool :=
  (c.isAuditorChefe && (r == .plain || decide (c.yearsAsAuditorChefe ≥ 3)))
  || (c.publicEmployee && c.licenciatura && decide (c.yearsDirigenteAudit ≥ 3))
  || c.isCareerAuditorOrConsultor
  || (c.isAuditorVerificador && decide (c.yearsAsVerificador ≥ 3))
  || (c.inInspectionCareer && c.licenciatura && decide (c.yearsAuditConsulting ≥ 6))
  || (c.external && c.licenciatura && c.meritRecognised && decide (c.yearsMeritAuditPrivate ≥ 10))

/-- Source: DL 440/1999 [decreto] art. 13 n.º 2 (vigor 2023-12-27). Eligibility for auditor-chefe: a) public
employees with licenciatura who held dirigente audit functions (no minimum); b) career auditors and consultores;
c) inspection careers, licenciatura, three years of audit; d) external, licenciatura, eight years of recognised
merit. -/
def eligibleChefe (c : Candidate) : Bool :=
  (c.publicEmployee && c.licenciatura && decide (c.yearsDirigenteAudit ≥ 1))
  || c.isCareerAuditorOrConsultor
  || (c.inInspectionCareer && c.licenciatura && decide (c.yearsAuditConsulting ≥ 3))
  || (c.external && c.licenciatura && c.meritRecognised && decide (c.yearsMeritAuditPrivate ≥ 8))

/-- The strict reading implies the plain one. -/
theorem strict_implies_plain (c : Candidate) :
    eligibleCoordinator .strict c = true → eligibleCoordinator .plain c = true := by
  unfold eligibleCoordinator
  cases c.isAuditorChefe <;> simp_all

/-- The readings differ exactly for an auditor-chefe with less than three years who qualifies under no other
alínea. -/
theorem readings12a_differ (c : Candidate) :
    eligibleCoordinator .plain c ≠ eligibleCoordinator .strict c ↔
      (c.isAuditorChefe = true ∧ c.yearsAsAuditorChefe < 3 ∧
        eligibleCoordinator .strict c = false) := by
  unfold eligibleCoordinator
  cases h1 : c.isAuditorChefe <;> simp <;>
    by_cases h2 : 3 ≤ c.yearsAsAuditorChefe <;> simp_all <;> omega

/-- Under the strict reading, the three-year condition does not bind an auditor-chefe who is a career auditor or
consultor: alínea c) admits them with no seniority. -/
theorem strict12a_bypassed_by_c (c : Candidate) (h : c.isCareerAuditorOrConsultor = true) :
    eligibleCoordinator .strict c = true := by
  unfold eligibleCoordinator; simp [h]

/-- Every external candidate eligible for coordenador (e) is eligible for chefe (d): 10 years ≥ 8 years. -/
theorem external_coordinator_implies_chefe (c : Candidate)
    (h : (c.external && c.licenciatura && c.meritRecognised && decide (c.yearsMeritAuditPrivate ≥ 10)) = true) :
    eligibleChefe c = true := by
  unfold eligibleChefe
  simp_all
  omega

/-! ## Article 14 -/

/-- Source: DL 440/1999 [decreto] art. 14 n.º 5 (vigor 1900-01-01). The specific training course, defined by
despacho of the Presidente on proposal of the director-geral, lasts at least one year (12 months). -/
def courseLengthValid (months : Nat) : Bool := decide (months ≥ 12)

/-- Source: DL 440/1999 [decreto] art. 14 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). Entry into auditor verificador:
general requirements and adequate licenciatura (n.º 2), a knowledge test applied (n.º 3), and approval in the
specific course during the experimental period (n.º 4). -/
def verificadorIntegrated (generalReqs licenciaturaAdequada knowledgeTestApplied courseApproved : Bool) : Bool :=
  generalReqs && licenciaturaAdequada && knowledgeTestApplied && courseApproved

/-- Source: DL 440/1999 [decreto] art. 14 n.º 7 (vigor 1900-01-01). Admission to the concurso for auditor: at least
one of a) 5 or more years as auditor verificador; b) dirigente in the TC support services for at least 5 years
within the last 10 years; c) at least 9 years of audit, inspection, direction or management experience. -/
def mayCompeteForAuditor (yearsVerificador yearsDirigenteTCLast10 yearsExperience : Nat) : Bool :=
  decide (yearsVerificador ≥ 5) || decide (min yearsDirigenteTCLast10 10 ≥ 5) || decide (yearsExperience ≥ 9)

/-! ## Article 21 -/

/-- Categories of the auditor career. -/
inductive AuditorCategory
  | verificador
  | auditor
  deriving DecidableEq, Repr

/-- Source: DL 440/1999 [decreto] art. 21 n.º 1 n.º 2 (vigor 2023-12-27). Minimum length of the experimental period
in months: one year for auditor verificador, six months for auditor. -/
def minExperimentalMonths : AuditorCategory → Nat
  | .verificador => 12
  | .auditor => 6

/-- Source: DL 440/1999 [decreto] art. 21 n.º 1 (vigor 2023-12-27). An experimental period of `months` months is
long enough; for auditor verificador it must also contain the specific course. -/
def experimentalPeriodValid (cat : AuditorCategory) (months courseMonths : Nat) : Bool :=
  decide (months ≥ minExperimentalMonths cat) &&
    (cat != .verificador || (courseLengthValid courseMonths && decide (courseMonths ≤ months)))

/-- The course of 14 n.º 5 always fits a period of the 21 n.º 1 minimum length when it lasts exactly a year. -/
theorem course_fits_minimum_period :
    experimentalPeriodValid .verificador 12 12 = true := by decide

/-- A verificador period can never be valid with fewer than 12 months, whatever the course. -/
theorem verificador_needs_year (m c : Nat) (h : m < 12) :
    experimentalPeriodValid .verificador m c = false := by
  unfold experimentalPeriodValid minExperimentalMonths
  simp; omega

/-- Source: DL 440/1999 [decreto] art. 21 n.º 3 n.º 4 n.º 5 (vigor 2023-12-27). Early cessation of the
experimental period takes effect only if: manifest inadequacy, decision of the director-geral on a reasoned jury
proposal, and the necessary hierarchical appeal to the Presidente (suspensive) is not pending and not upheld. -/
def earlyCessationEffective (manifestInadequacy decidedByDG onJuryProposal appealPending appealUpheld : Bool) :
    Bool :=
  manifestInadequacy && decidedByDG && onJuryProposal && !appealPending && !appealUpheld

theorem pending_appeal_suspends (a b c d : Bool) : earlyCessationEffective a b c true d = false := by
  cases a <;> cases b <;> cases c <;> cases d <;> rfl

/-- Source: DL 440/1999 [decreto] art. 21 n.º 7 (vigor 2023-12-27). Months of career service counted: the
experimental period counts in full. -/
def careerMonths (experimentalMonths laterMonths : Nat) : Nat := experimentalMonths + laterMonths

/-! ## Article 23 -/

/-- Source: DL 440/1999 [decreto] art. 23 (vigor 1900-01-01). Provision by comissão de serviço of a oficial de
justiça post: same category in the judicial services quadros; the commission lasts three years and is renewable;
`period` is the 0-based number of the current commission. -/
def comissaoOficialJustica (sameCategory : Bool) (period : Nat) (renewed : Bool) : Bool :=
  sameCategory && (period == 0 || renewed)

/-- Source: DL 440/1999 [decreto] art. 23 (vigor 1900-01-01). Length of each comissão de serviço in years. -/
def comissaoYears : Nat := 3

/-- Source: DL 440/1999 [decreto] art. 23 (vigor 1900-01-01). Year (counted from the start, 0-based) in which
the comissão number `k` (0-based) ends. -/
def comissaoEndYear (k : Nat) : Nat := comissaoYears * (k + 1)

/-! ## Article 24 -/

/-- Pay posts with a fixed base pay under 24 n.º 2. -/
inductive PayPost
  | auditorCoordenador
  | auditorChefe
  deriving DecidableEq, Repr

/-- Source: DL 440/1999 [decreto] art. 24 n.º 2 (vigor 2023-12-27). Base pay: last escalão of juiz de direito for
the auditor-coordenador, penultimate for the auditor-chefe (values are parameters, in cents). -/
def payN2 (p : PayPost) (juizDireitoLast juizDireitoPenult : Cents) : Cents :=
  match p with
  | .auditorCoordenador => juizDireitoLast
  | .auditorChefe => juizDireitoPenult

/-- Source: DL 440/1999 [decreto] art. 24 n.º 7 (vigor 2023-12-27). Ceiling on the monthly gross base pay of
support-service workers: 90 % of the juiz conselheiro's monthly gross base pay (exact, in 10⁻⁵ cent). -/
def ceilingRate : Rate := 90000

/-- Source: DL 440/1999 [decreto] art. 24 n.º 7 (vigor 2023-12-27). Whether a base pay respects the ceiling. -/
def withinCeiling (pay conselheiro : Cents) : Bool :=
  decide (pay * 100000 ≤ scaled conselheiro ceilingRate)

/-- Source: DL 440/1999 [decreto] art. 24 n.º 2 n.º 7 (vigor 2023-12-27). Effective base pay: the n.º 2 value,
capped "em caso algum" at 90 % of the juiz conselheiro (cap rounded down to the cent). -/
def effectivePay (p : PayPost) (last penult conselheiro : Cents) : Cents :=
  min (payN2 p last penult) (scaled conselheiro ceilingRate / 100000)

theorem effective_within_ceiling (p : PayPost) (l q k : Cents) :
    withinCeiling (effectivePay p l q k) k = true := by
  unfold withinCeiling effectivePay scaled ceilingRate
  simp only [decide_eq_true_eq]
  have h2 : k * 90000 / 100000 * 100000 ≤ k * 90000 := Int.ediv_mul_le _ (by decide)
  rw [Int.min_def]; split <;> (unfold Cents at *; omega)

/-- The cap bites (n.º 2 value is reduced) exactly when that value exceeds 90 % of the conselheiro's pay,
rounded down. -/
theorem cap_binds_iff (p : PayPost) (l q k : Cents) :
    effectivePay p l q k < payN2 p l q ↔ scaled k ceilingRate / 100000 < payN2 p l q := by
  unfold effectivePay; rw [Int.min_def]; split <;> (unfold Cents at *; omega)

/-! ## Article 27-A -/

/-- Source: DL 440/1999 [decreto] art. 27-A n.º 2 (vigor 2023-12-27). Secrecy and professional reserve are lifted
only for the worker's own defence in disciplinary or judicial proceedings, and only on matter of that case. -/
def secrecyLifted (ownDefenceInProceedings matterOfThatCase : Bool) : Bool :=
  ownDefenceInProceedings && matterOfThatCase

/-- Source: DL 440/1999 [decreto] art. 27-A n.º 1 a) b) n.º 3 (vigor 2023-12-27). Whether secrecy binds a person:
in functions (n.º 1), or after suspension/cessation if auditor or consultor (n.º 3); whether auditores
verificadores count as "auditores" in n.º 3 is the flag `verificadorIncluded`. -/
def secrecyBinds (inFunctions : Bool) (cat : Option AuditorCategory) (isConsultor verificadorIncluded : Bool)
    (ownDefence matterOfCase : Bool) : Bool :=
  let covered := inFunctions || isConsultor || cat == some .auditor ||
    (cat == some .verificador && verificadorIncluded)
  covered && !secrecyLifted ownDefence matterOfCase

/-- Source: DL 440/1999 [decreto] art. 27-A n.º 4 (vigor 2023-12-27). Minimum permanence after the experimental
period, in months (three years). -/
def permanenceMonths : Nat := 36

/-- Source: DL 440/1999 [decreto] art. 27-A n.º 4 (vigor 2023-12-27). Leaving the TC `months` months after the end
of the experimental period complies iff the three years are served or the extraordinary training expenses are
compensated under the recruitment agreement. -/
def leavingCompliant (months : Nat) (compensated : Bool) : Bool :=
  decide (months ≥ permanenceMonths) || compensated

/-! ## Article 48 -/

/-- Source: DL 440/1999 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Entry into force: day 1 of the month following
publication. -/
def entryIntoForce (pub : Date) : Date :=
  if pub.m = 12 then ⟨pub.y + 1, 1, 1⟩ else ⟨pub.y, pub.m + 1, 1⟩

/-- Publication date, from the DB header of the act (DR n.º 255/1999, Série I-A de 1999-11-02). -/
def publication : Date := ⟨1999, 11, 2⟩

theorem entry_1999_12_01 : entryIntoForce publication = ⟨1999, 12, 1⟩ := by decide

/-- Source: DL 440/1999 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Year of vigência (1-based) of a date on or
after entry into force, counting years from the entry-into-force anniversary (1 December). -/
def yearOfVigencia (t : Date) : Nat :=
  let e := entryIntoForce publication
  if t < e then 0 else
  (t.y - e.y) + (if t.m < e.m then 0 else 1)

/-- Source: DL 440/1999 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Maximum fill rate of the sede staff quadro in
milli-percent during years 1-3 of vigência; `none` = no cap. -/
def fillCap : Nat → Option Rate
  | 1 => some 75000
  | 2 => some 80000
  | 3 => some 85000
  | _ => none

/-- Source: DL 440/1999 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Whether filling `filled` of `total` posts on
date `t` respects the cap. -/
def fillAllowed (t : Date) (filled total : Nat) : Bool :=
  match fillCap (yearOfVigencia t) with
  | none => true
  | some r => decide ((filled : Int) * 100000 ≤ (total : Int) * r)

theorem cap_first_year : yearOfVigencia ⟨2000, 11, 30⟩ = 1 := by decide
theorem cap_third_year_end : yearOfVigencia ⟨2002, 11, 30⟩ = 3 := by decide
theorem cap_spent : yearOfVigencia ⟨2002, 12, 1⟩ = 4 := by decide

theorem spent_after_three (t : Date) (h : yearOfVigencia t ≥ 4) (f n : Nat) : fillAllowed t f n = true := by
  unfold fillAllowed
  have : fillCap (yearOfVigencia t) = none := by
    generalize yearOfVigencia t = n at h ⊢
    obtain ⟨m, rfl⟩ : ∃ m, n = m + 4 := ⟨n - 4, by omega⟩
    rfl
  rw [this]

end Law.Acts.DL_440_1999.P007
