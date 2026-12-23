import Law.Common

/-!
# DLR 28/2009/M (Madeira industrial activity regime, REAI-RAM): classification, procedures, deadlines, coimas

## Articles formalized
2 (definitions b), c), p): temporary activity, local productive activity, number of workers), 4 (types 1/2/3 and the
"most demanding type" rule), 8 (insurance proof and insurer's notice, 30 days), 12 (binding unfavourable opinions,
silence = favourable, one-year reuse of opinions), 17 (5/10-day check, 30-day opinion period, 10th-day supplement request,
suspension), 18 (20-day screening, 30-day correction, 5-day follow-up), 19 (15-day decision, mandatory refusal grounds),
22 (30-day inspection, 10-day notice, fee refund), 25 (10-day decision, outcomes of the inspection), 27 and 34 (start of
operation of type 1 and type 2), 30 (dispensation of consultations, inspection exception with 20 days), 31 (halved opinion
period, 10-day invitation, 20-day correction), 32 (decision deadlines and closed list of unfavourable grounds), 37 (10-day
registration with tacit approval, start of operation), 38 (which regime an alteration follows), 41 and 42 (notice of
alterations, 20-day silence), 44 (seven-year re-examination, 20-day notice), 47 (inactivity: caducity at three years,
inspection between one and three years), 49 (six-month cap on precautionary measures), 52 (coima frames), 53 (accessory
sanctions: two-year cap, publicity), 56 (30-day payment; non-payment extinguishes the procedure).

## Modelling choices and readings
* Periods: art. 68 says «Os prazos previstos no presente diploma contam-se nos termos do disposto do
  artigo 72.º do Código do Procedimento Administrativo». Under that article (CPA of 1991, DL
  442/1991) the day of the event is not counted, the period «suspende-se nos sábados, domingos e
  feriados», and an end on a day when the service «não esteja aberto ao público, ou não funcione
  durante o período normal» passes to the next working day. DL 4/2015 revoked that Code; art. 87 of
  the CPA of 2015 keeps these rules.
* The day counts of this module are therefore numbers of working days (`Nat`) after the trigger the
  article names. A working day on which the service is closed is still counted; if it is the last
  one, the end passes to the next day the service is open, and the module does not represent that.
* The minimum notices are counted in the same way: art. 41 n.º 2 calls the notice of n.º 1 a
  «prazo». So the 30 and 15 days of art. 41 and the 20 of art. 42 are in the same unit. The notices
  of arts. 22 n.º 2, 27 n.º 3, 34 n.º 3, 37 n.º 7 and 44 n.º 4 («antecedência») are read likewise.
* Art. 68 does not reach the periods of the special regimes of arts. 17 n.º 3 and 31 n.º 2, which
  are set in those regimes.
* Year periods (arts. 12, 30, 44, 47) are not counted in working days: CPA art. 72 n.º 2 includes
  «os sábados, domingos e feriados» in periods «legalmente fixados em mais de seis meses». They run
  on `Law.Date` with `addYears` (same day and month k years later; 29 February is not treated
  specially). The six months of art. 49 and the two years of art. 53 are compared as given.
* Art. 4: n.os 2 to 4 are encoded literally as three predicates (`inType1`, `inType2`, `inType3`). The second clause of
  n.º 4 ("bem como os estabelecimentos da actividade industrial temporária e os operadores da actividade produtiva local")
  puts those in type 3 without the "não abrangidos pelos tipos 1 e 2" proviso of the first clause. A temporary activity with
  more than 20 workers or ≥ 99 kVA is then in type 2 (n.º 3) and in type 3 (n.º 4) at once (`art4_type2_type3_overlap`).
  `classify` reads n.º 4 as the special rule (temporary and local productive → type 3, unless covered by type 1). A local
  productive activity can never meet n.º 3 a) to c) (`art4_local_never_size_type2`), so the overlap for it arises only through
  d) or e). Note, not a finding: the speciality reading resolves it and the national scheme has the same structure.
* Art. 4 n.º 5 (several activities of different types) is the maximum of the types (`classifyEstablishment`).
* Art. 17 n.º 1, "5 ou 10 dias, consoante haja ou não lugar a consultas": read respectively, 5 days with consultations,
  10 without (`art17_checkDeadline`). Literal reading only.
* Art. 17 n.º 6 suspension: the opinion deadline is 30 days plus the days of suspension.
* Art. 38 n.º 2 a), "aumento superior a 30 %": `100 × (new − old) > 30 × old`, exact.
* Art. 52: frames in cents. n.º 2 doubles only the minimum; n.º 4 halves "a coima" (both bounds, exact since all bounds
  are even). Comparison with the general regime of coimas (DL 433/1982 art. 17 n.os 1 and 2, read this session): every
  regional maximum is below the general maximum (`art52_within_rgco`).

