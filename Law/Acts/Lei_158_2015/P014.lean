import Law.Common

/-!
# Lei 158/2015 (mutual recognition of criminal judgments in the EU), Título III, selected articles

## Articles formalized
* 36 (motivos de recusa do reconhecimento e da fiscalização of probation measures and alternative sanctions):
  the eleven grounds of n.º 1, the 30-60 day correction period of n.º 1 a), the in-absentia exceptions of
  n.º 1 h) i)-iii), the six-month floor of n.º 1 j), the fiscal-matters restriction of n.º 2, the
  exceptional-only refusal for partly-domestic offences (n.º 3), the duty to consult the issuing State before
  refusing on a), b), c), h), i), j), k) (n.º 4), and the supervise-by-agreement override of n.º 5.
* 37 (prazos): decision within 60 days of receipt of the judgment with the certificate; late decision only in
  exceptional circumstances with immediate notice to the issuing State.
* 42 n.º 3-4: means of notification (formulário-tipo of anexo IV for n.º 1 a), b) and n.º 2; any written-record
  means for n.º 1 c)).
* 47: entry into force 90 days after publication (DR of 2015-09-17).

## Modelling choices and readings
* Judgment facts (certificate incomplete, ne bis in idem, immunity, age-based non-responsibility, exceptional
  circumstances, ...) are `Bool` inputs; the criteria of art. 3 n.º 2 and art. 35 n.º 1-2 (cited in n.º 1 b)) are
  one `Bool` input, since they are outside this batch.
* n.º 1 reads "recusa" (mandatory). The outcome is `recognise`, `refuse`, or `superviseOnly` (n.º 5: by agreement
  with the issuing State, supervision without the art. 40 n.º 2 a)-c) decisions).
* n.º 1 j): duration is given as completed months; "inferior a seis meses" ⇔ fewer than 6 completed months.
* n.º 1 k) literally covers offences committed "na totalidade, em grande parte ou no essencial" in Portugal, but
  n.º 3 regulates k)-based decisions for offences committed "em parte". Read together: k) applies to wholly/largely
  domestic offences, and to partly domestic ones only in exceptional circumstances (`groundK`). This is a drafting
  oddity, not a finding (the effect is fully settled by n.º 3).
* n.º 2 is read as excluding ground d) when the only gap in double criminality is that Portuguese law does not
  impose the same type of tax/customs/exchange rules (`groundD`).
* 37: the 60 days are calendar days counted from the receipt (`Date.addDays`). Note (not a finding): if the
  correction period of 36 n.º 1 a) (at least 30 days) is fixed after day 30, it necessarily ends after the 60-day
  decision deadline (`correction_after_day30_overruns`), so the case falls into the exceptional regime of 37 n.º 2.
  The authority can avoid this by acting by day 30, so nothing in the law is contradictory.
* 47: "90 dias após a data da sua publicação" is read as publication date + 90 calendar days.
* DB artefact: arts. 37, 40, 41, 42, 47 show vigor 1900-01-01; art. 36 shows 2019-10-12.

## Findings
None.

## Left out (triaged)
* 40 (competence for subsequent decisions, Portuguese law applies): organisational.
* 41 (information duties towards the issuing State): organisational.
* 42 n.º 1, 2 and 5 (what must be notified, videoconference hearing): procedural duties with no decidable condition;
  only the means of notification (n.º 3-4) is encoded.
-/

namespace Law.Acts.Lei_158_2015.P014

open Law

/-! ## Article 36 -/

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 1 a) (vigor 2019-10-12). Correction period for an incomplete or
mismatched certificate: "prazo razoável, entre 30 a 60 dias". -/
def correctionPeriodValid (days : Nat) : Bool := 30 ≤ days && days ≤ 60

/-- Territorial link of the offence to Portugal (art. 36 n.º 1 k) and n.º 3). -/
inductive TerritorialLink
  | none | partly | largely | wholly
  deriving DecidableEq, Repr

