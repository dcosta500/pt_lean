import Law.Common

/-!
# Varios batch 1792: DL 73/1990 (medical careers: working regimes, pay, overtime, dispensations),
# Lei 32/2012 (urban rehabilitation: object, entry into force), DL 103/2017 (DGARTES arts funding),
# DL 27-C/2000 (serviços mínimos bancários), DL 107/2017 (payment-account switching)

## Validity
DL 177/2009 [decreto] art. 36 a) revoked DL 73/1990 from 2009-08-09, except art. 24 n.ºs 5 to 9
and 11 to 14 and art. 31 n.ºs 5 to 16. The other acts of this module are not in that revocation.
* Arts. 24 and 31: the paragraphs formalized here are among those kept, but only for situations
  that DL 177/2009 does not cover, where they do not contradict it, and «até ao início da vigência
  do instrumento de regulamentação colectiva de trabalho referido no n.º 1 do artigo 35.º». The
  first agreement for this career, ACT 2/2009, came into force on 2009-11-01 (cláusula 2.ª n.º 1)
  and binds the members of the unions that signed it (cláusula 1.ª n.º 2). The DB still prints
  these paragraphs as in force, and this module formalizes that text.
* Arts. 9 and 11: revoked on 2009-08-09. The DB gives art. 9 as put back in force, and art. 11 as
  amended, by DL 93/2011 art. 1, from 2011-08-02. That act is not in the DB, so its terms were not
  read.

## Articles formalized
* DL 73/1990 [decreto] art. 9 (regimes, 35 h / 42 h, dedicação exclusiva only for clínica geral and hospitalar,
  incompatibilities and the n.º 7 list of remunerations that do not break the renunciation), art. 11 n.ºs 3–4
  (25 % supplement for 42 h, holiday and Christmas subsidies of equal amount), art. 24 n.ºs 5–13 (clínica geral:
  6 h / 12 h overtime ceiling, dispensation and its suspension, contracting ban, urgência dispensations by age,
  1 h per year reduction), art. 31 n.ºs 5–15 (hospitalar: the same scheme with 12 h for everybody, conversion of
  12 h of urgência into 24 h of prevenção).
* Lei 32/2012 [decreto] art. 1 c) (buildings concluded at least 30 years ago), art. 9 (entry into force 30 days after
  publication on 2012-08-14, as shown by the DB header).
* DL 103/2017 [corpo] art. 8 (10-day deadline of the annual declaration), art. 10 (eligibility for the biennial and
  quadrennial modalities, renewal, annual update by CPI capped at 2 %, rounded to the euro), art. 11 (18-month limit
  and its exceptions), art. 13 (choice of procedure: concurso always for sustentado, simplified only up to 5 000 €
  save art. 11 n.º 2 a)), art. 16 n.º 4 (15 business days to sign), art. 23 (sanctions, bar of at most 5 years).
* DL 27-C/2000 [decreto] art. 3 (annual charges ≤ 1 % of the IAS, included transfers, debit-card replacement),
  art. 4 (access, 10 business days, closed list of refusal grounds), art. 4-B (co-holders over 65 or dependent,
  ≥ 60 % invalidity), art. 5 (resolution grounds, effects, 60 days, fee difference), art. 5-A (ADR: ≥ 2 entities,
  15 days to inform the Banco de Portugal), art. 7-D (coima frames 100–10 000 € and 200–20 000 €, the 60/40 split).
* DL 107/2017 [decreto] art. 4 (list of 10 to 20 services, reviewed every four years), arts. 17–20 (switching
  timeline: 2, 5 and 5 business days, switch date at least the sixth business day after the documents).

## Modelling choices and readings
* Business days are given as indices in a business-day calendar (`Nat`), supplied by the caller; calendar-day
  periods use `Date.addDays` with the day of the trigger not counted.
* "idade superior a 55 / 50 / 65 anos" is strict (`>`). "há, pelo menos, cinco anos" is `≥ 5`.
* DL 73/1990 art. 24 n.º 13 / art. 31 n.º 15: the weekly schedule after `k` yearly reductions is `max 35 (42 - k)`.
* DL 73/1990 art. 11 n.º 3: the 25 % supplement is exact (`scaled`, units of 10⁻⁵ cent); no rounding is stated.
* DL 103/2017 art. 10 n.º 11: the factor is the September CPI variation capped above at 2 % and not floored, so a
  negative CPI lowers the support (`negative_cpi_lowers_support`); rounding "ao euro" is half-up.
  Years are numbered from 1; the update applies from year 2 (concurso) or year 1 (renewal, n.º 10).