## Findings
* `art41_42_type3_execution_before_window`: depends on the reading. A type 3 operator must notify an
  alteration only 15 days before executing it (art. 41 n.º 2), while the coordinator has 20 days
  from the notification to subject it to autorização prévia or declaração prévia (art. 42 n.º 1).
  For types 1 and 2 the 30-day notice exceeds the window, so the decision always comes first
  (`art41_42_type12_consistent`).
  - The notice of art. 41 is enough to execute: nothing forbids executing on the date notified, and
    art. 52 n.º 1 h) sanctions only a breach of art. 41 n.º 1. A type 3 alteration can be executed
    on day 15, before the coordinator's power under art. 42 n.º 1 lapses.
  - The 15 days are only the minimum notice, and the permission is that of art. 42 n.º 2: «Não sendo
    comunicada ao requerente qualquer decisão até ao fim do prazo previsto no número anterior, este
    pode executar a alteração». The operator waits for the 20 days, so execution never precedes the
    decision; the shorter notice then does not bring the execution forward. No defect.

## Notes (not findings)
* Art. 2 q) points to "anexo III" for the equivalence coefficients of electric power; the coefficients (1 kVA = 0,93 kW) are
  in anexo II (anexo III, read this session, identifies the coordinating entities, as art. 2 h) says). Wrong cross-reference;
  the rule is unchanged.
* Art. 12 n.º 5 lets an opinion be reused if "não haja decorrido mais de um ano" since issue; art. 30 n.º 1 a) dispenses
  consultation only for titles issued "há menos de um ano". On the anniversary day the first holds and the second does not
  (`art12_art30_anniversary_edge`). Art. 12 n.º 5 also covers declarações prévias, so it gives the same result anyway.
* Art. 47: inactivity of exactly one year (to the day) triggers neither n.º 2 nor n.º 4 (`art47_one_year_edge`).
* Art. 41 n.º 2 is not itself cited by art. 52 n.º 1 h); it only shortens the period of n.º 1, whose duty still applies.

## Left out
Art. 2 a), d), e), g) to o), q) to x) (definitions with no decidable content beyond the annexes); art. 12 n.os 1, 2;
art. 19 n.os 1, 2, 5; art. 22 n.os 4, 5; art. 25 n.º 2; art. 31 n.º 1; art. 32 n.os 1, 2, 6; art. 38 n.º 2 b) and art. 32 n.º 4
a) are judgment inputs; art. 47 n.os 3, 5; art. 53 n.º 1 (choice of sanction "em função da gravidade"); art. 56 n.os 2, 3.
-/

namespace Law.Acts.DLR_28_2009_M.P013

open Law

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ### Art. 2: definitions -/

/-- Source: DLR 28/2009/M [decreto] art. 2 b) (vigor 2013-03-20). Temporary industrial activity: at most three years, a
specific one-off purpose, and outside the AIA, PCIP and major-accident regimes. Duration in months. -/
def isTemporary (durationMonths : Nat) (specificPurpose aia pcip pag : Bool) : Bool :=
  durationMonths ≤ 36 && specificPurpose && !aia && !pcip && !pag

/-- Source: DLR 28/2009/M [decreto] art. 2 c) (vigor 2013-03-20). Local productive activity: listed in section 2 of
anexo I, individual or micro-enterprise up to five workers, ≤ 15 kVA and ≤ 4 × 10⁵ kJ/h. -/
def isLocalProductive (inAnnexISec2 individualOrMicro : Bool) (workers kVA thermalKJh : Nat) : Bool :=
  inAnnexISec2 && individualOrMicro && workers ≤ 5 && kVA ≤ 15 && thermalKJh ≤ 400000

/-- Workers of an establishment by sector. -/
structure Staff where
  industrial : Nat
  administrative : Nat
  commercial : Nat

/-- Source: DLR 28/2009/M [decreto] art. 2 p) (vigor 2013-03-20). Number of workers: those assigned to the industrial
activity, whatever the contract, excluding the administrative and commercial sectors. -/
def numberOfWorkers (s : Staff) : Nat := s.industrial

/-! ### Art. 4: classification -/

inductive EType where
  | t1 | t2 | t3
  deriving DecidableEq, Repr

/-- Strictness rank: type 1 is the most demanding. -/
def EType.rank : EType → Nat
  | .t1 => 3 | .t2 => 2 | .t3 => 1

