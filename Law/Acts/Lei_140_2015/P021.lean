import Law.Common
import Law.Profissoes.Ordens
import Law.Prazos.Counting

/-!
# Lei 140/2015 [anexo] (Estatuto da Ordem dos Revisores Oficiais de Contas), arts. 145-186 (batch 021)

## Articles formalized
* 145 (liquidator of a SROC): 30-day duty to convene the partners after the liquidation ends; the court decides
  when the assembly cannot deliberate or does not approve the accounts.
* 148 (general inscription requirements): the five cumulative conditions of n.º 1; the look-back windows of the
  circumstances to be weighed for idoneidade (n.º 2: 10 / 10 / 5 years, unlimited for d)-g); n.º 3: 5 years).
* 154, 160 (regulations of exam/inscription and of the stage): effect only after homologation, tacit after 90 days.
* 156 (patrono of the stage): ROC or SROC, inscribed for more than five years.
* 161 (request for inscription): three years from the successful stage; mandatory documents.
* 162 (verification): 30 days, suspended while the request is incomplete.
* 165 (compulsory suspension): the four grounds; 10 years for ground d).
* 169 (lifting of suspension): documents waivable under one year; prior inquiry; technical assessment over 5 years.
* 170 (re-inscription after cancellation): voluntary cancellation (dispensing exam and stage), compulsory
  cancellation under 168.º a) after five years, 30-day report, technical assessment, three-year bar after refusal.
* 173 (register updates): 30-day notice, signature and language conditions.
* 174 (third-country auditors): which issuers' auditors are subject to the public register (EUR 50 000 before
  31-12-2010 / EUR 100 000 debt-only exemption); CMVM dispensation for equivalent supervision.
* 182 (aptitude test): attendance of at least 80 % of each module; dispensation after 10 years of related practice.
* 183 (EU auditors, establishment / free provision): documents, three-month freshness, establishment condition.
* 185 (EU audit entities): key partner is a ROC and a registration certificate under three months old.
* 186 (communications to companies): 30 days from the decision becoming final.

## Modelling choices and readings
* Judgment facts (idoneidade, "qualificação profissional adequada", "motivo justificado", "decisão fundamentada")
  are `Bool` inputs. Multi-year periods are counted in whole months (ℕ), with the exception below,
  30/90-day periods in days (ℕ) from the trigger; how days are counted (CPA business days or
  calendar days) is left to the caller.
* 148 n.ºs 2-3 list circumstances to be *weighed*; they are not disqualifications. `n2Circumstances` and
  `n3Circumstances` only say which listed facts fall inside their windows ("nos últimos 10 anos" read as
  `< 120` months).
* "há mais de cinco anos" (156 n.º 1), "há menos de um ano" (169 n.º 1) and "por período superior a
  cinco anos" (169 n.º 4, 170 n.º 5) are counted from the day the inscription, the suspension or the
  cancellation began, from date to date (DL 47344/1966 [anexo] art. 279 c)): more than N years from
  the day after the one on which they end, less than N before that day.
* 154/160: "considera-se dada se não houver decisão em contrário nos 90 dias seguintes ao da sua receção" is read
  as: tacit homologation once more than 90 days have run since receipt with no refusal.
* 156 n.º 1: whether "inscrito há mais de cinco anos" binds the SROC, its appointed partner, or both, is a flag
  (`PatronoReading`); `patrono_readings_differ` gives the cases where the readings disagree.
* 169 n.º 1: "suspensa há menos de um ano" counts the whole suspension, including a compulsory phase that n.º 2
  turns into a voluntary one.
* 170: the cancellation grounds are those of art. 168.º (a) loss of the condition of 148.º n.º 1 b); b) idoneidade;
  c) expulsion; d) CMVM). Re-inscription after expulsion is governed by art. 111.º (read in the DB: 5 years,
  n.º 4 always a technical assessment), whose 5 years are imported from `Law.Profissoes.Ordens`.

## Findings
* `compulsory_a_never_assessed`: depends on the reading. Art. 170 n.º 5 requires «uma avaliação dos
  conhecimentos técnicos indispensáveis ao exercício da profissão» only «Nos casos de cancelamento
  voluntário de inscrição por período superior a cinco anos». A ROC cancelled compulsorily under
  art. 168 a) can only return after five years, and must meet «os requisitos gerais estabelecidos no
  artigo 148.º» (n.º 2), which include the admission exam and the training period (art. 148 n.º 1
  d), e)).
  - the exam and the training done before the first registration are enough: that ROC returns with
    no new assessment, unlike the one who left voluntarily for more than five years, the one who
    returns after expulsion (111.º n.º 4) or after a suspension over five years (169.º n.º 4);
  - n.º 1 waives d) and e) only after a voluntary cancellation, so here they have to be done again,
    and the inquiry of n.º 3 checks it: the knowledge is assessed. No defect.

