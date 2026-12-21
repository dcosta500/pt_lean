import Law.Common

/-!
# Portaria 260/2014 (Regulamento do Transporte de Doentes): alvará, vehicle identification, certificates, taxes

## Articles formalized
* [decreto] art. 2 (24 months to adapt ambulances licensed at entry into force; entry into force read from [decreto]
  art. 3, "dia seguinte ao da sua publicação", publication 2014-12-15 as shown in the DB header).
* [anexo] art. 12 (alvará requirements: legal person, seat, capital of at least 5 000 €, object, nine operational duties),
  13 (alvará procedure: documents, correction period of at least 15 working days, unpaid coimas, 60 working days to
  decide, 15 working days to notify, tacit approval, payment of coimas as condition of effectiveness, one year to
  complete), 14 (five-year validity, permanent duties), 15 (revalidation: request at least 60 days before the term,
  60 days to decide or tacit approval, coimas, correction), 16 (fleet manager eligibility),
  19 (livery and inscriptions of ambulances), 21 (acoustic signals), 23 (one stretcher for A1, B, C; 20 cm corridor),
  25 (VDTD livery and inscriptions), 27 (wheelchairs), 28 (access: step, ramps), 33 (certificate: three years,
  revalidation on change of user entity), 34 (certificate request), 35 (revalidation at least 30 days before the term),
  37 n.º 2 (25 % fee for entities exempt from alvará), 50 (old firefighter ambulances' liveries), 53 (transitional
  validity of certificates).

## Modelling choices and readings
* Ambulance types from [anexo] art. 3 n.º 1 (A1, A2, B, C); "Tipo A" covers A1 and A2.
* Working-day periods ("dias úteis", arts. 13 and the correction periods of arts. 15 and 34) are indices on a working-day
  axis (`Nat`); the holiday calendar is outside the text. Art. 15 n.os 1 and 5 and art. 35 n.º 1 say "dias" (not
  "úteis") and are counted in calendar days via `Date.toDays`; this is a modelling choice.
* Year and month periods (art. 13 n.º 9, 14 n.º 1, 33 n.º 4, 53 n.º 3, [decreto] art. 2) use `addMonths`, which clamps
  the day to the end of the target month (the text gives no counting rule).
* "Decorrido o prazo" (art. 13 n.º 7) is read as: the decision deadline day has passed (`start + 60 < now`).
* Judgment facts (financial capacity, adequate premises, homologation, "suscetíveis de dificultar a identificação") are
  `Bool` inputs.
* Art. 19 n.º 7 ("Admitem-se ainda") follows the type B paragraphs and is read as the optional inscriptions of type B;
  types A and C have their own optional list in n.º 4 (without the "Estrela da vida").
* Art. 19 n.º 9 (default height 5–10 cm) applies to every inscription without its own measure (entity names on A, C,
  VDTD; logo; nomenclature). The advertising panel is a size limit (20 × 60 cm), not a letter height.
* Art. 21 n.º 3 "com uma potência de 100w" is read as an exact value; n.º 2 "potência máxima de 40w" as an upper bound.
* Art. 37 n.º 1: the tax table (anexo I) is "ver documento original" in the DB, so the base fees are parameters;
  n.º 2 is encoded exactly (25 %, in units of 10⁻⁵ cent via `Law.scaled`).

## Findings
* Art. 16 n.º 2 (depends on the reading): «satisfaçam uma das seguintes condições» with b) («caso a
  entidade disponha de ambulâncias do Tipo A») and c) («ser Médico ou Enfermeiro, caso a entidade
  disponha de ambulâncias do Tipo C»).
  - If any one alínea whose fleet premise holds is enough (`eligibleLiteral`), an entity with both
    type A and type C ambulances may appoint a fleet manager who satisfies only b) (crew member, not
    a doctor or nurse), while an entity with only type C must appoint a doctor or nurse: adding a
    type A ambulance relaxes the requirement for the type C fleet (`art16_adding_typeA_relaxes`).
  - If every alínea whose premise holds must be met (`eligibleCumulative`), the defect disappears
    (`art16_cumulative_monotone_example`).

## Notes (not findings)
* Art. 16 n.º 2 lists no condition for a fleet that has neither VDTD-only nor type A nor type C ambulances (e.g. type B
  only): under the literal reading nobody qualifies (`art16_typeB_only_nobody`). Type B ambulances serve urgent
  transport ([anexo] art. 3 n.º 5) and art. 16 sits in the chapter on the alvará for non-urgent transport, so this is
  read as out of scope.