def EType.max (a b : EType) : EType := if a.rank ≥ b.rank then a else b

structure Estab where
  aia : Bool
  pcip : Bool
  pag : Bool
  kVA : Nat
  thermalKJh : Nat
  workers : Nat
  tegee : Bool
  wasteLicence : Bool
  temporary : Bool
  localProductive : Bool

/-- Source: DLR 28/2009/M [decreto] art. 4 n.º 2 (vigor 2013-03-20). Type 1: covered by AIA, PCIP or PAG. -/
def inType1 (e : Estab) : Bool := e.aia || e.pcip || e.pag

/-- Source: DLR 28/2009/M [decreto] art. 4 n.º 3 (vigor 2013-03-20). Type 2 circumstances: ≥ 99 kVA, > 12 × 10⁶ kJ/h,
> 20 workers, TEGEE, or waste-management licence/opinion. -/
def type2Circumstance (e : Estab) : Bool :=
  e.kVA ≥ 99 || e.thermalKJh > 12000000 || e.workers > 20 || e.tegee || e.wasteLicence

/-- Source: DLR 28/2009/M [decreto] art. 4 n.º 3 (vigor 2013-03-20). Type 2: not type 1 and some type 2 circumstance. -/
def inType2 (e : Estab) : Bool := !inType1 e && type2Circumstance e

/-- Source: DLR 28/2009/M [decreto] art. 4 n.º 4 (vigor 2013-03-20). Type 3, literally: neither type 1 nor 2, or a
temporary activity, or a local productive activity. -/
def inType3 (e : Estab) : Bool := (!inType1 e && !inType2 e) || e.temporary || e.localProductive

/-- Source: DLR 28/2009/M [decreto] art. 4 n.os 2 a 4 (vigor 2013-03-20). Classification under the speciality reading of
n.º 4: temporary and local productive activities are type 3 unless covered by type 1. -/
def classify (e : Estab) : EType :=
  if inType1 e then .t1
  else if e.temporary || e.localProductive then .t3
  else if type2Circumstance e then .t2
  else .t3

/-- Source: DLR 28/2009/M [decreto] art. 4 n.º 5 (vigor 2013-03-20). Several activities of different types: the
establishment takes the most demanding type. -/
def classifyEstablishment : List EType → EType
  | [] => .t3
  | t :: ts => t.max (classifyEstablishment ts)

/-- A temporary activity with 21 workers is literally both type 2 and type 3. -/
theorem art4_type2_type3_overlap :
    ∃ e : Estab, inType2 e = true ∧ inType3 e = true :=
  ⟨⟨false, false, false, 0, 0, 21, false, false, true, false⟩, by decide, by decide⟩

/-- A local productive activity (art. 2 c)) never meets the size criteria a) to c) of art. 4 n.º 3. -/
theorem art4_local_never_size_type2 (sec2 micro : Bool) (w k t : Nat)
    (h : isLocalProductive sec2 micro w k t = true) :
    ¬ (k ≥ 99 ∨ t > 12000000 ∨ w > 20) := by
  simp [isLocalProductive] at h
  omega

/-- Type 1 is always kept by the n.º 5 rule. -/
theorem art4_type1_absorbs (ts : List EType) (h : EType.t1 ∈ ts) :
    classifyEstablishment ts = .t1 := by
  induction ts with
  | nil => simp at h
  | cons t ts ih =>
    simp only [List.mem_cons] at h
    rcases h with h | h
    · subst h
      simp only [classifyEstablishment, EType.max]
      cases classifyEstablishment ts <;> simp [EType.rank]
    · simp only [classifyEstablishment, ih h, EType.max]
      cases t <;> simp [EType.rank]

/-! ### Art. 8: insurance -/

/-- Source: DLR 28/2009/M [decreto] art. 8 n.º 1 (vigor 2013-03-20). Proof of civil-liability insurance (with premium
receipt) is on time if delivered within 30 days of the start of operation; only for establishments under compulsory
insurance. -/
def art8_proofOnTime (compulsoryInsurance : Bool) (daysAfterStart : Nat) : Bool :=
  !compulsoryInsurance || daysAfterStart ≤ 30

/-- Source: DLR 28/2009/M [decreto] art. 8 n.º 2 (vigor 2013-03-20). The cessation of the insurance contract is opposable
to third parties only if the insurer informs the coordinator within 30 days of the cessation. -/
def art8_cessationOpposable (insurerInformed : Bool) (daysAfterCessation : Nat) : Bool :=
  insurerInformed && daysAfterCessation ≤ 30

/-! ### Art. 12: opinions of public entities -/