## Left out
Representation of the company in liquidation (145 n.ºs 1-3), the CMVM regulatory power (148 n.º 4), the
approval procedure of the regulations, the tasks of the comissão de estágio (156 n.º 2), the content of the register
(162 n.ºs 1, 4), and who keeps the third-country register (174 n.ºs 2, 4, 6).
-/

namespace Law.Acts.Lei_140_2015.P021

open Law
open Law.Prazos (addMonths)

/-- A longer period ends on a later day. -/
theorem addMonths_lt (t : Date) {a b : Nat} (h : a < b) : addMonths t a < addMonths t b := by
  have dim : ∀ y m, min t.d (Date.daysInMonth y m) ≤ 31 := by
    intro y m
    unfold Date.daysInMonth
    (repeat' split) <;> omega
  show Date.key _ < Date.key _
  simp only [addMonths, Date.key]
  have h1 := dim (t.y + (t.m - 1 + a) / 12) ((t.m - 1 + a) % 12 + 1)
  generalize min t.d (Date.daysInMonth _ _) = x at h1 ⊢
  generalize min t.d (Date.daysInMonth _ _) = z
  omega

/-! ## Article 145 -/

/-- Outcome of the final assembly of the partners of a SROC in liquidation. -/
inductive FinalAccounts | approved | courtDecides
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 145 n.º 4 (vigor 1900-01-01). The liquidator must convene the partners
within 30 days after the end of the liquidation: `daysAfterEnd` is the day of convocation. -/
def liquidatorConvenedInTime (daysAfterEnd : Nat) : Bool := daysAfterEnd ≤ 30

/-- Source: Lei 140/2015 [anexo] art. 145 n.º 5 (vigor 1900-01-01). The assembly decides as for the annual
accounts; if it cannot deliberate or does not approve the liquidator's accounts, the court decides (on request of
the Ordem or of any interested party). -/
def finalAccounts (canDeliberate approves : Bool) : FinalAccounts :=
  if canDeliberate && approves then .approved else .courtDecides

/-! ## Article 148 -/

/-- Academic degree of the applicant (148.º n.º 1 c)). -/
inductive Degree
  | none | licenciado | mestre | doutor
  | foreignDeclaredEquivalent | foreignRecognised | foreignOther
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 148 n.º 1 c) (vigor 2022-01-30). Degree requirement: licenciado, mestre
or doutor, or a foreign higher degree declared equivalent or recognised as producing the same effects. -/
def degreeOk : Degree → Bool
  | .licenciado | .mestre | .doutor | .foreignDeclaredEquivalent | .foreignRecognised => true
  | .none | .foreignOther => false

structure Applicant where
  /-- 148.º n.º 1 a): judgment of idoneidade and of adequate professional qualification. -/
  idoneoQualified : Bool
  civilPoliticalRights : Bool
  degree : Degree
  passedExam : Bool
  passedStage : Bool

/-- Source: Lei 140/2015 [anexo] art. 148 n.º 1 (vigor 2022-01-30). The general requirements are cumulative;
`dispenseExamStage` implements the dispensation of d) and e) granted by 170.º n.º 1. -/
def meetsGeneral (a : Applicant) (dispenseExamStage : Bool := false) : Bool :=
  a.idoneoQualified && a.civilPoliticalRights && degreeOk a.degree &&
    (dispenseExamStage || (a.passedExam && a.passedStage))

/-- Facts relevant to 148.º n.º 2. Times are months elapsed since the event (`none` = no such event). -/
structure Record where
  listedCrimeConviction : Option Nat
  listedOffenceConviction : Option Nat
  ethicsViolation : Option Nat
  disciplinaryRecord : Bool
  licenceRefusedOrRevoked : Bool
  judicialRemovalFromBoard : Bool
  nonCooperation : Bool

/-- An optional event lies within the last `w` months. -/
def within (w : Nat) : Option Nat → Bool
  | some m => m < w
  | none => false