* Art. 13 n.os 5 and 6: the final decision can reach the applicant up to 75 working days after the clock starts
  (`art13_latest_notification`).
* Art. 15: a request filed on time (at least 60 days before the term) is decided, or tacitly approved, no later than the
  term when there is no correction (`art15_tacit_by_term`); a correction under n.º 7 restarts nothing in the text, so the
  tacit date may pass the term. Art. 15 n.º 5 counts "sessenta dias" while art. 13 n.º 5 counts "60 dias úteis".
* Art. 34 / 35 set no deadline for the INEM decision on a certificate and no tacit approval (unlike arts. 13 and 15).
* Art. 37 n.º 2 reduces only the fee "prevista para a concessão de certificado de vistoria": read literally, exempt
  entities pay the full revalidation fee (`art37_exempt_revalidation_full`); the anexo I amounts are not in the DB, so the
  practical effect cannot be checked.
* Art. 53: deadlines are not monotone in the issue date: a certificate issued in December 2014 (n.º 2) lasts until
  December 2020, one issued in January 2015 under the old regulation (n.º 3) until January 2020
  (`art53_not_monotone`). A transitional choice. Every 2015 certificate under n.º 3 ends in 2020 in its month of issue
  (`art53_n3_year_2020`), consistent with n.º 2.
* Art. 19 n.º 12 (firefighters' B and C red with white) is a special rule over n.os 1 and 5; art. 50 lets old (acquired
  until 2009-09-28) firefighter type C ambulances use the white/blue livery of type B, and old type A the red/white one
  (`art50_old_typeC_looks_like_B`). Type A and VDTD share the white/red livery (`vdtd_same_livery_as_typeA`); they differ
  in inscriptions.
* Art. 19 n.º 1 c) and n.º 5 c), and art. 25 n.º 1 c), repeat the same reflective band rule.

## Left out
Art. 14 n.os 2–3 and art. 16 n.º 3 (duties without a decidable condition, kept as `Bool` inputs where relevant);
art. 19 n.º 1 c) iii) beyond a count of interruptions; art. 19 n.º 8 / 25 n.º 4 (font); art. 19 n.º 11 (INEM vehicles,
own regulation: an input that removes them from the check); art. 23 n.os 1 and 4; art. 28 n.os 2 and 3 (judgment);
art. 33 n.os 1–3 (competence, sticker).
-/

namespace Law.Acts.Portaria_260_2014.P007

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def eur (n : Int) : Cents := n * 100

/-! ## Vehicle types -/

inductive AmbType | A1 | A2 | B | C
  deriving DecidableEq, Repr

def AmbType.isA : AmbType → Bool
  | .A1 | .A2 => true
  | _ => false

inductive Vehicle | amb (t : AmbType) | vdtd
  deriving DecidableEq, Repr

/-! ## [decreto] art. 2 -/

/-- Source: Portaria 260/2014 [decreto] art. 3 (vigor 1900-01-01). Entry into force: the day after publication
(2014-12-15, from the DB header). -/
def entryIntoForce : Date := Date.addDays ⟨2014, 12, 15⟩ 1

/-- Source: Portaria 260/2014 [decreto] art. 2 (vigor 1900-01-01). Ambulances licensed at entry into force must be
adapted and reclassified within twenty-four months. -/
def art2_adaptationDeadline : Date := addMonths entryIntoForce 24

/-- Source: Portaria 260/2014 [decreto] art. 2 (vigor 1900-01-01). An ambulance licensed at entry into force is in
breach on `today` iff it is not adapted and the 24-month period has passed. -/
def art2_inBreach (licensedAtEntry adapted : Bool) (today : Date) : Bool :=
  licensedAtEntry && !adapted && decide (art2_adaptationDeadline < today)

theorem art2_deadline_value : art2_adaptationDeadline = ⟨2016, 12, 16⟩ := by decide

/-! ## [anexo] art. 12 — alvará requirements -/

structure Applicant where
  legalPerson : Bool
  seatInPortugal : Bool
  financialCapacity : Bool          -- judgment ("capacidade financeira necessária")
  shareCapital : Cents
  objectIsPatientTransport : Bool
  deriving Repr