inductive Opinion where
  | favourable | unfavourable | none
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 12 n.º 4 (vigor 2013-03-20). An opinion not made available within the period
counts as favourable. -/
def art12_effectiveOpinion (o : Opinion) (onTime : Bool) : Opinion :=
  if onTime then (if o = .none then .favourable else o) else .favourable

/-- Source: DLR 28/2009/M [decreto] art. 12 n.º 3 (vigor 2013-03-20). An unfavourable opinion binds the coordinator only
if the law says so, it is grounded on legal or regulatory constraints, and it is made available on time. -/
def art12_binding (o : Opinion) (lawMakesBinding groundedOnLegalConstraints onTime : Bool) : Bool :=
  o = .unfavourable && lawMakesBinding && groundedOnLegalConstraints && onTime

/-- Source: DLR 28/2009/M [decreto] art. 12 n.º 5 (vigor 2013-03-20). A prior opinion/authorisation delivered with the
request needs no new pronouncement if not more than one year has passed since issue, or, past that, its factual and legal
premises are unchanged. -/
def art12_reuse (issued submitted : Date) (premisesUnchanged : Bool) : Bool :=
  decide (submitted ≤ addYears issued 1) || premisesUnchanged

/-! ### Art. 17: opinions in the autorização prévia -/

/-- Source: DLR 28/2009/M [decreto] art. 17 n.º 1 (vigor 2013-03-20). Summary check and forwarding to the consulted
entities: 5 days if there are consultations, 10 if not, from the date of the request (read respectively). -/
def art17_checkDeadline (consultations : Bool) : Nat := if consultations then 5 else 10

/-- Source: DLR 28/2009/M [decreto] art. 17 n.º 2 (vigor 2013-03-20). With an accredited conformity report on safety and
health at work and food safety, DRTrab and IASAS (or the food-safety authority) issue no opinion. -/
def art17_healthSafetyOpinionNeeded (accreditedReport : Bool) : Bool := !accreditedReport

/-- Source: DLR 28/2009/M [decreto] art. 17 n.os 3 e 6 (vigor 2013-03-20). Opinion deadline in days from receipt of the
file: 30, plus the days suspended by a supplement request; `none` when a special regime (environmental licence, safety
report, AIA, water-use title) sets its own period. -/
def art17_opinionDeadline (specialRegime : Bool) (suspendedDays : Nat) : Option Nat :=
  if specialRegime then none else some (30 + suspendedDays)

/-- Source: DLR 28/2009/M [decreto] art. 17 n.º 4 (vigor 2013-03-20). A consulted entity may ask for the applicant to
supply omissions only if the coordinator receives the request by the 10th day of the 30-day period. -/
def art17_supplementRequestAdmissible (dayReceivedByCoordinator : Nat) : Bool :=
  dayReceivedByCoordinator ≤ 10

/-! ### Art. 18: screening -/

inductive Screening where
  | invitation | liminaryRefusal | certified
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 18 n.os 1, 2 e 5 (vigor 2013-03-20). Within 20 days of the request: invitation
to improve if the nonconformity is correctable, liminary refusal if not; with no invitation by day 20, the request is
deemed correctly filed and a certificate is sent. -/
def art18_screening (nonconforming correctable : Bool) (dispatchDay : Nat) : Screening :=
  if nonconforming && dispatchDay ≤ 20 then
    (if correctable then .invitation else .liminaryRefusal)
  else .certified

/-- Source: DLR 28/2009/M [decreto] art. 18 n.os 3 e 4 (vigor 2013-03-20). After an invitation: the applicant has at most
30 days to correct (else liminary refusal); the coordinator then has 5 days to forward and certify if fully cured, or to
refuse liminarily. -/
def art18_afterInvitation (daysToCorrect : Nat) (fullyCured : Bool) : Screening :=
  if daysToCorrect ≤ 30 && fullyCured then .certified else .liminaryRefusal

/-- Source: DLR 28/2009/M [decreto] art. 18 n.º 4 (vigor 2013-03-20). Coordinator's follow-up deadline after the
additional elements: 5 days. -/
def art18_followUpDeadline : Nat := 5

/-! ### Art. 19: decision on the autorização prévia -/

/-- Source: DLR 28/2009/M [decreto] art. 19 n.º 3 (vigor 1900-01-01). Decision deadline (day count from the start of the
consultation): 15 days after the last opinion, or after the end of the opinion period when some entity is silent. -/
def art19_decisionDay (allResponded : Bool) (lastOpinionDay periodEndDay : Nat) : Nat :=
  if allResponded then lastOpinionDay + 15 else periodEndDay + 15