* DL 103/2017 art. 10 n.º 4: «desde que não lhes tenha sido aplicada a sanção … c)» is read without time limit
  (ever), unlike the 5-year ceiling of art. 23 n.º 2 on new candidatures.
* DL 103/2017 art. 13 n.º 5: «exceto no caso dos apoios previstos na alínea a) do n.º 2 do artigo 11.º» lifts the
  5 000 € cap for those supports; n.º 3 (sustentado always by concurso) prevails over n.º 5.
* DL 103/2017 art. 23 n.º 2: the bar lasts while the non-compliance persists and at most five years from its start.
* DL 27-C/2000 art. 3 n.º 1: charges compared as `100 * charges ≤ IAS` (IAS is a parameter).
* DL 27-C/2000 art. 4 n.º 5 a): `mayRefuse` takes it alone, with only the exceptions that it names.
  The other reading is in Findings.
* DL 107/2017 art. 17: the documents "remetidos … nos termos do artigo 19.º" are the art. 19 a) information.

## Findings
* `closure_notice_applicant_refusable`, `foreign_account_applicant_refusable`,
  `closure_refusal_not_offence` (depend on the reading): DL 27-C/2000 art. 4 n.º 1 opens the account
  to whoever is not the holder of another «conta de depósito à ordem, junto de uma instituição de
  crédito estabelecida em território nacional», «ou no caso de o interessado declarar que foi
  notificado de que a sua conta de pagamento irá ser encerrada». N.º 5 a) lets the bank refuse if
  «o interessado for titular de uma ou mais contas de depósito à ordem em instituição de crédito,
  salvo nos casos previstos nos n.os 3 e 4 do artigo 4.º-B». If n.º 5 a) is taken alone, an
  applicant who still holds the account being closed (when it is a «conta de depósito à ordem», the
  usual case), or who holds an account only abroad, meets n.º 1 and may still be refused, and the
  refusal is not the offence of art. 7-D n.º 2 d). If n.º 5 a) is read together with n.º 1, which
  gives the right, it covers only the holders of accounts that n.º 1 excludes. Refusing these two
  applicants is then that offence, and the defect disappears. No paragraph carries the exceptions of
  n.º 1 over to n.º 5.

## Notes (not findings)
* DL 73/1990 art. 24 n.º 9 and art. 31 n.º 11 refer to overtime «prestadas nos termos do n.º 6 / n.º 8», the paragraph
  that suspends the dispensation: read as overtime performed while the dispensation is suspended, which is coherent.
* Clínica geral doctors on 35 h owe at most 6 h of overtime (art. 24 n.º 5), hospital doctors 12 h whatever their
  schedule (art. 31 n.º 6) (`hospital_35h_owes_more_overtime`): different careers, not a conflict.
* 42 h with the 25 % supplement pays more per hour than 35 h on the same base (`dedicacao_hourly_pay_higher`).
* DL 27-C/2000 art. 7-D: the graves frame is exactly twice the leves frame; art. 5-A n.º 4 cites «Lei n.º 144/2015,
  de 8 de outubro» while n.º 2 says «8 de setembro» (a date slip that changes nothing).
* DL 107/2017: the receiving PSP's 5-business-day deadline always ends before the switch date
  (`receiver_ready_before_switch`); the whole chain takes at most 12 business days from the authorisation.
* Lei 32/2012 art. 9 gives 2012-09-13.

## Left out
DL 73/1990 art. 9 n.ºs 2, 6 and art. 24/31 n.ºs 14/16 (references to general law), art. 31 n.º 12; DL 103/2017
art. 8 content of the declaration, art. 10 n.º 7 funding tiers (fixed in each notice), art. 16 n.ºs 1–3 (contract
content); DL 27-C/2000 art. 4 n.ºs 4, 7–8 (information duties, only as offences), art. 5 n.ºs 5–6, art. 7-D
n.ºs 3–4; DL 107/2017 art. 4 n.º 3 (criteria), art. 20 n.ºs 2–3.
Regimento AR 1/2020 art. 3 is triaged (spent deadline).
-/

namespace Law.Acts.Varios.P1792

open Law

/-! ## DL 73/1990 — medical careers -/

inductive WorkRegime | tempoCompleto | dedicacaoExclusiva
  deriving DecidableEq, Repr

inductive MedCareer | clinicaGeral | hospitalar | saudePublica
  deriving DecidableEq, Repr