/-- Source: Portaria 260/2014 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Legal person with seat in Portugal, financial
capacity, share capital of at least 5 000 € and patient transport as corporate object. -/
def art12_n1 (a : Applicant) : Bool :=
  a.legalPerson && a.seatInPortugal && a.financialCapacity &&
  decide (eur 5000 ≤ a.shareCapital) && a.objectIsPatientTransport

/-- The nine operational duties of art. 12 n.º 2 a) to i) (judgment facts). -/
structure Operations where
  premises : Bool            -- a)
  adminSupport : Bool        -- b)
  parking : Bool             -- c)
  disinfection : Bool        -- d) own means or outsourced
  permanentService : Bool    -- e)
  crewSpace : Bool           -- f)
  uniformRules : Bool        -- g)
  fleetManager : Bool        -- h)
  liabilityInsurance : Bool  -- i)
  deriving Repr

/-- Source: Portaria 260/2014 [anexo] art. 12 n.º 2 (vigor 1900-01-01). All nine operational duties hold. -/
def art12_n2 (o : Operations) : Bool :=
  o.premises && o.adminSupport && o.parking && o.disinfection && o.permanentService &&
  o.crewSpace && o.uniformRules && o.fleetManager && o.liabilityInsurance

/-- Source: Portaria 260/2014 [anexo] art. 12 (vigor 1900-01-01). All alvará requirements. -/
def art12_requirements (a : Applicant) (o : Operations) : Bool := art12_n1 a && art12_n2 o

theorem art12_capital_threshold (a : Applicant) (h : art12_n1 a = true) : 500000 ≤ a.shareCapital := by
  simp only [art12_n1, eur, Bool.and_eq_true, decide_eq_true_eq] at h
  have := h.1.1.2
  unfold Cents at *
  omega

/-! ## [anexo] art. 13 — alvará procedure (working-day axis) -/

/-- Documents of art. 13 n.º 2 a) to f). -/
structure AlvaraDocs where
  incorporation : Bool
  taxAndSocialSecurity : Bool
  managersRecords : Bool
  fleetManagerRecord : Bool
  uniformRules : Bool
  premisesAndServices : Bool
  deriving Repr

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The request carries all listed documents. -/
def art13_docsComplete (d : AlvaraDocs) : Bool :=
  d.incorporation && d.taxAndSocialSecurity && d.managersRecords && d.fleetManagerRecord &&
  d.uniformRules && d.premisesAndServices

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The correction period fixed by INEM may not be
below 15 working days. Also art. 15 n.º 7 and art. 34 n.º 6. -/
def correctionPeriodLawful (p : Nat) : Bool := decide (15 ≤ p)

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 4 (vigor 1900-01-01). The correction regime applies when the request
is deficient, or when a final INEM coima is unpaid and no proof of payment was filed. Same rule in art. 15 n.º 8 and
art. 34 n.º 7. -/
def needsCorrection (deficient unpaidFinalCoima proofOfPayment : Bool) : Bool :=
  deficient || (unpaidFinalCoima && !proofOfPayment)

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Working day from which the decision period runs:
receipt of the request, or receipt of the requested elements if made within the period; `none` = refusal
("sob pena de indeferimento"). -/
def art13_clockStart (receivedWD : Nat) (needs : Bool) (notifiedWD period : Nat) (correctedAt : Option Nat) :
    Option Nat :=
  if !needs then some receivedWD
  else match correctedAt with
    | some c => if c ≤ notifiedWD + period then some c else none
    | none => none

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 5 (vigor 1900-01-01). INEM decides within 60 working days. -/
def art13_decisionDeadline (startWD : Nat) : Nat := startWD + 60

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 6 (vigor 1900-01-01). The final decision is notified within at most
15 working days. -/
def art13_notificationDeadline (decisionWD : Nat) : Nat := decisionWD + 15

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 7 (vigor 1900-01-01). Tacit approval once the 60-working-day period has
elapsed without a final decision. -/
def art13_tacitlyGranted (startWD nowWD : Nat) (decided : Bool) : Bool :=
  !decided && decide (art13_decisionDeadline startWD < nowWD)

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 8 (vigor 1900-01-01). A grant (express or tacit) is effective only if
no coimas are outstanding. Same rule for revalidation in art. 15 n.º 6. -/
def grantEffective (granted coimasOutstanding : Bool) : Bool := granted && !coimasOutstanding