structure RefusalGrounds19 where
  unfavourableDIA : Bool
  envLicenceRefused : Bool
  safetyReportRefused : Bool
  hazardousWasteLicenceRefused : Bool
  tegeeRefused : Bool
  waterTitleRefused : Bool

/-- Source: DLR 28/2009/M [decreto] art. 19 n.º 4 (vigor 1900-01-01). The authorisation is refused on any of the six
grounds. -/
def art19_mustRefuse (g : RefusalGrounds19) : Bool :=
  g.unfavourableDIA || g.envLicenceRefused || g.safetyReportRefused ||
  g.hazardousWasteLicenceRefused || g.tegeeRefused || g.waterTitleRefused

/-! ### Art. 22: inspection -/

/-- Source: DLR 28/2009/M [decreto] art. 22 n.os 1 e 2 (vigor 1900-01-01). The inspection is held within 30 days of the
licence request, notified at least 10 days in advance. -/
def art22_inspectionValid (inspectionDay noticeDaysBefore : Nat) : Bool :=
  inspectionDay ≤ 30 && noticeDaysBefore ≥ 10

/-- Source: DLR 28/2009/M [decreto] art. 22 n.º 3 (vigor 1900-01-01). Fee refund (the coordinator's share) when the
inspection is not held within 30 days for a reason not attributable to the applicant. -/
def art22_refundDue (heldByDay30 attributableToApplicant : Bool) : Bool :=
  !heldByDay30 && !attributableToApplicant

/-! ### Art. 25: exploitation licence -/

inductive LicenceOutcome where
  | granted | grantedWithCorrections | refused | noGroundToRefuse
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 25 n.º 1 (vigor 1900-01-01). Decision within 10 days of the inspection (or of the
communication of an accredited inspection under art. 24 n.º 3). -/
def art25_decisionDeadline : Nat := 10

/-- Source: DLR 28/2009/M [decreto] art. 25 n.os 3, 5 e 6 (vigor 1900-01-01). Favourable report → licence; correctable
nonconformity → favourable decision with a correction period; refusal only for nonconformity given decisive weight in the
report; otherwise no ground to refuse. -/
def art25_outcome (favourableReport correctable decisiveWeight : Bool) : LicenceOutcome :=
  if favourableReport then .granted
  else if correctable then .grantedWithCorrections
  else if decisiveWeight then .refused
  else .noGroundToRefuse

/-- Refusal requires both an unfavourable, uncorrectable report and decisive weight. -/
theorem art25_refusal_needs_weight (f c w : Bool) (h : art25_outcome f c w = .refused) :
    f = false ∧ c = false ∧ w = true := by
  cases f <;> cases c <;> cases w <;> simp_all [art25_outcome]

/-! ### Arts. 27, 34, 37: start of operation -/

/-- Source: DLR 28/2009/M [decreto] art. 27 n.os 1 a 3 (vigor 1900-01-01). Type 1 may start operating with the favourable
decision (or tacit-approval certificate of art. 26 n.º 2), the municipal use title (or tacit approval certificate), and a
notice to the coordinator at least five days ahead. -/
def art27_mayStart (decisionOrCertificate useTitle : Bool) (noticeDaysAhead : Nat) : Bool :=
  decisionOrCertificate && useTitle && noticeDaysAhead ≥ 5

/-- Source: DLR 28/2009/M [decreto] art. 34 n.os 1 a 3 (vigor 1900-01-01). Type 2: same three conditions (certificate of
art. 33 n.º 2; minimum five days' notice). -/
def art34_mayStart (decisionOrCertificate useTitle : Bool) (noticeDaysAhead : Nat) : Bool :=
  decisionOrCertificate && useTitle && noticeDaysAhead ≥ 5

/-- Source: DLR 28/2009/M [decreto] art. 37 n.º 1 e n.º 3 (vigor 2013-03-20). Registration is decided in 10 days; silence
past that is tacit approval. -/
def art37_tacitlyApproved (decided : Bool) (daysElapsed : Nat) : Bool := !decided && daysElapsed > 10

/-- Source: DLR 28/2009/M [decreto] art. 37 n.º 2 (vigor 2013-03-20). Outside art. 36, registration may be refused only
for an improperly filled form or missing mandatory elements. -/
def art37_mayRefuse (art36Case formDefective elementsMissing : Bool) : Bool :=
  art36Case || formDefective || elementsMissing

/-- Source: DLR 28/2009/M [decreto] art. 37 n.os 5 a 7 (vigor 2013-03-20). Registered operator may start with the
registration (or certificate), the use title, five days' notice, and, for agro-food activity using unprocessed animal raw
material, a food-safety inspection — or, if none within 20 days, an accredited inspection. -/
def art37_mayStart (registrationOrCertificate useTitle : Bool) (noticeDaysAhead : Nat)
    (animalAgroFood officialInspectionDone accreditedInspectionDelivered : Bool) (daysSinceRequest : Nat) : Bool :=
  registrationOrCertificate && useTitle && noticeDaysAhead ≥ 5 &&
  (!animalAgroFood || officialInspectionDone || (daysSinceRequest > 20 && accreditedInspectionDelivered))

/-- The three regimes (types 1, 2 and registration) set the same start-of-operation notice. -/
theorem start_conditions_aligned (a b : Bool) (n : Nat) :
    art27_mayStart a b n = art34_mayStart a b n ∧
    art34_mayStart a b n = art37_mayStart a b n false false false 0 := by
  simp [art27_mayStart, art34_mayStart, art37_mayStart]

/-! ### Art. 30: declaração prévia without consultations or prior inspection -/

/-- Source: DLR 28/2009/M [decreto] art. 30 n.º 1 a) (vigor 1900-01-01). No consultation for a title issued less than one
year before. -/
def art30_titleDispenses (issued submitted : Date) : Bool := decide (submitted < addYears issued 1)

/-- Source: DLR 28/2009/M [decreto] art. 30 n.º 1 b) (vigor 1900-01-01). No consultation where an accredited conformity
report is attached, except for water-use titles, GHG emission titles and veterinary control numbers. -/
def art30_reportDispenses (accreditedReport waterOrGhgOrVeterinary : Bool) : Bool :=
  accreditedReport && !waterOrGhgOrVeterinary