/-- Source: DL 73/1990 [decreto] art. 9 n.º 3 (vigor 2011-08-02). Normal weekly hours: 35 full time, 42 exclusive dedication. -/
def weeklyHours : WorkRegime → Nat
  | .tempoCompleto => 35
  | .dedicacaoExclusiva => 42

/-- Source: DL 73/1990 [decreto] art. 9 n.ºs 1, 3 (vigor 2011-08-02). Exclusive dedication only in the clínica geral and hospitalar careers. -/
def regimeAvailable (c : MedCareer) : WorkRegime → Bool
  | .tempoCompleto => true
  | .dedicacaoExclusiva => c == .clinicaGeral || c == .hospitalar

/-- Remuneration sources listed in art. 9 n.º 7, plus any other professional activity. -/
inductive Remuneration
  | direitosAutor | conferencias | docenciaAutorizada | privadaNasInstalacoes
  | orgaoConsultivo (priorConsent onlyAttendanceFees : Bool)
  | estudoMinisterial
  | contratoInstitucional (institutionResponsible fundedByContract : Bool)
  | ajudasCusto | despesasDeslocacao
  | otherProfessional
  deriving DecidableEq, Repr

/-- Source: DL 73/1990 [decreto] art. 9 n.ºs 4, 7 (vigor 2011-08-02). Whether receiving the remuneration breaks the renunciation of a doctor in exclusive dedication. -/
def breaksRenunciation : Remuneration → Bool
  | .orgaoConsultivo consent fees => !(consent && fees)
  | .contratoInstitucional resp funded => !(resp && funded)
  | .otherProfessional => true
  | _ => false

/-- Source: DL 73/1990 [decreto] art. 11 n.º 3 (vigor 2011-08-02). Supplement of 25 % of base monthly pay for a 42-hour week, exact (10⁻⁵ cent). -/
def supplement42 (hours : Nat) (base : Cents) : Int :=
  if hours = 42 then scaled base 25000 else 0

/-- Source: DL 73/1990 [decreto] art. 11 n.ºs 3, 4 (vigor 2011-08-02). Monthly pay (10⁻⁵ cent); holiday and Christmas subsidies equal it. -/
def monthlyPay (hours : Nat) (base : Cents) : Int := scaled base 100000 + supplement42 hours base

/-- Source: DL 73/1990 [decreto] art. 11 n.º 4 (vigor 2011-08-02). Each of the holiday and Christmas subsidies equals the monthly pay. -/
def subsidy (hours : Nat) (base : Cents) : Int := monthlyPay hours base

theorem dedicacao_hourly_pay_higher (base : Cents) (h : 0 < base) :
    monthlyPay 35 base * 42 < monthlyPay 42 base * 35 := by
  unfold Cents at h; simp [monthlyPay, supplement42, scaled]; omega

/-- Source: DL 73/1990 [decreto] art. 24 n.ºs 5, 6 (vigor 2009-08-09). Weekly overtime a clínica geral doctor must provide when needed: 12 h (42 h week), 6 h (35 h week) unless dispensed and the dispensation not suspended. -/
def gpOvertimeCeiling (hours : Nat) (dispensed suspended : Bool) : Nat :=
  if hours = 42 then 12 else if dispensed && !suspended then 0 else 6

/-- Source: DL 73/1990 [decreto] art. 24 n.º 5 (vigor 2009-08-09). Only 35-hour doctors may ask for the dispensation, for at least one year. -/
def gpDispensationPossible (hours : Nat) (requested : Bool) (periodYears : Nat) : Bool :=
  hours == 35 && requested && 1 ≤ periodYears

/-- Source: DL 73/1990 [decreto] art. 24 n.º 7 (vigor 2009-08-09). Who may agree to overtime elsewhere in the urgência network (with authorisation and ARS homologation). -/
def gpMayAgreeOvertimeElsewhere (hours : Nat) (dispensed exceptionalShortage authorised homologated : Bool) : Bool :=
  exceptionalShortage && (hours == 42 || !dispensed) && authorised && homologated

/-- Source: DL 73/1990 [decreto] art. 24 n.º 9 (vigor 2009-08-09). A dispensed doctor may not be contracted in the SNS beyond normal hours or overtime done under n.º 6. -/
def gpMayBeContractedExtra (dispensed : Bool) (withinNormalOrSuspensionOvertime : Bool) : Bool :=
  !dispensed || withinNormalOrSuspensionOvertime

/-- Source: DL 73/1990 [decreto] art. 24 n.º 11 (vigor 2009-08-09). Dispensation from urgência / atendimento permanente on request: director or chief, or older than 55. -/
def gpUrgencyDispensation (age : Nat) (directorOrChief requested : Bool) : Bool :=
  requested && (directorOrChief || age > 55)