/-- Facts relevant to the refusal grounds of art. 36 n.º 1. -/
structure RefusalFacts where
  /-- a): certificate incomplete or manifestly not matching the judgment. -/
  certDefective : Bool
  /-- a): completed or corrected within the period fixed by the Portuguese authority. -/
  certCorrectedInTime : Bool
  /-- b): criteria of art. 3 n.º 2 or art. 35 n.º 1-2 not met. -/
  criteriaNotMet : Bool
  /-- c): recognition contrary to ne bis in idem. -/
  neBisInIdem : Bool
  /-- d): facts are not an offence under Portuguese law. -/
  notOffenceInPT : Bool
  /-- n.º 2: tax/customs/exchange matter. -/
  fiscalMatter : Bool
  /-- n.º 2: the only gap is that Portuguese law lacks the same type of tax/customs/exchange rules. -/
  onlyFiscalRegimeDiffers : Bool
  /-- e): penalty time-barred under Portuguese law. -/
  timeBarred : Bool
  /-- e): facts within Portuguese jurisdiction. -/
  ptJurisdiction : Bool
  /-- f): immunity under Portuguese law preventing supervision. -/
  immunity : Bool
  /-- g): not criminally responsible because of age under Portuguese law. -/
  underAge : Bool
  /-- h): person absent from the trial (per the certificate). -/
  absentAtTrial : Bool
  /-- h) i): timely personally summoned or officially informed, and warned of a decision in absentia. -/
  summonedAndWarned : Bool
  /-- h) ii): aware of the trial, mandated a defender and was effectively represented. -/
  representedByDefender : Bool
  /-- h) iii): served, informed of the right to retrial/appeal, and waived or let the time limit pass. -/
  waivedRetrial : Bool
  /-- i): medical-therapeutic measure whose supervision Portugal cannot assume (despite art. 39). -/
  medicalNotAssumable : Bool
  /-- j): duration of the measure/sanction in completed months. -/
  durationMonths : Nat
  /-- k): territorial link of the offence to Portugal. -/
  territory : TerritorialLink
  /-- n.º 3: exceptional circumstances (conduct largely or essentially in the issuing State). -/
  exceptional : Bool

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 1 d) (vigor 2019-10-12). Ground d), restricted by n.º 2: no
refusal merely because Portuguese law lacks the same type of tax, customs or exchange rules. -/
def groundD (f : RefusalFacts) : Bool :=
  f.notOffenceInPT && !(f.fiscalMatter && f.onlyFiscalRegimeDiffers)

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 1 h) (vigor 2019-10-12). Absence at trial is a ground unless one
of the exceptions i), ii) or iii) is attested in the certificate. -/
def groundH (f : RefusalFacts) : Bool :=
  f.absentAtTrial && !(f.summonedAndWarned || f.representedByDefender || f.waivedRetrial)

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 1 j) (vigor 2019-10-12). Duration "inferior a seis meses". -/
def groundJ (f : RefusalFacts) : Bool := decide (f.durationMonths < 6)

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 1 k) (vigor 2019-10-12). Offence wholly or largely domestic;
with n.º 3, a partly domestic offence only case by case in exceptional circumstances. -/
def groundK (f : RefusalFacts) : Bool :=
  match f.territory with
  | .wholly | .largely => true
  | .partly => f.exceptional
  | .none => false

/-- The refusal grounds of art. 36 n.º 1. -/
inductive Ground
  | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 1 (vigor 2019-10-12). Which grounds of refusal hold. -/
def groundHolds (f : RefusalFacts) : Ground → Bool
  | .a => f.certDefective && !f.certCorrectedInTime
  | .b => f.criteriaNotMet
  | .c => f.neBisInIdem
  | .d => groundD f
  | .e => f.timeBarred && f.ptJurisdiction
  | .f => f.immunity
  | .g => f.underAge
  | .h => groundH f
  | .i => f.medicalNotAssumable
  | .j => groundJ f
  | .k => groundK f

def allGrounds : List Ground := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k]

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 4 (vigor 2019-10-12). Grounds on which the issuing State must be
consulted before refusing. -/
def needsConsultation : Ground → Bool
  | .a | .b | .c | .h | .i | .j | .k => true
  | .d | .e | .f | .g => false

/-- Outcome of the recognition decision. -/
inductive Outcome
  | recognise
  | refuse
  /-- n.º 5: supervision by agreement, without the art. 40 n.º 2 a)-c) decisions. -/
  | superviseOnly
  deriving DecidableEq, Repr

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 1 (vigor 2019-10-12). Mandatory refusal if any ground holds;
n.º 5: by common agreement with the issuing State, supervision may go ahead without the subsequent decisions. -/
def outcome (f : RefusalFacts) (agreementN5 : Bool) : Outcome :=
  if allGrounds.any (groundHolds f) then
    if agreementN5 then .superviseOnly else .refuse
  else .recognise

/-- Source: Lei 158/2015 [decreto] art. 36 n.º 4 (vigor 2019-10-12). A refusal on a ground is procedurally
regular iff the ground `gr` holds and, where n.º 4 requires it, the issuing State was consulted first. -/
def refusalRegular (f : RefusalFacts) (gr : Ground) (consulted : Bool) : Bool :=
  groundHolds f gr && (!needsConsultation gr || consulted)