/-- Source: DLR 28/2009/M [decreto] art. 30 n.os 3 e 4 (vigor 1900-01-01). No prior inspection, except agro-food activity
using unprocessed animal raw material: inspection within at most 20 days of the declaration (`some 20`). -/
def art30_inspectionDeadline (animalAgroFood : Bool) : Option Nat :=
  if animalAgroFood then some 20 else none

/-- On the anniversary of issue, art. 12 n.º 5 still allows reuse; art. 30 n.º 1 a) no longer dispenses. -/
theorem art12_art30_anniversary_edge :
    art12_reuse ⟨2020, 5, 10⟩ ⟨2021, 5, 10⟩ false = true ∧
    art30_titleDispenses ⟨2020, 5, 10⟩ ⟨2021, 5, 10⟩ = false := by decide

/-! ### Art. 31: procedure of the declaração prévia -/

/-- Source: DLR 28/2009/M [decreto] art. 31 n.º 2 (vigor 1900-01-01). Opinion period in the declaração prévia: half that
of art. 17 n.º 3, except special regimes (water, GHG, VOC, waste), which keep their own periods (`none`). -/
def art31_opinionDeadline (specialRegime : Bool) (suspendedDays : Nat) : Option Nat :=
  (art17_opinionDeadline specialRegime 0).map (fun d => d / 2 + suspendedDays)

/-- Source: DLR 28/2009/M [decreto] art. 31 n.os 4 e 5 (vigor 1900-01-01). Without consultations the invitation must issue
within 10 days of the declaration; the declarant then has at most 20 days to correct, else liminary refusal. -/
def art31_correctionOnTime (invitationDay daysToCorrect : Nat) : Bool :=
  invitationDay ≤ 10 && daysToCorrect ≤ 20

theorem art31_halved : art31_opinionDeadline false 0 = some 15 := rfl

/-- The declarant's correction period (20) is shorter than the applicant's under art. 18 n.º 3 (30). -/
theorem art31_shorter_than_art18 :
    art31_correctionOnTime 0 25 = false ∧ art18_afterInvitation 25 true = .certified := by decide

/-! ### Art. 32: decision on the declaração prévia -/

/-- Source: DLR 28/2009/M [decreto] art. 32 n.º 3 (vigor 1900-01-01). Decision deadline: 10 days from the trigger in a)
(last opinion, end of the opinion period, food-safety inspection, or accredited-inspection communication), or 20 days from
the declaration when there are no mandatory consultations or inspection. Day offsets from the declaration. -/
def art32_decisionDay (consultationsOrInspection : Bool) (triggerDay : Nat) : Nat :=
  if consultationsOrInspection then triggerDay + 10 else 20