/-- Source: DL 73/1990 [decreto] art. 24 n.º 12 (vigor 2009-08-09). Dispensation from night urgência on request: older than 50. -/
def gpNightDispensation (age : Nat) (requested : Bool) : Bool := requested && age > 50

/-- Source: DL 73/1990 [decreto] art. 24 n.º 13 (vigor 2009-08-09). Eligibility for the yearly 1-hour reduction: older than 55, exclusive dedication for at least 5 years, 42-hour week, on request. -/
def reductionEligible (age yearsDE hours : Nat) (requested : Bool) : Bool :=
  requested && age > 55 && 5 ≤ yearsDE && hours == 42

/-- Source: DL 73/1990 [decreto] art. 24 n.º 13 (vigor 2009-08-09). Weekly schedule after `k` yearly reductions of one hour, down to 35 h. -/
def reducedSchedule (k : Nat) : Nat := max 35 (42 - k)

theorem reducedSchedule_floor (k : Nat) : 35 ≤ reducedSchedule k := by
  unfold reducedSchedule; omega

theorem reducedSchedule_reaches_35 (k : Nat) (h : 7 ≤ k) : reducedSchedule k = 35 := by
  unfold reducedSchedule; omega

theorem gp_age55_no_dispensation : gpUrgencyDispensation 55 false true = false := by decide

/-- Source: DL 73/1990 [decreto] art. 31 n.º 5 (vigor 2009-08-09). Weekly normal urgência hours (≤ 12) and their conversion into prevenção (24 h for 12 h) with the doctor's agreement. -/
def urgencyNormalAsPrevencao (urgencyHours : Nat) (doctorAgrees serviceConvenience : Bool) : Option Nat :=
  if urgencyHours ≤ 12 && doctorAgrees && serviceConvenience then some (2 * urgencyHours) else none

/-- Source: DL 73/1990 [decreto] art. 31 n.ºs 6, 7, 8 (vigor 2009-08-09). Weekly urgência overtime a hospital doctor must provide: 12 h, unless a 35 h doctor is dispensed and the dispensation is neither deferred nor suspended. -/
def hospitalOvertimeCeiling (hours : Nat) (dispensed deferred suspended : Bool) : Nat :=
  if hours = 35 && dispensed && !deferred && !suspended then 0 else 12

/-- Source: DL 73/1990 [decreto] art. 31 n.º 7 (vigor 2009-08-09). Deferral of the dispensation: it compromises care, presence cannot be replaced by prevenção, and that is the doctor's preference. -/
def hospitalDeferral (compromisesCare notReplaceableByPrevencao : Bool) : Bool :=
  compromisesCare && notReplaceableByPrevencao

/-- Source: DL 73/1990 [decreto] art. 31 n.ºs 9, 11 (vigor 2009-08-09). Who may agree to overtime in the urgência network; a dispensed doctor may not be contracted beyond normal hours or overtime under n.º 8. -/
def hospitalMayAgreeOvertimeElsewhere (hours : Nat) (dispensed authorised : Bool) : Bool :=
  (hours == 42 || !dispensed) && authorised

/-- Source: DL 73/1990 [decreto] art. 31 n.ºs 13, 14 (vigor 2009-08-09). Dispensations on request: urgência (director/chief or > 55), night urgência (> 50). -/
def hospitalDispensations (age : Nat) (directorOrChief requested : Bool) : Bool × Bool :=
  (requested && (directorOrChief || age > 55), requested && age > 50)

/-- Source: DL 73/1990 [decreto] art. 31 n.º 15 (vigor 2009-08-09). Same 1 h per year reduction as art. 24 n.º 13. -/
def hospitalReductionEligible (age yearsDE hours : Nat) (requested : Bool) : Bool :=
  reductionEligible age yearsDE hours requested

theorem hospital_35h_owes_more_overtime :
    gpOvertimeCeiling 35 false false < hospitalOvertimeCeiling 35 false false false := by decide

/-! ## Lei 32/2012 -/

/-- Source: Lei 32/2012 [decreto] art. 1 c) (vigor 1900-01-01). Rehabilitation regime for buildings (inside or outside ARU) concluded at least 30 years ago where an intervention is justified. -/
def rehabScope (completion today : Date) (interventionJustified : Bool) : Bool :=
  decide ((⟨completion.y + 30, completion.m, completion.d⟩ : Date) ≤ today) && interventionJustified