/-- Source: Portaria 260/2014 [anexo] art. 13 n.º 9 (vigor 1900-01-01). After authorization, at most one year to prove
the requirements, register entity/crews/fleet/manager and certify and license the vehicles. -/
def art13_completionDeadline (authorized : Date) : Date := addMonths authorized 12

theorem art13_latest_notification (s : Nat) :
    art13_notificationDeadline (art13_decisionDeadline s) = s + 75 := by
  simp [art13_notificationDeadline, art13_decisionDeadline]

theorem art13_unpaid_coima_triggers (deficient : Bool) :
    needsCorrection deficient true false = true := by cases deficient <;> rfl

/-! ## [anexo] arts. 14 and 15 — validity and revalidation of the alvará -/

/-- Source: Portaria 260/2014 [anexo] art. 14 n.º 1 (vigor 1900-01-01). The alvará is valid for five years from issue. -/
def art14_expiry (issued : Date) : Date := addMonths issued 60

/-- Source: Portaria 260/2014 [anexo] art. 14 n.os 2 a 4 (vigor 1900-01-01). Standing duties of the holder: registers
kept up to date with INEM, filed at the seat, and the art. 12 requirements met permanently. -/
def art14_inGoodStanding (registersUpdated filedAtSeat : Bool) (a : Applicant) (o : Operations) : Bool :=
  registersUpdated && filedAtSeat && art12_requirements a o

/-- Source: Portaria 260/2014 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Revalidation requested at least sixty days before
the term; otherwise the alvará lapses. -/
def art15_timely (request expiry : Date) : Bool := decide (request.toDays + 60 ≤ expiry.toDays)

/-- Source: Portaria 260/2014 [anexo] art. 15 n.º 5 (vigor 1900-01-01). INEM decides within sixty days of the request, or
the request is tacitly approved (calendar days). -/
def art15_tacitDay (request : Date) : Nat := request.toDays + 60

/-- Source: Portaria 260/2014 [anexo] art. 15 n.os 3, 4 e 6 (vigor 1900-01-01). Revalidation outcome: lapse if late;
otherwise granted (express or tacit) when registers are updated, the audit passed, and effective only with coimas paid. -/
def art15_revalidated (request expiry : Date) (registersUpdated auditOk granted coimasOutstanding : Bool) : Bool :=
  art15_timely request expiry && registersUpdated && auditOk && grantEffective granted coimasOutstanding

theorem art15_tacit_by_term (request expiry : Date) (h : art15_timely request expiry = true) :
    art15_tacitDay request ≤ expiry.toDays := by
  simp [art15_timely] at h; simp [art15_tacitDay]; omega

theorem art15_late_lapses (request expiry : Date) (h : art15_timely request expiry = false)
    (r a g c : Bool) : art15_revalidated request expiry r a g c = false := by
  simp [art15_revalidated, h]

/-! ## [anexo] art. 16 — fleet manager -/

structure Fleet where
  vdtd : Bool
  typeA : Bool
  typeB : Bool
  typeC : Bool
  deriving DecidableEq, Repr

structure Candidate where
  worksAtEntity : Bool
  yearsFleetMgmt : Nat
  socorroCrew : Bool       -- tripulante de ambulância de socorro
  doctorOrNurse : Bool
  deriving Repr

def Fleet.onlyVDTD (f : Fleet) : Bool := f.vdtd && !f.typeA && !f.typeB && !f.typeC

/-- Source: Portaria 260/2014 [anexo] art. 16 n.os 2 e 4 (vigor 1900-01-01). Literal reading: the candidate works at the
entity and satisfies one of a), b), c), each applicable only under its fleet premise; n.º 2 does not apply to entities
covered by Lei 12/97 (`lei12_97`). -/
def eligibleLiteral (lei12_97 : Bool) (f : Fleet) (c : Candidate) : Bool :=
  lei12_97 ||
  (c.worksAtEntity && decide (3 ≤ c.yearsFleetMgmt) &&
    ((f.onlyVDTD) || (f.typeA && c.socorroCrew) || (f.typeC && c.doctorOrNurse)))

/-- Alternative (cumulative) reading of art. 16 n.º 2: every alínea whose premise holds must be met, and at least one
premise must hold. Used only for comparison. -/
def eligibleCumulative (lei12_97 : Bool) (f : Fleet) (c : Candidate) : Bool :=
  lei12_97 ||
  (c.worksAtEntity && decide (3 ≤ c.yearsFleetMgmt) &&
    (f.onlyVDTD || f.typeA || f.typeC) &&
    (!f.typeA || c.socorroCrew) && (!f.typeC || c.doctorOrNurse))