inductive DPDecision where
  | favourable | conditional | unfavourable
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 32 n.os 4 e 5 (vigor 1900-01-01). Unfavourable only for decisive nonconformity
(a), refusal of GHG/water/veterinary titles (b) or municipal locational refusal (c); correctable nonconformity gives a
conditional favourable decision. -/
def art32_decision (decisiveNonconformity titleRefused municipalRefusal correctableNonconformity : Bool) : DPDecision :=
  if decisiveNonconformity || titleRefused || municipalRefusal then .unfavourable
  else if correctableNonconformity then .conditional
  else .favourable

/-! ### Art. 38: regime of alterations -/

inductive AlterationRegime where
  | autorizacaoPrevia | declaracaoPrevia | notification
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 38 n.os 1 a 4 (vigor 1900-01-01). An alteration covered by AIA, PCIP, PAG or
hazardous-waste regimes → autorização prévia; type 1/2 with > 30 % more capacity or area, or substantially different
installations (coordinator's judgment) → declaração prévia; type 3 becoming type 2 → declaração prévia; else notification. -/
def art38_regime (aia pcip pag hazWaste : Bool) (t : EType)
    (oldCapacity newCapacity oldArea newArea : Nat) (substantiallyDifferent becomesType2 : Bool) :
    AlterationRegime :=
  if aia || pcip || pag || hazWaste then .autorizacaoPrevia
  else if (t ≠ .t3) &&
      (decide (100 * (newCapacity - oldCapacity) > 30 * oldCapacity) ||
       decide (100 * (newArea - oldArea) > 30 * oldArea) || substantiallyDifferent) then .declaracaoPrevia
  else if t = .t3 && becomesType2 then .declaracaoPrevia
  else .notification

/-- Exactly 30 % more capacity stays under mere notification; 31 % needs a declaração prévia. -/
theorem art38_thirty_percent_cliff :
    art38_regime false false false false .t2 100 130 100 100 false false = .notification ∧
    art38_regime false false false false .t2 100 131 100 100 false false = .declaracaoPrevia := by decide

/-! ### Arts. 41 and 42: notified alterations -/

/-- Source: DLR 28/2009/M [decreto] art. 41 n.os 1 e 2 (vigor 1900-01-01). Minimum notice before executing a notified
alteration: 30 days, 15 for type 3. -/
def art41_minNotice (t : EType) : Nat := if t = .t3 then 15 else 30

/-- Source: DLR 28/2009/M [decreto] art. 42 n.º 1 (vigor 1900-01-01). Within 20 days of the notification the coordinator
may subject the alteration to autorização prévia or declaração prévia. -/
def art42_window : Nat := 20

/-- Source: DLR 28/2009/M [decreto] art. 42 n.º 2 (vigor 1900-01-01). With no decision communicated by the end of the
20 days, the operator may execute the alteration. -/
def art42_mayExecute (decisionCommunicated : Bool) (daysSinceNotification : Nat) : Bool :=
  !decisionCommunicated && daysSinceNotification > art42_window

/-- Finding that depends on the reading: a type 3 operator who complies with the minimum notice may
reach the notified date while the coordinator's power under art. 42 n.º 1 is still open. If the
notice is enough to execute, the alteration comes before the decision. If art. 42 n.º 2 is the
permission, the operator has to wait for the 20 days, and there is no defect. -/
theorem art41_42_type3_execution_before_window :
    art41_minNotice .t3 < art42_window ∧ art42_mayExecute false (art41_minNotice .t3) = false := by decide

/-- For types 1 and 2 the notice always outlasts the coordinator's window. -/
theorem art41_42_type12_consistent (t : EType) (h : t ≠ .t3) (n : Nat) (hn : n ≥ art41_minNotice t) :
    n > art42_window := by
  cases t <;> simp_all [art41_minNotice, art42_window] <;> omega

/-! ### Art. 44: re-examination -/

/-- Source: DLR 28/2009/M [decreto] art. 44 n.º 1 (vigor 2013-03-20). Types 1 and 2 are due a global re-examination
seven years after the title was issued or last updated. -/
def art44_reexamDue (t : EType) (titleOrLastUpdate today : Date) : Bool :=
  t ≠ .t3 && decide (addYears titleOrLastUpdate 7 ≤ today)

/-- Source: DLR 28/2009/M [decreto] art. 44 n.º 4 (vigor 2013-03-20). Re-examination inspections are notified at least
20 days ahead. -/
def art44_noticeOk (noticeDaysAhead : Nat) : Bool := noticeDaysAhead ≥ 20

/-- The re-examination notice (20 days) is twice the ordinary inspection notice of art. 22 n.º 2 (10 days). -/
theorem art44_vs_art22_notice : art44_noticeOk 15 = false ∧ art22_inspectionValid 30 15 = true := by decide

/-! ### Art. 47: inactivity -/

inductive InactivityEffect where
  | lapsed | inspectionBeforeRestart | none
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 47 n.os 2 e 4 (vigor 1900-01-01). Inactivity of three years or more → caducity of
the licence/title; for types 1 and 2, more than one and less than three years → inspection request before restarting. -/
def art47_effect (t : EType) (inactiveSince restart : Date) : InactivityEffect :=
  if addYears inactiveSince 3 ≤ restart then .lapsed
  else if t ≠ .t3 && decide (addYears inactiveSince 1 < restart) then .inspectionBeforeRestart
  else .none

theorem art47_one_year_edge :
    art47_effect .t1 ⟨2020, 3, 1⟩ ⟨2021, 3, 1⟩ = .none ∧
    art47_effect .t1 ⟨2020, 3, 1⟩ ⟨2021, 3, 2⟩ = .inspectionBeforeRestart := by decide

/-! ### Art. 49: precautionary measures -/

/-- Source: DLR 28/2009/M [decreto] art. 49 (vigor 1900-01-01). Suspension, preventive closure or seizure for serious
danger may last at most six months. -/
def art49_measureLawful (seriousDanger : Bool) (months : Nat) : Bool := seriousDanger && months ≤ 6

/-! ### Art. 52: coimas -/

inductive Person where
  | natural | legal
  deriving DecidableEq, Repr

inductive Offence52 where
  /-- n.º 1 a) to e) -/
  | aToE
  /-- n.º 1 f) to m) -/
  | fToM
  /-- n.º 3 (art. 6 n.º 4) -/
  | art6n4
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 52 n.os 1 a 4 (vigor 2013-03-20). Coima frame (min, max) in cents: n.º 1
500–3 700 € (natural) or 1 000–44 000 € (legal); n.º 2 doubles the minimum for a) to e); n.º 3 250–3 700 €;
n.º 4 negligence halves. -/
def art52_frame (p : Person) (o : Offence52) (negligent : Bool) : Cents × Cents :=
  let base : Cents × Cents :=
    match o, p with
    | .art6n4, _ => (25000, 370000)
    | .aToE, .natural => (2 * 50000, 370000)
    | .aToE, .legal => (2 * 100000, 4400000)
    | .fToM, .natural => (50000, 370000)
    | .fToM, .legal => (100000, 4400000)
  if negligent then (base.1 / 2, base.2 / 2) else base