/-- Publication date of Lei 32/2012 (DR n.º 157/2012, Série I de 2012-08-14). -/
def lei32Publication : Date := ⟨2012, 8, 14⟩

/-- Source: Lei 32/2012 [decreto] art. 9 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei32EntryIntoForce : Date := lei32Publication.addDays 30

example : lei32EntryIntoForce = ⟨2012, 9, 13⟩ := by decide +kernel

/-! ## DL 103/2017 — DGARTES funding -/

/-- Source: DL 103/2017 [corpo] art. 8 n.º 1 (vigor 2026-08-13). Last day for publishing the annual declaration: 10 days after the State Budget law enters into force. -/
def declarationDeadline (oeEntry : Date) : Date := oeEntry.addDays 10

inductive SustModality | bienal | quadrienal
  deriving DecidableEq, Repr

structure Applicant where
  isArt2n1aEntity : Bool      -- pessoa coletiva of art. 2 n.º 1 a)
  yearsActivity : Nat         -- years of continued professional activity
  sustainedInLast6Years : Bool
  everSanctionC : Bool        -- resolution of contract (art. 23 n.º 1 c))
  underSanctionA : Bool       -- suspension of payments in course (art. 23 n.º 1 a))

/-- Source: DL 103/2017 [corpo] art. 10 n.ºs 1, 3, 4 (vigor 2026-08-13). Eligibility for the sustained-support modalities. -/
def sustainedEligible (a : Applicant) : SustModality → Bool
  | .bienal => a.isArt2n1aEntity && 4 ≤ a.yearsActivity
  | .quadrienal => a.isArt2n1aEntity && 6 ≤ a.yearsActivity && a.sustainedInLast6Years &&
      !a.everSanctionC && !a.underSanctionA

theorem quadrienal_implies_bienal (a : Applicant) :
    sustainedEligible a .quadrienal = true → sustainedEligible a .bienal = true := by
  cases a with
  | mk e y s c u => cases e <;> simp [sustainedEligible] <;> intros <;> omega

/-- Source: DL 103/2017 [corpo] art. 10 n.º 8 (vigor 2026-08-13). Renewal of a quadrennial concurso award for 4 more years on a positive overall evaluation. -/
def renewable (quadrennialByConcurso contractInForce positiveEvaluation : Bool) : Bool :=
  quadrennialByConcurso && contractInForce && positiveEvaluation

/-- Source: DL 103/2017 [corpo] art. 10 n.º 10 (vigor 2026-08-13). Year `k` (from 1) of a quadrennial award is updated from year 2 (concurso) or year 1 (renewal). -/
def updateApplies (renewal : Bool) (k : Nat) : Bool := if renewal then 1 ≤ k else 2 ≤ k

/-- Source: DL 103/2017 [corpo] art. 10 n.º 11 (vigor 2026-08-13). Update factor: September CPI variation (milli-percent), capped at 2 %. -/
def updateFactor (cpi : Rate) : Rate := min cpi 2000

/-- Source: DL 103/2017 [corpo] art. 10 n.ºs 9, 11 (vigor 2026-08-13). Updated amount, rounded (half up) to the euro, in cents. -/
def updatedAmount (prev : Cents) (cpi : Rate) : Cents :=
  (prev * (100000 + updateFactor cpi) + 5000000) / 10000000 * 100

theorem updateFactor_le (cpi : Rate) : updateFactor cpi ≤ 2000 := by
  unfold updateFactor Rate at *; omega

/-- A deflationary September lowers the support: no floor in the text. -/
theorem negative_cpi_lowers_support : updatedAmount 10000000 (-1000) < 10000000 := by decide

example : updatedAmount 10000000 5000 = 10200000 := by decide

inductive ProjectModality | standard | complementApproved | complementReducedShare
  deriving DecidableEq, Repr

/-- Source: DL 103/2017 [corpo] art. 11 n.ºs 1-3 (vigor 2021-06-12). Implementation period allowed: up to 18 months, except the complementary modalities of n.º 2. -/
def projectDurationOk : ProjectModality → Nat → Bool
  | .standard, months => months ≤ 18
  | _, _ => true

inductive Procedure | concurso | concursoLimitado | simplificado | acordoInternacional
  deriving DecidableEq, Repr

/-- Source: DL 103/2017 [corpo] art. 13 n.ºs 1-5 (vigor 2026-08-13). Whether a procedure may be used for a support of `amount` cents. -/
def procedureAllowed (p : Procedure) (sustained art11n2a duly_justified invited : Bool) (amount : Cents) : Bool :=
  if sustained then p == .concurso
  else match p with
    | .concurso => true
    | .concursoLimitado => duly_justified && invited
    | .simplificado => art11n2a || decide (amount ≤ 500000)
    | .acordoInternacional => true