/-- Finding (depends on the reading): if one alínea is enough, a type C fleet must appoint a doctor
or nurse, but the same fleet plus a type A ambulance may appoint a crew member who is neither. Under
`eligibleCumulative` it may not. -/
theorem art16_adding_typeA_relaxes :
    let c : Candidate := ⟨true, 3, true, false⟩
    eligibleLiteral false ⟨false, false, false, true⟩ c = false ∧
    eligibleLiteral false ⟨false, true, false, true⟩ c = true := by decide

theorem art16_cumulative_monotone_example :
    let c : Candidate := ⟨true, 3, true, false⟩
    eligibleCumulative false ⟨false, true, false, true⟩ c = false := by decide

/-- Under the literal reading, a C-only fleet needs a doctor or nurse. -/
theorem art16_typeC_needs_doctor (c : Candidate) (h : eligibleLiteral false ⟨false, false, false, true⟩ c = true) :
    c.doctorOrNurse = true := by
  simp [eligibleLiteral, Fleet.onlyVDTD] at h; exact h.2

theorem art16_typeB_only_nobody (c : Candidate) :
    eligibleLiteral false ⟨false, false, true, false⟩ c = false := by
  simp [eligibleLiteral, Fleet.onlyVDTD]

/-! ## [anexo] arts. 19, 25, 50 — livery and inscriptions -/

inductive Colour | white | red | blue
  deriving DecidableEq, Repr

/-- Body colour and colour of stripes and inscriptions. -/
structure Livery where
  body : Colour
  stripes : Colour
  deriving DecidableEq, Repr

def cutoff2009 : Date := ⟨2009, 9, 28⟩

/-- Source: Portaria 260/2014 [anexo] art. 19 n.os 1, 5 e 12 (vigor 2018-04-07). Livery required by art. 19: A and C
white/red, B white/blue; firefighters' B and C red/white. -/
def art19_livery (t : AmbType) (firefighters : Bool) : Livery :=
  match t, firefighters with
  | .B, true | .C, true => ⟨.red, .white⟩
  | .B, false => ⟨.white, .blue⟩
  | _, _ => ⟨.white, .red⟩

/-- Source: Portaria 260/2014 [anexo] art. 50 (vigor 1900-01-01). Firefighters' ambulances acquired until 2009-09-28 may
also use the exceptional livery: B and C white/blue, A red/white. -/
def art50_exceptional (t : AmbType) (firefighters : Bool) (acquired : Date) : Option Livery :=
  if firefighters && decide (acquired ≤ cutoff2009) then
    match t with
    | .B | .C => some ⟨.white, .blue⟩
    | _ => some ⟨.red, .white⟩
  else none

/-- Source: Portaria 260/2014 [anexo] art. 19 n.º 1 a), b), n.º 5 a), b), n.º 12 (vigor 2018-04-07). A livery is lawful
for an ambulance if it is the art. 19 livery or the art. 50 exception. -/
def liveryLawful (t : AmbType) (firefighters : Bool) (acquired : Date) (l : Livery) : Bool :=
  l == art19_livery t firefighters || art50_exceptional t firefighters acquired == some l

/-- Source: Portaria 260/2014 [anexo] art. 25 n.º 1 a), b) (vigor 1900-01-01). VDTD livery: white, red stripes. -/
def art25_livery : Livery := ⟨.white, .red⟩

theorem vdtd_same_livery_as_typeA : art25_livery = art19_livery .A1 false ∧ art25_livery = art19_livery .A2 false :=
  ⟨rfl, rfl⟩

theorem art50_old_typeC_looks_like_B :
    liveryLawful .C true ⟨2009, 1, 1⟩ (art19_livery .B false) = true ∧
    liveryLawful .C true ⟨2010, 1, 1⟩ (art19_livery .B false) = false := by decide

/-- Source: Portaria 260/2014 [anexo] art. 19 n.º 1 c) (vigor 2018-04-07). Reflective band: lateral and rear 10–15 cm;
front (from the cab doors forward) may narrow down to 5 cm; interrupted at most once per cab door (besides vehicle
components). Same rule in n.º 5 c) (type B) and art. 25 n.º 1 c) (VDTD). -/
def bandOk (lateralCm frontCm interruptionsPerCabDoor : Nat) : Bool :=
  decide (10 ≤ lateralCm ∧ lateralCm ≤ 15 ∧ 5 ≤ frontCm ∧ frontCm ≤ lateralCm ∧ interruptionsPerCabDoor ≤ 1)