/-- Source: DL 433/1982 [corpo] art. 17 n.os 1 e 2 (vigor 2002-01-01). General maxima: 3 740,98 € (natural person),
44 891,81 € (legal person), in cents. -/
def rgcoMax : Person → Cents
  | .natural => 374098
  | .legal => 4489181

/-- Every frame is non-empty and its maximum is within the general maximum of DL 433/82. -/
theorem art52_within_rgco (p : Person) (o : Offence52) (n : Bool) :
    (art52_frame p o n).1 ≤ (art52_frame p o n).2 ∧ (art52_frame p o n).2 ≤ rgcoMax p := by
  cases p <;> cases o <;> cases n <;> decide

/-- The art. 6 n.º 4 frame does not distinguish legal persons: their maximum is 3 700 €, far below the 44 000 € of n.º 1. -/
theorem art52_n3_flat : art52_frame .legal .art6n4 false = art52_frame .natural .art6n4 false := rfl

/-! ### Art. 53: accessory sanctions -/

inductive Accessory where
  | forfeiture | lossOfSubsidies | suspension | closure
  deriving DecidableEq, Repr

/-- Source: DLR 28/2009/M [decreto] art. 53 n.º 2 (vigor 1900-01-01). Sanctions b), c) and d) last at most two years from
the final conviction; forfeiture a) has no duration. -/
def art53_durationOk (s : Accessory) (months : Nat) : Bool :=
  match s with
  | .forfeiture => true
  | _ => months ≤ 24

/-- Source: DLR 28/2009/M [decreto] art. 53 n.º 3 (vigor 1900-01-01). Sanctions a), b), c) applied to establishments under
autorização prévia are published at the offender's expense. -/
def art53_published (s : Accessory) (underAutorizacaoPrevia : Bool) : Bool :=
  underAutorizacaoPrevia && s ≠ .closure

/-! ### Art. 56: payment -/

/-- Source: DLR 28/2009/M [decreto] art. 56 n.os 1 e 4 (vigor 1900-01-01). Fees and chargeable expenses are paid within
30 days; non-payment in that period extinguishes the procedure. -/
def art56_procedureSurvives (paid : Bool) (daysToPay : Nat) : Bool := paid && daysToPay ≤ 30

end Law.Acts.DLR_28_2009_M.P013