theorem sustained_only_concurso (p : Procedure) (b c d : Bool) (x : Cents) :
    procedureAllowed p true b c d x = true → p = .concurso := by
  cases p <;> simp [procedureAllowed]

/-- Source: DL 103/2017 [corpo] art. 16 n.º 4 (vigor 2026-08-13). The procedure lapses for the beneficiary that has not signed within 15 business days of sending, save force majeure. -/
def contractLapses (sentBD : Nat) (signedBD : Option Nat) (forceMajeure : Bool) : Bool :=
  !forceMajeure && match signedBD with
    | some s => decide (sentBD + 15 < s)
    | none => true

inductive Sanction | suspensaoPagamentos | resolucao (withRepayment : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 103/2017 [corpo] art. 23 n.º 2 (vigor 2021-06-12). Barred from new candidatures on `d`: report not delivered or contract resolved, non-compliance subsisting, and less than five years from `start`. -/
def candidatureBarred (reportMissingOrResolved subsists : Bool) (start d : Date) : Bool :=
  reportMissingOrResolved && subsists && decide (d < (⟨start.y + 5, start.m, start.d⟩ : Date))

/-- The art. 23 bar lapses after 5 years, but art. 10 n.º 4 still excludes a resolved entity from the quadrennial modality. -/
theorem resolution_bar_vs_quadrienal (a : Applicant) (h : a.everSanctionC = true) (start d : Date)
    (hd : ¬ d < (⟨start.y + 5, start.m, start.d⟩ : Date)) :
    candidatureBarred true true start d = false ∧ sustainedEligible a .quadrienal = false := by
  simp [candidatureBarred, sustainedEligible, h, hd]

/-! ## DL 27-C/2000 — serviços mínimos bancários -/

/-- Source: DL 27-C/2000 [decreto] art. 3 n.º 1 (vigor 2023-08-27). Annual charges within the cap of 1 % of the IAS. -/
def chargesWithinCap (ias annualCharges : Cents) : Bool := decide (100 * annualCharges ≤ ias)

inductive Transfer
  | intrabank | atm
  | interbankHomebanking (countThisYear : Nat)   -- position in the calendar year (1-based)
  | thirdPartyApp (countThisMonth : Nat) (amount : Cents)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 27-C/2000 [decreto] art. 3 n.º 2 (vigor 2023-08-27). Transfers covered by the capped charge. -/
def transferIncluded : Transfer → Bool
  | .intrabank | .atm => true
  | .interbankHomebanking k => k ≤ 48
  | .thirdPartyApp k amt => k ≤ 5 && decide (amt ≤ 3000)
  | .other => false

/-- Source: DL 27-C/2000 [decreto] art. 3 n.º 3 (vigor 2023-08-27). The holder pays the replacement of the debit card requested before 18 months, unless its validity is shorter or the reason is the bank's. -/
def cardReplacementCharged (requestedByHolder : Bool) (monthsSinceIssue validityMonths : Nat) (bankFault : Bool) : Bool :=
  requestedByHolder && monthsSinceIssue < 18 && !(validityMonths < 18) && !bankFault

structure SmbApplicant where
  holdsDepositAccountPT : Bool       -- another current account at a credit institution established in Portugal
  holdsDepositAccountAbroad : Bool   -- another current account at a credit institution elsewhere
  closureNotified : Bool             -- declares notice that its payment account will be closed
  coHolderOver65OrDependent : Bool   -- art. 4-B n.ºs 3-4 case
  refusesDeclaration : Bool

/-- Source: DL 27-C/2000 [decreto] art. 4 n.º 1 (vigor 2021-01-01). Access condition for opening a minimum-services account. -/
def accessCondition (a : SmbApplicant) : Bool :=
  !a.holdsDepositAccountPT || a.coHolderOver65OrDependent || a.closureNotified

/-- Source: DL 27-C/2000 [decreto] art. 4 n.º 5 (vigor 2021-01-01). Closed list of grounds on which the bank may refuse (besides other legal grounds). -/
def mayRefuse (a : SmbApplicant) : Bool :=
  ((a.holdsDepositAccountPT || a.holdsDepositAccountAbroad) && !a.coHolderOver65OrDependent) || a.refusesDeclaration

/-- Source: DL 27-C/2000 [decreto] art. 4 n.º 3 (vigor 2021-01-01). Open or refuse at the latest 10 business days after the complete request. -/
def decisionInTime (requestBD decisionBD : Nat) : Bool := decide (decisionBD ≤ requestBD + 10)

/-- Source: DL 27-C/2000 [decreto] art. 4-B n.º 5 (vigor 2018-05-09). Dependent of third parties: permanent invalidity of at least 60 %. -/
def dependent (invalidityPct : Nat) : Bool := 60 ≤ invalidityPct

/-- Source: DL 27-C/2000 [decreto] art. 4-B n.ºs 3, 4 (vigor 2018-05-09). A holder of another account may access through co-holding with someone over 65 or dependent. -/
def coHoldingException (coHolderAge coHolderInvalidityPct : Nat) : Bool :=
  coHolderAge > 65 || dependent coHolderInvalidityPct

/-- Source: DL 27-C/2000 [decreto] art. 4-B n.º 2 (vigor 2018-05-09). Co-holding may be refused if any requesting co-holder fails art. 4 (unless the n.º 3 exception covers them). -/
def coHoldingMayRefuse (coHoldersMeetArt4 : List Bool) (exception : Bool) : Bool :=
  !exception && coHoldersMeetArt4.any (· == false)

/-- Finding (depends on the reading): with n.º 5 a) taken alone, an applicant notified of closure
who still holds that account meets n.º 1 and may be refused. There is no defect if n.º 5 a) is read
together with n.º 1. -/
theorem closure_notice_applicant_refusable :
    let a : SmbApplicant := ⟨true, false, true, false, false⟩
    accessCondition a = true ∧ mayRefuse a = true := by decide