/-- Source: Lei 140/2015 [anexo] art. 148 n.º 2 (vigor 2022-01-30). The circumstances to be weighed for
idoneidade: final conviction for a listed crime (a) or listed offence (b) in the last 10 years, violation of
professional rules in the last 5 years (c), and d)-g) without time limit. -/
def n2Circumstances (r : Record) : Bool :=
  within 120 r.listedCrimeConviction || within 120 r.listedOffenceConviction ||
    within 60 r.ethicsViolation || r.disciplinaryRecord || r.licenceRefusedOrRevoked ||
    r.judicialRemovalFromBoard || r.nonCooperation

/-- Facts relevant to 148.º n.º 3 (months elapsed, `none` = no event). -/
structure Record3 where
  badReputation : Bool
  civilConviction : Option Nat
  /-- accusation or pronúncia for a crime punishable with more than five years of prison. -/
  seriousAccusation : Option Nat
  /-- act imputing an offence whose fine exceeds the threshold of RGCO art. 17.º n.º 2 (a parameter). -/
  heavyOffenceImputation : Bool
  declaredIncapable : Bool
  rehabilitated : Bool
  poorJudgment : Option Nat
  undermineConfidence : Bool

/-- Source: Lei 140/2015 [anexo] art. 148 n.º 3 (vigor 2022-01-30). Further "critérios eventuais": windows of
five years for b), c), f); incapacity counts unless judicial rehabilitation was obtained (e). -/
def n3Circumstances (r : Record3) : Bool :=
  r.badReputation || within 60 r.civilConviction || within 60 r.seriousAccusation ||
    r.heavyOffenceImputation || (r.declaredIncapable && !r.rehabilitated) || within 60 r.poorJudgment ||
    r.undermineConfidence

/-- A violation of professional rules older than five years leaves 148.º n.º 2 c), but is still weighed under
d) when it is recorded as a disciplinary infraction: the five-year window of c) is not a limit on what is weighed. -/
theorem n2_c_window_not_limiting (r : Record) (h : r.disciplinaryRecord = true) :
    n2Circumstances { r with ethicsViolation := some 1000 } = true := by
  simp [n2Circumstances, h]

/-! ## Articles 154 and 160 -/

/-- Source: Lei 140/2015 [anexo] art. 154 n.º 2 (vigor 2022-01-30); Lei 140/2015 [anexo] art. 160 n.º 2
(vigor 1900-01-01). A regulation (exam and inscription; stage) takes effect only after homologation by the
finance minister, given tacitly when no contrary decision is taken in the 90 days following receipt. -/
def regulationInForce (expressHomologation refused : Bool) (daysSinceReceipt : Nat) : Bool :=
  expressHomologation || (!refused && daysSinceReceipt > 90)

/-- Without homologation, a refusal (whenever taken) keeps the regulation without effect, and silence makes it
effective exactly from day 91. -/
theorem regulation_silence_iff (d : Nat) : regulationInForce false false d = true ↔ 90 < d := by
  simp [regulationInForce]

/-! ## Article 156 -/

inductive Patrono
  | roc (inscribedSince : Date)
  | sroc (firmInscribedSince partnerInscribedSince : Date)
  deriving DecidableEq, Repr

/-- Who must have been inscribed for more than five years when the patrono is a SROC. -/
inductive PatronoReading | partner | firm | both
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 156 n.º 1 (vigor 1900-01-01). The patrono is a ROC or a SROC (with a
partner appointed as responsible); "em qualquer dos casos, deve estar inscrito há mais de cinco anos". -/
def patronoOk (rd : PatronoReading) (today : Date) : Patrono → Bool
  | .roc s => addMonths s 60 < today
  | .sroc f p =>
    match rd with
    | .partner => addMonths p 60 < today
    | .firm => addMonths f 60 < today
    | .both => addMonths f 60 < today && addMonths p 60 < today

/-- The readings differ: a young SROC with a senior partner, and an old SROC with a junior partner. -/
theorem patrono_readings_differ :
    patronoOk .partner ⟨2026, 1, 10⟩ (.sroc ⟨2025, 1, 10⟩ ⟨2016, 1, 10⟩) = true ∧
    patronoOk .firm ⟨2026, 1, 10⟩ (.sroc ⟨2025, 1, 10⟩ ⟨2016, 1, 10⟩) = false ∧
    patronoOk .firm ⟨2026, 1, 10⟩ (.sroc ⟨2016, 1, 10⟩ ⟨2025, 1, 10⟩) = true ∧
    patronoOk .partner ⟨2026, 1, 10⟩ (.sroc ⟨2016, 1, 10⟩ ⟨2025, 1, 10⟩) = false := by decide

/-! ## Articles 161 and 162 -/