/-- n.º 2 has teeth: a fiscal case whose only gap is the tax regime can never be refused on ground d). -/
theorem fiscal_never_ground_d (f : RefusalFacts) (h1 : f.fiscalMatter = true)
    (h2 : f.onlyFiscalRegimeDiffers = true) : groundD f = false := by
  simp [groundD, h1, h2]

/-- Any one of the three exceptions of h) i)-iii) suffices to defeat ground h). -/
theorem h_exception_defeats (f : RefusalFacts)
    (h : f.summonedAndWarned = true ∨ f.representedByDefender = true ∨ f.waivedRetrial = true) :
    groundH f = false := by
  rcases h with h | h | h <;> simp [groundH, h]

/-- Cliff at six months: 5 completed months is a ground, 6 is not. -/
theorem j_cliff (f : RefusalFacts) : groundJ f = true ↔ f.durationMonths ≤ 5 := by
  simp [groundJ]; omega

/-- A partly domestic offence is a k) ground only in exceptional circumstances (n.º 3). -/
theorem k_partly_needs_exceptional (f : RefusalFacts) (h : f.territory = .partly) :
    groundK f = f.exceptional := by
  simp [groundK, h]

/-- Grounds d), e), f), g) may be invoked without prior consultation; the others may not. -/
theorem consultation_split :
    (allGrounds.filter (fun gr => !needsConsultation gr)) = [.d, .e, .f, .g] := by decide

/-- With no ground, the outcome is always recognition, whatever the n.º 5 agreement. -/
theorem no_ground_recognise (f : RefusalFacts) (ag : Bool)
    (h : ∀ gr, groundHolds f gr = false) : outcome f ag = .recognise := by
  have : allGrounds.any (groundHolds f) = false := by
    simp [allGrounds, h]
  simp [outcome, this]

/-! ## Article 37 -/

/-- Source: Lei 158/2015 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Decision deadline: 60 days after receipt of
the judgment (and parole decision) with the certificate of art. 30 n.º 1. -/
def decisionDeadline (receipt : Date) : Date := receipt.addDays 60

/-- Source: Lei 158/2015 [decreto] art. 37 n.º 1-2 (vigor 1900-01-01). A decision is timely if taken by the
deadline, or, in exceptional circumstances, later provided the issuing State was immediately informed of the
delay, its reasons and the time needed. -/
def decisionTimely (receipt decision : Date) (exceptional informedIssuer : Bool) : Bool :=
  decide (decision.toDays ≤ (decisionDeadline receipt).toDays) || (exceptional && informedIssuer)

/-- Correction period of 36 n.º 1 a) fixed on day `t` after receipt, of length `len`: it ends within the 60 days
of 37 n.º 1 only if `t + len ≤ 60`. If it is fixed after day 30, no admissible length fits. -/
theorem correction_after_day30_overruns (t len : Nat) (ht : 30 < t)
    (hv : correctionPeriodValid len = true) : 60 < t + len := by
  simp [correctionPeriodValid] at hv; omega

/-! ## Article 42 -/

/-- What is being notified to the issuing State under art. 42. -/
inductive NotifiedFact
  /-- n.º 1 a): fact that may lead to revocation of suspension or of parole. -/
  | revocationFact
  /-- n.º 1 b): fact that may lead to a custodial sentence or measure. -/
  | custodialFact
  /-- n.º 1 c): other facts requested by the issuing State. -/
  | requestedFact
  /-- n.º 2: breach, where supervision proceeds under art. 36 n.º 5. -/
  | breachUnderN5
  deriving DecidableEq, Repr

inductive NotificationMeans
  /-- Formulário-tipo of anexo IV. -/
  | annexIVForm
  /-- Any means keeping a written record (form "sempre que possível"). -/
  | writtenRecord
  deriving DecidableEq, Repr

/-- Source: Lei 158/2015 [decreto] art. 42 n.º 3-4 (vigor 1900-01-01). Required means of notification. -/
def notificationMeans : NotifiedFact → NotificationMeans
  | .revocationFact | .custodialFact | .breachUnderN5 => .annexIVForm
  | .requestedFact => .writtenRecord

/-! ## Article 47 -/

/-- Source: Lei 158/2015 [decreto] art. 47 (vigor 1900-01-01). Publication date (DR n.º 182/2015, 2015-09-17). -/
def publication : Date := ⟨2015, 9, 17⟩

/-- Source: Lei 158/2015 [decreto] art. 47 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_value : entryIntoForce = ⟨2015, 12, 16⟩ := by decide +kernel

end Law.Acts.Lei_158_2015.P014