/-- Finding (depends on the reading): with n.º 5 a) taken alone, an applicant holding a current
account only abroad meets n.º 1 and may be refused. There is no defect if n.º 5 a) is read together
with n.º 1. -/
theorem foreign_account_applicant_refusable :
    let a : SmbApplicant := ⟨false, true, false, false, false⟩
    accessCondition a = true ∧ mayRefuse a = true := by decide

inductive ResolutionGround | illegalUse | inactivity | falseInfo | notEUResident | otherAccount
  deriving DecidableEq, Repr

/-- Source: DL 27-C/2000 [decreto] art. 5 n.º 1 (vigor 2018-05-09). Ground available: inactivity needs 24 consecutive months; other account / non-residence subject to the exceptions. -/
def groundAvailable (g : ResolutionGround) (monthsInactive : Nat) (homelessOrAsylum coHoldingExc : Bool) : Bool :=
  match g with
  | .inactivity => 24 ≤ monthsInactive
  | .notEUResident => !homelessOrAsylum
  | .otherAccount => !coHoldingExc
  | _ => true

/-- Source: DL 27-C/2000 [decreto] art. 5 n.ºs 2, 3 (vigor 2018-05-09). Date the resolution takes effect: immediately (a, c) or 60 days after the communication (b, d, e). -/
def resolutionEffect (g : ResolutionGround) (communication : Date) : Date :=
  match g with
  | .illegalUse | .falseInfo => communication
  | _ => communication.addDays 60

/-- Source: DL 27-C/2000 [decreto] art. 5 n.º 4 (vigor 2018-05-09). Difference the bank may claim (usual charges minus capped charges), except for inactivity. -/
def feeDifferenceClaim (g : ResolutionGround) (usualCharges paidCharges : Cents) : Cents :=
  if g == .inactivity then 0 else max 0 (usualCharges - paidCharges)

/-- Source: DL 27-C/2000 [decreto] art. 5-A n.ºs 1, 2, 4 (vigor 2018-01-01). ADR compliance: disputes up to the first-instance alçada, at least two entities, Banco de Portugal informed within 15 days of adhesion. -/
def adrCompliant (entities : Nat) (adhesion informed : Date) : Bool :=
  2 ≤ entities && decide (informed ≤ adhesion.addDays 15)

/-- Source: DL 27-C/2000 [decreto] art. 5-A n.º 1 (vigor 2018-01-01). Dispute covered by the ADR duty. -/
def adrCovered (disputeValue alcada : Cents) : Bool := decide (disputeValue ≤ alcada)

inductive OffenceClass | leve | grave
  deriving DecidableEq, Repr

/-- Source: DL 27-C/2000 [decreto] art. 7-D n.ºs 1, 2 (vigor 2021-07-01). Coima frame (cents): leves 100–10 000 €, graves 200–20 000 €. -/
def coimaFrame : OffenceClass → Cents × Cents
  | .leve => (10000, 1000000)
  | .grave => (20000, 2000000)