/-- Source: Lei 140/2015 [anexo] art. 161 n.º 1 (vigor 1900-01-01). The request is filed within three years
after the successful stage. -/
def requestTimely (monthsSinceStage : Nat) : Bool := monthsSinceStage ≤ 36

/-- Source: Lei 140/2015 [anexo] art. 161 n.º 2 (vigor 1900-01-01). The request comes with the declaration of
meeting the 148.º requirements, the criminal record certificate and a copy of the identity document. -/
def requestComplete (declaration criminalRecord idCopy : Bool) : Bool :=
  declaration && criminalRecord && idCopy

/-- Source: Lei 140/2015 [anexo] art. 162 n.ºs 2-3 (vigor 2022-01-30). Day (counted from the entry of the
request) by which the verification must be done: 30 days, plus the days during which the request was incomplete
or requested information was missing. -/
def verificationDeadline (daysIncomplete : Nat) : Nat := 30 + daysIncomplete

/-! ## Article 165 -/

inductive Ground165
  | penalInhibition (months : Nat)
  | disciplinarySuspension (months : Nat)
  | incapacity
  | intentionalCrime
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 165 n.ºs 1-2 (vigor 1900-01-01). Length (months) of the compulsory
suspension: that of the penal inhibition (a) or disciplinary suspension (b); until rehabilitation for incapacity
(c, `none`); 10 years for a final conviction for a listed intentional crime (d). Early lifting under the general
regime is outside this function. -/
def suspensionMonths : Ground165 → Option Nat
  | .penalInhibition m => some m
  | .disciplinarySuspension m => some m
  | .incapacity => none
  | .intentionalCrime => some 120

/-! ## Article 169 -/

structure LiftingSteps where
  documentsWaivable : Bool
  inquiry : Bool
  technicalAssessment : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 169 n.ºs 1, 3, 4 (vigor 2022-01-30). Lifting a (voluntary, or ex-compulsory
under n.º 2) suspension that began on `since`, on the day `today`: documents of 161.º n.º 2 may be
waived under one year; the inquiry of 162.º n.º 2 is required unless waived by a reasoned decision;
a technical assessment is required over five years. -/
def liftingSteps (since today : Date) (inquiryWaived : Bool) : LiftingSteps :=
  { documentsWaivable := today < addMonths since 12, inquiry := !inquiryWaived,
    technicalAssessment := addMonths since 60 < today }

/-- Suspended since 10 January 2021: assessment due from 11 January 2026 on. -/
example : [10, 11].map (fun d =>
    (liftingSteps ⟨2021, 1, 10⟩ ⟨2026, 1, d⟩ false).technicalAssessment) = [false, true] := by
  decide

/-- After a 165.º d) suspension (served in full) the documents can never be waived and the technical assessment
is always due. -/
theorem crime_suspension_lifting (since today : Date) (w : Bool) (m : Nat)
    (h : suspensionMonths .intentionalCrime = some m) (served : addMonths since m ≤ today) :
    (liftingSteps since today w).documentsWaivable = false ∧
    (liftingSteps since today w).technicalAssessment = true := by
  simp [suspensionMonths] at h
  subst h
  have h1 : addMonths since 12 ≤ today :=
    Nat.le_trans (Nat.le_of_lt (addMonths_lt since (by omega : 12 < 120))) served
  have h5 : addMonths since 60 < today :=
    Nat.lt_of_lt_of_le (addMonths_lt since (by omega : 60 < 120)) served
  have n1 : ¬ today < addMonths since 12 := Nat.not_lt.mpr h1
  simp [liftingSteps, n1, h5]

/-! ## Article 170 (with art. 111) -/

/-- How the inscription ended (grounds of art. 168.º). -/
inductive Exit
  | voluntary
  | compulsoryA        -- 168.º a): loss of the condition of 148.º n.º 1 b)
  | expulsion          -- 168.º c), re-inscription under art. 111.º
  | compulsoryOther    -- 168.º b), d)
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 170 n.ºs 1-2 (vigor 2022-01-30). Months that must elapse after the
cancellation before re-inscription may be requested (`none` = no route in 170.º): none for voluntary cancellation,
five years for 168.º a) (and the ground must have ceased); the five years after expulsion come from 111.º n.º 1. -/
def reinscriptionWait : Exit → Option Nat
  | .voluntary => some 0
  | .compulsoryA => some 60
  | .expulsion => some Law.Profissoes.Ordens.orocReturnAfterExpulsion
  | .compulsoryOther => none