/-- Source: Portaria 260/2014 [anexo] art. 25 n.º 1 c) (vigor 1900-01-01). VDTD reflective band (same rule as art. 19). -/
def vdtdBandOk (lateralCm frontCm interruptionsPerCabDoor : Nat) : Bool := bandOk lateralCm frontCm interruptionsPerCabDoor

inductive Inscription
  | ambulancia          -- "AMBULÂNCIA" (A, C)
  | tdnuRoof            -- "TRANSPORTE DE DOENTES NÃO URGENTES" on roof (A)
  | tdRoof              -- "TRANSPORTE DE DOENTES" on roof (C)
  | ambulanciaEmergencia -- (B)
  | num112              -- (B)
  | entityNameRoof      -- (B)
  | entityNameDoors
  | logo
  | nomenclature
  | estrelaVida         -- (B, INEM authorization)
  | tdnuFront           -- "TRANSPORTE DE DOENTES NÃO URGENTES" front/rear (VDTD)
  deriving DecidableEq, Repr

/-- Source: Portaria 260/2014 [anexo] art. 19 n.os 2, 3, 6 e 9 (vigor 2018-04-07). Allowed letter-height range (cm) of an
inscription on an ambulance; `none` = not admitted on that type. Unmeasured inscriptions take 5–10 cm (n.º 9). -/
def art19_height (t : AmbType) : Inscription → Option (Nat × Nat)
  | .ambulancia => if t == .B then none else some (13, 15)
  | .tdnuRoof => if t.isA then some (10, 15) else none
  | .tdRoof => if t == .C then some (10, 15) else none
  | .ambulanciaEmergencia => if t == .B then some (10, 15) else none
  | .num112 => if t == .B then some (10, 20) else none
  | .entityNameRoof => if t == .B then some (10, 10) else none
  | .entityNameDoors => some (5, 10)
  | .logo => some (5, 10)
  | .nomenclature => some (5, 10)
  | .estrelaVida => if t == .B then some (5, 10) else none
  | .tdnuFront => none

/-- Source: Portaria 260/2014 [anexo] art. 19 n.os 2, 3 e 6 (vigor 2018-04-07). Mandatory inscriptions per type. -/
def art19_mandatory : AmbType → List Inscription
  | .B => [.ambulanciaEmergencia, .num112, .entityNameRoof, .entityNameDoors]
  | .C => [.ambulancia, .tdRoof, .entityNameDoors]
  | _ => [.ambulancia, .tdnuRoof, .entityNameDoors]

/-- Source: Portaria 260/2014 [anexo] art. 25 n.os 2, 3 e 5 (vigor 1900-01-01). VDTD letter heights; `none` = not
admitted. -/
def art25_height : Inscription → Option (Nat × Nat)
  | .tdnuFront => some (10, 15)
  | .entityNameDoors => some (5, 10)
  | .logo => some (5, 10)
  | .nomenclature => some (5, 10)
  | _ => none

/-- Source: Portaria 260/2014 [anexo] art. 19 n.º 4 c) (vigor 2018-04-07). Advertising panel at most 20 cm high and 60 cm
wide (also n.º 7 d) and art. 25 n.º 3 c)). -/
def adPanelOk (hCm wCm : Nat) : Bool := decide (hCm ≤ 20 ∧ wCm ≤ 60)

/-- Source: Portaria 260/2014 [anexo] art. 19 n.os 7 a) e 10 (vigor 2018-04-07). One inscription is lawful on an
ambulance: admitted for the type, letter height in range, "Estrela da vida" only with INEM authorization, and nothing
that hinders identification (judgment input). -/
def art19_inscriptionOk (t : AmbType) (i : Inscription) (hCm : Nat) (inemAuth hinders : Bool) : Bool :=
  !hinders && (i != .estrelaVida || inemAuth) &&
  match art19_height t i with
  | some (lo, hi) => decide (lo ≤ hCm ∧ hCm ≤ hi)
  | none => false