/-- Source: DL 27-C/2000 [decreto] art. 7-D n.º 2 a) (vigor 2021-07-01). Charging above the art. 3 cap is a grave offence. -/
def overchargeOffence (ias annualCharges : Cents) : Option OffenceClass :=
  if chargesWithinCap ias annualCharges then none else some .grave

/-- Source: DL 27-C/2000 [decreto] art. 7-D n.º 2 b), d) (vigor 2021-07-01). Refusal outside art. 4 n.º 5, or late decision, is a grave offence. -/
def refusalOffence (a : SmbApplicant) (refused : Bool) (requestBD decisionBD : Nat) : Option OffenceClass :=
  if (refused && !mayRefuse a) || !decisionInTime requestBD decisionBD then some .grave else none

/-- Source: DL 27-C/2000 [decreto] art. 7-D n.º 5 (vigor 2021-07-01). Destination of the coima: 60 % State, 40 % Fundo de Garantia de Depósitos (exact, 10⁻⁵ cent). -/
def coimaSplit (c : Cents) : Int × Int := (scaled c 60000, scaled c 40000)

theorem coimaSplit_total (c : Cents) : (coimaSplit c).1 + (coimaSplit c).2 = scaled c 100000 := by
  simp [coimaSplit, scaled]; omega

theorem grave_frame_double_leve :
    (coimaFrame .grave).1 = 2 * (coimaFrame .leve).1 ∧ (coimaFrame .grave).2 = 2 * (coimaFrame .leve).2 := by decide

/-- Finding (depends on the reading): with art. 4 n.º 5 a) taken alone, refusing the applicant
notified of closure is not the offence of art. 7-D n.º 2 d). Read together with n.º 1, it is. -/
theorem closure_refusal_not_offence :
    refusalOffence ⟨true, false, true, false, false⟩ true 0 10 = none := by decide

/-! ## DL 107/2017 — switching of payment accounts -/

/-- Source: DL 107/2017 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The list of most representative services has between 10 and 20 services and is reviewed every four years. -/
def serviceListOk (n : Nat) : Bool := 10 ≤ n && n ≤ 20

/-- Source: DL 107/2017 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Year of the next review. -/
def nextReviewYear (lastReview : Nat) : Nat := lastReview + 4

/-- Source: DL 107/2017 [decreto] art. 17 n.ºs 3, 4 (vigor 1900-01-01). Business day from which orders and debits run on the new account: the date chosen, but not before the sixth business day after receipt of the documents. -/
def switchDate (docsReceivedBD : Nat) (requested : Option Nat) : Nat :=
  match requested with
  | none => docsReceivedBD + 6
  | some d => if d < docsReceivedBD + 6 then docsReceivedBD + 6 else d

theorem switchDate_ge (r : Nat) (q : Option Nat) : r + 6 ≤ switchDate r q := by
  cases q <;> simp [switchDate] <;> split <;> omega

/-- Source: DL 107/2017 [decreto] art. 18 (vigor 1900-01-01). Last business day for the receiving PSP to send its request (2 business days after the authorisation); only tasks in the authorisation; history covers 13 months. -/
def receiverRequestDeadline (authorisationBD : Nat) : Nat := authorisationBD + 2

/-- Source: DL 107/2017 [decreto] art. 18 b) (vigor 1900-01-01). Months of recurring-transfer and direct-debit history to transmit. -/
def historyMonths : Nat := 13

/-- Source: DL 107/2017 [decreto] art. 19 a), d) (vigor 1900-01-01). Last business day for the transmitting PSP to send the information (5 business days after the request); the balance moves on the switch date. -/
def transmitterInfoDeadline (requestBD : Nat) : Nat := requestBD + 5

/-- Source: DL 107/2017 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Last business day for the receiving PSP to set up orders and debits and inform payers and payees (5 business days after the information). -/
def receiverTasksDeadline (infoReceivedBD : Nat) : Nat := infoReceivedBD + 5

theorem receiver_ready_before_switch (r : Nat) (q : Option Nat) :
    receiverTasksDeadline r < switchDate r q := by
  have := switchDate_ge r q; unfold receiverTasksDeadline; omega

theorem chain_at_most_12 (a : Nat) :
    receiverTasksDeadline (transmitterInfoDeadline (receiverRequestDeadline a)) = a + 12 := by
  simp [receiverTasksDeadline, transmitterInfoDeadline, receiverRequestDeadline]

end Law.Acts.Varios.P1792