/-- Source: Lei 140/2015 [anexo] art. 170 n.ºs 1-2 (vigor 2022-01-30). Admissibility of a re-inscription
request: route and waiting time, the 148.º requirements (exam and stage dispensed only after a voluntary
cancellation), the 161.º n.º 2 documents, and for 168.º a) that its ground has ceased. -/
def reinscriptionAdmissible (e : Exit) (monthsOut : Nat) (a : Applicant) (docs groundCeased : Bool) : Bool :=
  match reinscriptionWait e with
  | none => false
  | some w => decide (w ≤ monthsOut) && meetsGeneral a (e == .voluntary) && docs &&
      (e != .compulsoryA || groundCeased)

/-- Source: Lei 140/2015 [anexo] art. 170 n.º 5 (vigor 2022-01-30). Technical assessment before the decision:
voluntary cancellation for more than five years; after expulsion always (111.º n.º 4, read in the DB); nothing
is said for 168.º a). -/
def reinscriptionAssessment (cancelled today : Date) : Exit → Bool
  | .voluntary => addMonths cancelled 60 < today
  | .expulsion => true
  | .compulsoryA => false
  | .compulsoryOther => false

/-- Cancelled at his request on 10 January 2021: assessed from 11 January 2026 on. -/
example : [10, 11].map (fun d =>
    reinscriptionAssessment ⟨2021, 1, 10⟩ ⟨2026, 1, d⟩ .voluntary) = [false, true] := by decide

/-- Source: Lei 140/2015 [anexo] art. 170 n.ºs 3-4 (vigor 2022-01-30). The disciplinary council's report is due
within 30 days of the referral, extendable by the commission for a justified reason. -/
def reportInTime (daysAfterReferral extension : Nat) (justified : Bool) : Bool :=
  daysAfterReferral ≤ 30 + (if justified then extension else 0)

/-- Source: Lei 140/2015 [anexo] art. 170 n.º 6 (vigor 2022-01-30). After a refusal a new request may only be
filed three years after notification of the refusal (no limit on the number of renewals, unlike 111.º n.º 5). -/
def newRequestAllowed (monthsSinceRefusalNotice : Nat) : Bool := monthsSinceRefusalNotice ≥ 36

/-- Finding that depends on the reading: a re-inscription after a 168.º a) cancellation comes after
at least five years and 170.º n.º 5 does not ask for a technical assessment, while a voluntary
leaver absent for any longer time, a returning expelled ROC, and a ROC lifting a suspension of the
same length are assessed. No defect if n.º 2 requires the exam and the training of art. 148 again.
-/
theorem compulsory_a_never_assessed (m : Nat) (a : Applicant) (d g : Bool) (since today : Date)
    (h : reinscriptionAdmissible .compulsoryA m a d g = true)
    (more : addMonths since 60 < today) :
    60 ≤ m ∧ reinscriptionAssessment since today .compulsoryA = false ∧
    reinscriptionAssessment since today .voluntary = true ∧
    reinscriptionAssessment since today .expulsion = true ∧
    (liftingSteps since today false).technicalAssessment = true := by
  simp [reinscriptionAdmissible, reinscriptionWait] at h
  simp [reinscriptionAssessment, liftingSteps, more]
  omega

/-- 168.º b) and d) cancellations have no re-inscription route in 170.º. -/
theorem other_cancellations_no_route (m : Nat) (a : Applicant) (d g : Bool) :
    reinscriptionAdmissible .compulsoryOther m a d g = false := rfl

/-! ## Article 173 -/

/-- Source: Lei 140/2015 [anexo] art. 173 n.º 2 (vigor 1900-01-01). Changes to registered information are notified
to the Ordem within 30 days of their occurrence. -/
def updateInTime (daysAfterChange : Nat) : Bool := daysAfterChange ≤ 30

/-- Source: Lei 140/2015 [anexo] art. 173 n.º 3 (vigor 1900-01-01). Information must be signed by the ROC or the
legal representatives, and be in Portuguese, or in an EU/EEA official language with a certified translation. -/
def filingFormOk (signed portuguese otherEuLanguage certifiedTranslation : Bool) : Bool :=
  signed && (portuguese || (otherEuLanguage && certifiedTranslation))

/-! ## Article 174 -/

/-- A debt security of a third-country issuer (nominal unit value at issue, in cents of euro or equivalent). -/
structure DebtSecurity where
  admittedEuRegulated : Bool
  admissionDate : Date
  nominalCents : Cents