/-- Source: Portaria 260/2014 [anexo] art. 25 n.º 6 (vigor 1900-01-01). One VDTD inscription is lawful. -/
def art25_inscriptionOk (i : Inscription) (hCm : Nat) (hinders : Bool) : Bool :=
  !hinders &&
  match art25_height i with
  | some (lo, hi) => decide (lo ≤ hCm ∧ hCm ≤ hi)
  | none => false

/-- Every admitted height range is non-empty, and every mandatory inscription is admitted. -/
theorem art19_ranges_consistent :
    ∀ t : AmbType, ∀ i : Inscription, ∀ lo hi, art19_height t i = some (lo, hi) → lo ≤ hi := by
  intro t i lo hi h
  cases t <;> cases i <;> simp [art19_height, AmbType.isA] at h <;> omega

theorem art19_mandatory_admitted :
    ∀ t : AmbType, (art19_mandatory t).all (fun i => (art19_height t i).isSome) = true := by
  intro t; cases t <;> decide

/-! ## [anexo] art. 21 — acoustic signals -/

/-- Source: Portaria 260/2014 [anexo] art. 21 (vigor 1900-01-01). Acoustic signal configuration lawful: A and C none,
except firefighters / Portuguese Red Cross (at least two tones, at most 40 W); B at least two tones, 100 W. `tones = 0`
means no acoustic signal. -/
def art21_ok (t : AmbType) (civilProtection : Bool) (tones watts : Nat) : Bool :=
  match t with
  | .B => decide (2 ≤ tones ∧ watts = 100)
  | _ => if civilProtection then decide (2 ≤ tones ∧ watts ≤ 40) else decide (tones = 0)

theorem art21_typeB_louder (t : AmbType) (cp : Bool) (n w : Nat) (ht : t ≠ .B) (h : art21_ok t cp n w = true)
    (hpos : 0 < n) : w < 100 := by
  cases t <;> cases cp <;> simp_all [art21_ok] <;> omega

/-! ## [anexo] art. 23 — patient compartment -/

/-- Source: Portaria 260/2014 [anexo] art. 23 n.os 2, 3 e 5 (vigor 1900-01-01). A1, B and C carry at most one stretcher;
in B and C it must be laterally movable to the central axis; central corridor of at least 20 cm. -/
def art23_ok (t : AmbType) (stretchers corridorCm : Nat) (laterallyMovable : Bool) : Bool :=
  decide (20 ≤ corridorCm) &&
  (t == .A2 || decide (stretchers ≤ 1)) &&
  ((t != .B && t != .C) || stretchers == 0 || laterallyMovable)

/-! ## [anexo] arts. 27 and 28 — wheelchairs and access -/

/-- Source: Portaria 260/2014 [anexo] art. 27 (vigor 1900-01-01). Wheelchair transport is allowed only in A2 ambulances
and VDTD adapted and licensed for it, up to 3 chairs, with homologated chairs and headrests and one homologated fixing
system and seat belt per authorized chair; otherwise the patient travels on the vehicle seat (`false`). -/
def art27_wheelchairOk (v : Vehicle) (adaptedLicensed : Bool) (chairs authorized fixings : Nat)
    (homologated : Bool) : Bool :=
  (v == .amb .A2 || v == .vdtd) && adaptedLicensed && decide (chairs ≤ authorized ∧ authorized ≤ 3) &&
  homologated && decide (fixings = authorized)

theorem art27_at_most_three (v : Vehicle) (a : Bool) (c n f : Nat) (h : Bool)
    (hok : art27_wheelchairOk v a c n f h = true) : c ≤ 3 := by
  simp [art27_wheelchairOk] at hok; omega

/-- Source: Portaria 260/2014 [anexo] art. 28 n.º 1 (vigor 1900-01-01). An extra retractable, non-slip step is required
when the step of the patient compartment is more than 40 cm above the ground. -/
def art28_stepRequired (heightCm : Nat) : Bool := decide (40 < heightCm)

/-- Source: Portaria 260/2014 [anexo] art. 28 n.os 4 e 5 (vigor 1900-01-01). Wheelchair-adapted VDTD: central corridor
≥ 20 cm and rear ramp or lift ≤ 30°; wheelchair-adapted A2: ramp ≤ 30° stowed under the floor when unused. -/
def art28_wheelchairAccessOk (v : Vehicle) (corridorCm slopeDeg : Nat) (stowedUnderFloor : Bool) : Bool :=
  match v with
  | .vdtd => decide (20 ≤ corridorCm ∧ slopeDeg ≤ 30)
  | .amb .A2 => decide (slopeDeg ≤ 30) && stowedUnderFloor
  | _ => false