/-- Source: Lei 140/2015 [anexo] art. 174 n.º 1 a)-b) (vigor 2024-03-01). A debt security of the exempt kind:
admitted in an EU regulated market before 31-12-2010 with unit value ≥ EUR 50 000, or with unit value
≥ EUR 100 000. -/
def exemptSecurity (s : DebtSecurity) : Bool :=
  s.admittedEuRegulated &&
    ((decide (s.admissionDate < ⟨2010, 12, 31⟩) && decide (s.nominalCents ≥ 5000000)) ||
      decide (s.nominalCents ≥ 10000000))

/-- Source: Lei 140/2015 [anexo] art. 174 n.ºs 1, 3 (vigor 2024-03-01). The third-country auditor of an issuer
with securities on a Portuguese regulated market is subject to the register, unless the issuer only issues
outstanding exempt debt securities, or the CMVM dispenses registration for equivalent supervision (when the issuer
has its seat outside the EU). -/
def thirdCountryRegistration (onlyDebt : Bool) (outstanding : List DebtSecurity) (equivalentDispensed : Bool) :
    Bool :=
  !(onlyDebt && outstanding.all exemptSecurity) && !equivalentDispensed

/-- From 31-12-2010 on, only the EUR 100 000 threshold counts. -/
theorem exempt_after_2010 (s : DebtSecurity) (h : ¬ s.admissionDate < ⟨2010, 12, 31⟩) :
    exemptSecurity s = (s.admittedEuRegulated && decide (s.nominalCents ≥ 10000000)) := by
  simp [exemptSecurity, h]

/-! ## Article 182 -/

/-- Source: Lei 140/2015 [anexo] art. 182 n.º 2 (vigor 1900-01-01). Each module of the preparatory course must be
attended for at least 80 % of its planned time (pairs `(attended, planned)` in hours or minutes). -/
def attendanceOk (modules : List (Nat × Nat)) : Bool :=
  modules.all fun (att, plan) => 100 * att ≥ 80 * plan

/-- Source: Lei 140/2015 [anexo] art. 182 n.º 3 (vigor 1900-01-01). EU/EEA-authorised individuals may be
dispensed of attendance after at least 10 years of related professional activity in Portugal. -/
def attendanceDispensable (euAuthorised : Bool) (monthsRelatedInPortugal : Nat) : Bool :=
  euAuthorised && monthsRelatedInPortugal ≥ 120

/-! ## Article 183 -/

structure EuFiling where
  writtenInPortuguese : Bool
  particularsComplete : Bool
  idDocument : Bool
  /-- whole months since the right-to-practise certificate was issued. -/
  certificateAgeMonths : Nat
  trainingOrDispensation : Bool
  /-- `none` when 2/2013 art. 38.º n.º 3 does not apply. -/
  insurance : Option Bool

/-- Source: Lei 140/2015 [anexo] art. 183 n.ºs 1-2, 4 (vigor 1900-01-01). Request in Portuguese with the
particulars and the documents; the certificate of the right to practise issued less than three months before. -/
def euFilingOk (f : EuFiling) : Bool :=
  f.writtenInPortuguese && f.particularsComplete && f.idDocument && f.certificateAgeMonths < 3 &&
    f.trainingOrDispensation && f.insurance.getD true

/-- Source: Lei 140/2015 [anexo] art. 183 n.º 3 (vigor 1900-01-01). For establishment, inscription only with
effective permanence at a professional domicile in Portugal and observance of the deontological rules, unless
both are ensured through a ROC established in Portugal whom the applicant serves. -/
def establishmentOk (permanentDomicilePT deontologyEnsured servesPortugueseRoc : Bool) : Bool :=
  (permanentDomicilePT && deontologyEnsured) || servesPortugueseRoc

/-! ## Article 185 -/

/-- Source: Lei 140/2015 [anexo] art. 185 n.º 1 (vigor 1900-01-01). An EU-approved audit entity is inscribed when
its key partner performing the audit is a ROC and its registration certificate is less than three months old. -/
def euEntityInscribable (keyPartnerIsRoc : Bool) (certificateAgeMonths : Nat) : Bool :=
  keyPartnerIsRoc && certificateAgeMonths < 3

/-! ## Article 186 -/

/-- Source: Lei 140/2015 [anexo] art. 186 (vigor 1900-01-01). The Ordem communicates compulsory suspensions,
compulsory cancellations and expulsions to the entities where the ROC holds public-interest functions within
30 days from the decision becoming final. -/
def communicationDeadline (final : Date) : Date := final.addDays 30

end Law.Acts.Lei_140_2015.P021