/-! ## [anexo] arts. 33 to 35 — vehicle certificate -/

/-- Source: Portaria 260/2014 [anexo] art. 33 n.º 4 (vigor 1900-01-01). The certificate is valid for 3 years from issue
and must be revalidated whenever the user entity changes. -/
def art33_valid (issued today : Date) (userEntityChanged : Bool) : Bool :=
  !userEntityChanged && decide (today < addMonths issued 36)

/-- Documents of art. 34 n.º 2. -/
structure CertDocs where
  dua : Bool
  inspection : Bool
  insurance : Bool
  liabilityInsurance : Bool
  deriving Repr

/-- Source: Portaria 260/2014 [anexo] art. 34 n.os 2 a 5 (vigor 1900-01-01). The certificate may be issued when the four
documents are valid, the technical inspection found the vehicle compliant, and the entity's registers (non-exempt) or
mandatory communications (exempt from alvará) are updated. -/
def art34_grantable (d : CertDocs) (inspectionOk exemptFromAlvara registersUpdated communicationsUpdated : Bool) : Bool :=
  d.dua && d.inspection && d.insurance && d.liabilityInsurance && inspectionOk &&
  (if exemptFromAlvara then communicationsUpdated else registersUpdated)

/-- Source: Portaria 260/2014 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Certificate revalidation must be requested at
least thirty days before the term, otherwise it lapses. -/
def art35_timely (request expiry : Date) : Bool := decide (request.toDays + 30 ≤ expiry.toDays)

/-! ## [anexo] art. 37 — fees -/

inductive FeeKind | alvaraConcession | alvaraRevalidation | certConcession | certRevalidation
  deriving DecidableEq, Repr

/-- Source: Portaria 260/2014 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Fee due, in units of 10⁻⁵ cent: entities exempt
from alvará under Lei 12/97 pay 25 % of the certificate-concession fee; otherwise the anexo I fee (`base`, a parameter:
the table is not in the DB) is due in full. -/
def art37_fee (exempt : Bool) (k : FeeKind) (base : Cents) : Int :=
  if exempt && k == .certConcession then scaled base 25000 else scaled base 100000

theorem art37_exempt_pays_quarter (base : Cents) :
    4 * art37_fee true .certConcession base = art37_fee false .certConcession base := by
  simp [art37_fee, scaled]; omega

theorem art37_exempt_revalidation_full (base : Cents) :
    art37_fee true .certRevalidation base = art37_fee false .certRevalidation base := by
  simp [art37_fee]

/-! ## [anexo] art. 53 — transitional validity of certificates -/

/-- Source: Portaria 260/2014 [anexo] art. 53 (vigor 2018-04-07). (year, month) by which a certificate must be
revalidated: issued up to 2011-12-31 → 2019, issued 2012-01-01..2014-12-31 → 2020, in the month of issue; ambulance
certificates issued in 2015 under Portaria 1147/2001 → 60 months from issue. `none` = general regime (art. 33). -/
def art53_deadline (issued : Date) (ambulanceOldReg2015 : Bool) : Option (Nat × Nat) :=
  if issued ≤ ⟨2011, 12, 31⟩ then some (2019, issued.m)
  else if issued ≤ ⟨2014, 12, 31⟩ then some (2020, issued.m)
  else if issued.y = 2015 && ambulanceOldReg2015 then
    let e := addMonths issued 60
    some (e.y, e.m)
  else none

theorem art53_n3_year_2020 (t : Date) (hy : t.y = 2015) (hm1 : 1 ≤ t.m) (hm2 : t.m ≤ 12) :
    art53_deadline t true = some (2020, t.m) := by
  have h1 : ¬ t ≤ ⟨2011, 12, 31⟩ := by
    show ¬ t.key ≤ _; simp [Date.key]; omega
  have h2 : ¬ t ≤ ⟨2014, 12, 31⟩ := by
    show ¬ t.key ≤ _; simp [Date.key]; omega
  simp only [art53_deadline, h1, h2, if_false, hy, addMonths]
  simp
  omega

theorem art53_not_monotone :
    art53_deadline ⟨2014, 12, 20⟩ false = some (2020, 12) ∧
    art53_deadline ⟨2015, 1, 10⟩ true = some (2020, 1) := by decide

end Law.Acts.Portaria_260_2014.P007
