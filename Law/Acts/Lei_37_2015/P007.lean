import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 37/2015 (identificação criminal), arts. 7, 11, 13, 18, 23, 27, 32, 36, 42, 45

## Articles formalized
* 7 (what is inscribed in the criminal record: Portuguese decisions, EU convictions, other foreign convictions;
  only final decisions).
* 11 (definitive cancellation: the 5/7/10-year brackets for prison and corporate fines, 5 years for fines on
  natural persons, substitutive penalties, dispensa/admoestação, 10 years for dissolution, accessory penalties;
  start of the period with principal + accessory penalties and with suspended prison; the other causes of n.º 4;
  the 3-year back-up file of n.º 6).
* 13 (non-transcription: conditions, interdictions, automatic revocation).
* 18 (register of contumazes: cessation, 3-year back-up file).
* 23 (fingerprint file: kept while the record is in force, then at most 5 years, access purposes).
* 27 (foreign decisions: special register, transfer to the criminal record, start of periods when no extinction is
  communicated, cancellation on suppression by the State of conviction).
* 32 (answers to foreign central authorities: content, 10/20 working days, 10-day restart).
* 36 (communication of convictions with third States: reciprocity; inscription conditions).
* 42 (reclamation 60 days, decision 30 days, appeal to the TEP 30 days from issue).
* 45 (regulation within 90 days of publication, 2015-05-05).

## Modelling choices and readings
* Ages: "maiores de 16 anos" is read as "aged 16 or more" (completed 16 years), `16 ≤ age`.
* Art. 11 n.º 1 a): durations are `months` plus `days`; "inferior a 5 anos" is `< 60` months, "superior a 8 anos"
  is more than 96 months (or 96 months and some days); "entre 5 e 8" is the closed rest, so the three brackets
  partition all durations (`prisonBracket_partition`).
* Periods in years are added to a start date by `addYears` (same day and month, `n` years later); the 29 February
  edge case is not decided by the statute and is not treated.
* The Lei 113/2009 periods for crimes of chapter V of title I of book II of the Penal Code (and arts. 152, 152-A for
  art. 13) are outside this batch: they enter as a flag that removes the case from this law's rule (`Option`
  result `none` = "governed by Lei 113/2009 / not by this alínea").
* Judgment facts ("perigo de prática de novos crimes", "crime da mesma natureza", "factos previstos como crime na lei
  portuguesa", "permitam a identificação", reciprocity) are `Bool` inputs.
* Working days (art. 32) are counted abstractly as working-day indices; calendar days (art. 45) use
  `Date.addDays`.
* Art. 42 n.os 1 and 2: the reclamation goes to the administrative service that keeps the record, so
  the 60 days to file it and the 30 to decide are working days (Código do Procedimento
  Administrativo, art. 87). The other reading: they are continuous (Código Civil, art. 279).
* Art. 42 n.º 3: the appeal is an act in court, so the end of the 30 days passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The other reading: the
  application may be filed during the judicial holidays, so they are not equated to Sundays. The
  process is urgent only if the judge says so (Lei 115/2009 [anexo] art. 151 n.º 2).

## Notes (not findings)
* Art. 13 n.º 3 says "O cancelamento previsto no n.º 1", but n.º 1 provides for non-transcription, not a
  cancellation; read as referring to the non-transcription decision. Drafting slip, no change of rule.
* Art. 11 n.º 1 e) excepts substitutive penalties for chapter V crimes without naming Lei 113/2009 (unlike a) – c));
  this law then gives them no period in e). Whether Lei 113/2009 fills it was not read here; left as the
  `none` branch, not claimed as a gap.
* Art. 27 n.º 4 opens with "até ao termo dos prazos previstos no artigo 11.º", which presuppose an extinction date
  that by hypothesis is unknown; we read n.º 4 as applying whenever no extinction information has been received, and
  it then fixes the start date itself.
* Art. 23 keeps fingerprint data up to 5 years after the record ceases, while art. 11 n.º 6 keeps the record itself
  only up to 3 years (`fingerprints_outlive_record_backup`): a deliberate difference (investigative access).
* Art. 42: a reclamation (60 working days from the act) can still be open after the 30-day appeal of
  n.º 3 on the certificate's content has lapsed (`reclamacao_depois_do_fim_do_recurso`); they are
  distinct remedies.
* Art. 45's deadline is spent (it ended on 2015-08-03), but it is a dated rule and is encoded.

## Findings
None.

## Left out
Effects of cessation on definitive losses and third-party rights (11 n.º 5) are encoded only as a statement that
cessation does not restore them. Art. 36 n.º 1 is a discretionary power, encoded only as its precondition.
-/

namespace Law.Acts.Lei_37_2015.P007

open Law

/-- Same day and month, `n` years later (29 February not treated). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Art. 7: what is inscribed -/

/-- Origin of a decision. -/
inductive Origin
  | portuguese
  | euMember
  | otherForeign
  deriving DecidableEq, Repr

/-- Kind of subject of a foreign conviction (art. 7 n.º 1 c)). -/
inductive Subject
  | portugueseNational
  | foreignResident
  | foreignNonResident
  | legalPersonWithSeatInPT      -- sede, administração efetiva ou representação permanente em Portugal
  | legalPersonOther
  deriving DecidableEq, Repr

/-- Facts relevant to inscription. -/
structure Decision where
  origin : Origin
  subject : Subject
  age : Nat                      -- age of a natural person (ignored for legal persons)
  final : Bool                   -- transitada em julgado
  /-- Portuguese decision that applies, reviews, substitutes, suspends, extends, revokes or extinguishes a penalty
  or security measure. -/
  penaltyDecision : Bool
  /-- communicated under Framework Decision 2009/315/JAI (EU) or a convention in force (others). -/
  communicated : Bool
  crimeUnderPTLaw : Bool
  identifiable : Bool
  deriving Repr

/-- Source: Lei 37/2015 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Inscription condition before the finality
requirement: al. a) Portuguese penalty decisions; al. b) EU convictions of Portuguese aged ≥ 16 on facts that are
crimes in Portugal, identifiable, communicated under FD 2009/315/JAI; al. c) other foreign convictions of Portuguese
or foreign residents aged ≥ 16, or of legal persons with seat/administration/representation in Portugal,
communicated under a convention, same double-criminality and identification conditions. -/
def inscribableKind (d : Decision) : Bool :=
  match d.origin with
  | .portuguese => d.penaltyDecision
  | .euMember =>
      d.subject == .portugueseNational && decide (16 ≤ d.age) &&
      d.crimeUnderPTLaw && d.identifiable && d.communicated
  | .otherForeign =>
      let subjOk :=
        match d.subject with
        | .portugueseNational | .foreignResident => decide (16 ≤ d.age)
        | .legalPersonWithSeatInPT => true
        | _ => false
      subjOk && d.communicated && d.crimeUnderPTLaw && d.identifiable

/-- Source: Lei 37/2015 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Only final decisions ("transitadas em julgado")
are inscribed. -/
def inscribed (d : Decision) : Bool := d.final && inscribableKind d

theorem not_final_not_inscribed (d : Decision) (h : d.final = false) : inscribed d = false := by
  simp [inscribed, h]

/-- EU convictions of foreign residents are not inscribed through art. 7 (only Portuguese nationals, al. b)),
while third-State convictions of foreign residents are (al. c)). -/
theorem eu_vs_third_state_foreign_resident (d : Decision) (hs : d.subject = .foreignResident) :
    (d.origin = .euMember → inscribableKind d = false) := by
  intro ho; simp [inscribableKind, ho, hs]

/-! ## Art. 11: definitive cancellation -/

/-- A prison or security-measure duration: whole months plus residual days. -/
structure Dur where
  months : Nat
  days : Nat
  deriving Repr

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 1 a) (vigor 1900-01-01). Years after extinction for prison or security
measures: 5 if under 5 years, 7 if between 5 and 8 years, 10 if over 8 years. -/
def prisonYears (d : Dur) : Nat :=
  if d.months < 60 then 5
  else if d.months > 96 || (d.months == 96 && d.days > 0) then 10
  else 7

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 1 c) (vigor 1900-01-01). Years after extinction for a fine on a legal
person: 5 if under 600 days, 7 if between 600 and 900 days, 10 if over 900 days. -/
def corporateFineYears (fineDays : Nat) : Nat :=
  if fineDays < 600 then 5 else if fineDays > 900 then 10 else 7

/-- The brackets of art. 11 n.º 1 a) cover every duration with no gap or overlap at 5 and 8 years. -/
theorem prisonBracket_partition (d : Dur) :
    prisonYears d = 5 ∨ prisonYears d = 7 ∨ prisonYears d = 10 := by
  unfold prisonYears; split <;> (try split) <;> simp

/-- Exactly 5 and exactly 8 years both fall in the middle bracket ("entre 5 e 8"). -/
theorem prison_boundaries : prisonYears ⟨60, 0⟩ = 7 ∧ prisonYears ⟨96, 0⟩ = 7 ∧ prisonYears ⟨96, 1⟩ = 10 := by
  decide

theorem prisonYears_mono (a b : Dur) (h : a.months < b.months) : prisonYears a ≤ prisonYears b := by
  unfold prisonYears
  by_cases h1 : a.months < 60 <;> by_cases h2 : b.months < 60 <;> simp [h1, h2] <;>
    (try omega) <;> (repeat' split) <;> simp_all <;> omega

theorem corporateFineYears_mono (a b : Nat) (h : a ≤ b) : corporateFineYears a ≤ corporateFineYears b := by
  unfold corporateFineYears
  by_cases h1 : a < 600 <;> by_cases h2 : b < 600 <;> by_cases h3 : a > 900 <;> by_cases h4 : b > 900 <;>
    simp [h1, h2, h3, h4] <;> omega

/-- Kind of penalty in a decision (art. 11 n.º 1). -/
inductive Penalty
  | prison (d : Dur)                   -- prison or security measure, al. a)
  | fineNatural                        -- principal fine on a natural person, al. b)
  | fineLegal (days : Nat)             -- fine on a legal person, al. c)
  | dissolution                        -- al. d)
  | substitutive                       -- penalty substituting the principal one, al. e)
  | dispensa                           -- dispensa de pena, al. f)
  | admoestacao                        -- admoestação, al. f)
  deriving Repr

/-- Event from which the period of art. 11 n.º 1 runs. -/
inductive StartEvent
  | extinction
  | finality          -- trânsito em julgado
  | execution
  deriving DecidableEq, Repr

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 1 a)-f) (vigor 1900-01-01). Period (years) and start event; `none` when
the decision concerns a chapter V crime (Lei 113/2009 periods for a)-c), excepted from e)). Dissolution, dispensa and
admoestação are not excepted. -/
def cancellationRule (p : Penalty) (chapterV : Bool) : Option (Nat × StartEvent) :=
  match p with
  | .prison d => if chapterV then none else some (prisonYears d, .extinction)
  | .fineNatural => if chapterV then none else some (5, .extinction)
  | .fineLegal n => if chapterV then none else some (corporateFineYears n, .extinction)
  | .dissolution => some (10, .finality)
  | .substitutive => if chapterV then none else some (5, .extinction)
  | .dispensa => some (5, .finality)
  | .admoestacao => some (5, .execution)

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 1 a)-c), e) (vigor 1900-01-01). These alíneas also require that no new
conviction for a crime of any kind has occurred in the meantime; d) and f) do not. -/
def requiresNoNewConviction : Penalty → Bool
  | .prison _ | .fineNatural | .fineLegal _ | .substitutive => true
  | _ => false

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Whether a decision has ceased by lapse of time at
date `today`, given the date of its start event. -/
def ceasedByLapse (p : Penalty) (chapterV : Bool) (start today : Date) (newConviction : Bool) : Bool :=
  match cancellationRule p chapterV with
  | none => false
  | some (n, _) => decide (addYears start n ≤ today) && !(requiresNoNewConviction p && newConviction)

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 1 g) (vigor 1900-01-01). An accessory penalty ceases after the term fixed
in the sentence, or, if it has no term, after the rehabilitation decision. -/
def accessoryCeased (termEnd : Option Date) (rehabilitated : Bool) (today : Date) : Bool :=
  match termEnd with
  | some e => decide (e < today)
  | none => rehabilitated

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 2 (vigor 1900-01-01). With a principal and an accessory penalty, the
periods of n.º 1 run from the extinction of the longer penalty (the later of the two extinction dates). -/
def startWithAccessory (principalExt accessoryExt : Date) : Date :=
  if principalExt.key ≤ accessoryExt.key then accessoryExt else principalExt

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 3 (vigor 1900-01-01). For suspended prison (a substitutive penalty,
al. e)), once extinguished, the period runs from the end of the suspension period; `none` before extinction. -/
def suspendedPrisonStart (extinguished : Bool) (suspensionEnd : Date) : Option Date :=
  if extinguished then some suspensionEnd else none

/-- Five years of effective prison need 7 years after extinction, a suspended 5-year prison (al. e) with n.º 3) only
5 years after the end of suspension. -/
theorem suspended_vs_effective_prison (cv : Bool) (hcv : cv = false) :
    cancellationRule (.prison ⟨60, 0⟩) cv = some (7, .extinction) ∧
    cancellationRule .substitutive cv = some (5, .extinction) := by
  subst hcv; decide

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Other causes of cessation: consequence of a ceased
decision; death of the natural person; extinction of the legal person other than by merger or split (which instead
transfers the decisions); decision deprived of effect by law. -/
def ceasedOtherCause (consequenceOfCeased naturalPersonDied legalPersonExtinct byMergerOrSplit legallyVoid : Bool) :
    Bool :=
  consequenceOfCeased || naturalPersonDied || (legalPersonExtinct && !byMergerOrSplit) || legallyVoid

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Cessation never restores definitive losses, never
affects rights of the offended party or third parties, and does not by itself cure nullity of acts during
incapacity: each of these effects survives cessation. -/
def effectSurvivesCessation (_ceased : Bool) : Bool := true

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 6 (vigor 1900-01-01). A ceased decision is kept in a separate file for
at most 3 years, accessible only to the criminal identification services to restore a wrongly cancelled record, then
irrevocably cancelled. -/
def recordBackupMaxYears : Nat := 3

/-- Source: Lei 37/2015 [corpo] art. 11 n.º 6 (vigor 1900-01-01). Whether the backup may still be held at `today`. -/
def recordBackupHeld (ceasedOn today : Date) : Bool := decide (today < addYears ceasedOn recordBackupMaxYears)

/-! ## Art. 13: non-transcription -/

/-- Penalty passed on a natural person, for art. 13. -/
inductive Sentence
  | prisonMonths (m : Nat)
  | nonCustodial
  deriving Repr

/-- Source: Lei 37/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The court may order non-transcription in the
certificates of art. 10 n.os 5 – 6 if: natural person; prison up to 1 year or non-custodial penalty; no prior
conviction for a crime of the same nature; no danger of new crimes; and the crime is not one for which Lei 113/2009
governs (arts. 152, 152-A, chapter V of the Penal Code), flag `lei113Crime`. -/
def nonTranscriptionAllowed (naturalPerson : Bool) (s : Sentence) (priorSameNature dangerNewCrimes lei113Crime : Bool) :
    Bool :=
  let penaltyOk := match s with
    | .prisonMonths m => decide (m ≤ 12)
    | .nonCustodial => true
  naturalPerson && penaltyOk && !priorSameNature && !dangerNewCrimes && !lei113Crime

/-- Source: Lei 37/2015 [corpo] art. 13 n.º 2 – 3 (vigor 1900-01-01). Whether a non-transcription order is effective
at `today`: if an interdiction was applied, only after its term; and it is revoked (or never takes effect) on a new
conviction for an intentional crime committed after the conviction in question. -/
def nonTranscriptionEffective (ordered : Bool) (interdictionEnd : Option Date) (today : Date)
    (laterIntentionalConviction : Bool) : Bool :=
  let afterInterdiction := match interdictionEnd with
    | some e => decide (e < today)
    | none => true
  ordered && afterInterdiction && !laterIntentionalConviction

theorem nonTranscription_cliff_one_year :
    nonTranscriptionAllowed true (.prisonMonths 12) false false false = true ∧
    nonTranscriptionAllowed true (.prisonMonths 13) false false false = false := by decide

/-! ## Art. 18: register of contumazes -/

/-- Source: Lei 37/2015 [corpo] art. 18 n.º 1 – 2 (vigor 1900-01-01). A declaration ceases when a cessation decision
is registered on it; the holder's register ceases when all of their declarations have ceased. -/
def contumazRegisterCeased (cessationRegistered : List Bool) : Bool := cessationRegistered.all id

/-- Source: Lei 37/2015 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Ceased contumaz records are kept for at most
3 years, only for restoring wrongly cancelled records. -/
def contumazBackupMaxYears : Nat := 3

/-! ## Art. 23: fingerprint file -/

/-- Purpose of access to the fingerprint back-up (art. 23 n.º 2). -/
inductive FpPurpose
  | restoreRecord        -- by the criminal identification services
  | criminalInvestigation -- by judicial or police authority, investigation or instrução
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 37/2015 [corpo] art. 23 n.º 2 (vigor 1900-01-01). After the associated record ceases, fingerprint
data are kept for at most five years. -/
def fingerprintBackupMaxYears : Nat := 5

/-- Source: Lei 37/2015 [corpo] art. 23 n.º 1 – 2 (vigor 1900-01-01). Fingerprints are held while the record is in
force, then up to 5 years after it ceases; access to the back-up only for restoration or criminal investigation. -/
def fingerprintHeld (recordCeasedOn : Option Date) (today : Date) : Bool :=
  match recordCeasedOn with
  | none => true
  | some c => decide (today < addYears c fingerprintBackupMaxYears)

/-- Source: Lei 37/2015 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Allowed purposes of access to the back-up. -/
def fingerprintAccessAllowed (p : FpPurpose) : Bool := p != .other

theorem fingerprints_outlive_record_backup (c : Date) :
    recordBackupHeld c (addYears c 4) = false ∧ fingerprintHeld (some c) (addYears c 4) = true := by
  constructor
  · show decide ((addYears c 4).key < (addYears c 3).key) = false
    simp only [addYears, Date.key, decide_eq_false_iff_not]; omega
  · show decide ((addYears c 4).key < (addYears c 5).key) = true
    simp only [addYears, Date.key, decide_eq_true_eq]; omega

/-! ## Art. 27: foreign decisions -/

/-- Source: Lei 37/2015 [corpo] art. 27 n.º 1, 5 (vigor 1900-01-01). A decision stays in the special register of
foreign decisions until the State of conviction reports its suppression or cancellation; on such a report the
decision is cancelled immediately also in the Portuguese record. -/
def foreignDecisionInForce (suppressionReported : Bool) : Bool := !suppressionReported

/-- Source: Lei 37/2015 [corpo] art. 27 n.º 2 (vigor 1900-01-01). A decision of the special register is also entered
in the criminal record if it concerns a person aged ≥ 16, facts that are crimes under Portuguese law, and allows
identification. -/
def foreignToCriminalRecord (age : Nat) (crimeUnderPTLaw identifiable : Bool) : Bool :=
  decide (16 ≤ age) && crimeUnderPTLaw && identifiable

/-- Foreign penalty for art. 27 n.º 4. -/
inductive ForeignPenalty
  | nonCustodial                      -- fine or other non-custodial penalty, al. a)
  | custodial (months : Nat)          -- al. b)
  | suspendedCustodial (suspensionEnd : Date)
  deriving Repr

/-- Source: Lei 37/2015 [corpo] art. 27 n.º 3 – 4 (vigor 1900-01-01). Start of the art. 11 period for a foreign
decision: the communicated extinction date if any; otherwise a) finality for non-custodial penalties, b) finality plus
the penalty's length for custodial ones (or the end of suspension if suspended). The date after a subsequent decision
altering the penalty (al. c)) is obtained by calling this with the altered penalty. -/
def foreignStart (extinction : Option Date) (finality : Date) (p : ForeignPenalty) : Date :=
  match extinction with
  | some e => e
  | none =>
    match p with
    | .nonCustodial => finality
    | .custodial m =>
        let total := finality.m - 1 + m
        ⟨finality.y + total / 12, total % 12 + 1, finality.d⟩
    | .suspendedCustodial e => e

/-! ## Art. 32: answers to foreign central authorities -/

/-- Source: Lei 37/2015 [corpo] art. 32 n.º 1 – 2 (vigor 2022-10-31). For a criminal-proceedings request: all
decisions in force in the record and in the special register. For a request completing a private individual's
request: Portuguese decisions in force, plus foreign decisions for domestic violence, ill-treatment or sexual crimes
only when the certificate's purpose involves regular contact with minors. -/
def includedInForeignAnswer (criminalProceedings portuguese inForce sexualOrViolenceCrime contactMinors : Bool) :
    Bool :=
  inForce && (criminalProceedings || portuguese || (sexualOrViolenceCrime && contactMinors))

/-- Source: Lei 37/2015 [corpo] art. 32 n.º 3 (vigor 2022-10-31). Answer deadline in working days: 10, or 20 when the
foreign request stems from a private individual's certificate request. -/
def answerDeadline (fromPrivateRequest : Bool) : Nat := if fromPrivateRequest then 20 else 10

/-- Source: Lei 37/2015 [corpo] art. 32 n.º 4 (vigor 2022-10-31). If 10 working days are not enough to identify the
person, additional information is requested at once and a new 10-working-day period runs from its receipt. Returns
the last working-day index for the answer. -/
def answerLastDay (requestDay : Nat) (fromPrivateRequest : Bool) (infoReceivedDay : Option Nat) : Nat :=
  match infoReceivedDay with
  | some r => r + 10
  | none => requestDay + answerDeadline fromPrivateRequest

/-! ## Art. 36: third States -/

/-- Source: Lei 37/2015 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Convictions of non-EU nationals by Portuguese
courts may be communicated to their State only under a convention in force and with reciprocity assured. -/
def mayCommunicateToThirdState (convention reciprocity : Bool) : Bool := convention && reciprocity

/-- Source: Lei 37/2015 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Third-State convictions of Portuguese nationals
aged ≥ 16 communicated under a convention are inscribed if double criminality and identification hold; their periods
then follow art. 27 n.os 3 – 4 (`foreignStart`). -/
def thirdStateInscribed (portugueseNational : Bool) (age : Nat) (communicated crimeUnderPTLaw identifiable : Bool) :
    Bool :=
  portugueseNational && decide (16 ≤ age) && communicated && crimeUnderPTLaw && identifiable

/-- Art. 36 n.º 2 agrees with art. 7 n.º 1 c) for Portuguese nationals. -/
theorem art36_agrees_art7 (d : Decision) (ho : d.origin = .otherForeign) (hs : d.subject = .portugueseNational) :
    inscribableKind d = thirdStateInscribed true d.age d.communicated d.crimeUnderPTLaw d.identifiable := by
  simp [inscribableKind, thirdStateInscribed, ho, hs]

/-! ## Art. 42: reclamations and appeals -/

/-- Source: Lei 37/2015 [corpo] art. 42 n.º 1 (vigor 2022-10-31). A reclamation is timely within 60
days of the act. Source: DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). Working days. -/
def reclamationTimely (act filed : Date) : Bool :=
  decide (filed.toDays ≤ Prazos.cpaEnd Prazos.calendario false act.toDays 60)

/-- Source: Lei 37/2015 [corpo] art. 42 n.º 2 (vigor 2022-10-31). The director-general decides
within 30 days at most; the decision is appealable.
Source: DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). Working days. -/
def reclamationDecisionDue (filed : Date) : Date :=
  Date.ofDays (Prazos.cpaEnd Prazos.calendario false filed.toDays 30)

/-- From 1 September 2025, the 60 working days end on 24 November and the 30 on 13 October. -/
example : [24, 25].map (fun d => reclamationTimely ⟨2025, 9, 1⟩ ⟨2025, 11, d⟩) = [true, false] ∧
    reclamationDecisionDue ⟨2025, 9, 1⟩ = ⟨2025, 10, 13⟩ := by
  decide +kernel

/-- Source: Lei 37/2015 [corpo] art. 42 n.º 3 (vigor 2022-10-31). The appeal on the legality of a certificate's
content is lodged by the interested party within 30 days of issue, before the tribunal de execução das penas. -/
def appealTimely (issued filed : Date) : Bool :=
  decide (filed.toDays ≤ Prazos.ccEndJuizo Prazos.calendario issued.toDays 30)

/-- The 30 days end on 6 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (appealTimely ⟨2025, 7, 7⟩) = [true, false] := by
  decide +kernel

/-- A reclamation filed within the 60 working days, but after the passed end of the 30, is timely,
while the
appeal of n.º 3 against that certificate's content has lapsed. -/
theorem reclamacao_depois_do_fim_do_recurso (t f : Date)
    (h1 : Prazos.ccEndJuizo Prazos.calendario t.toDays 30 < f.toDays)
    (h2 : f.toDays ≤ Prazos.cpaEnd Prazos.calendario false t.toDays 60) :
    reclamationTimely t f = true ∧ appealTimely t f = false := by
  simp only [reclamationTimely, appealTimely, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- For a certificate issued on 1 September 2025, on 2 October the reclamation is timely and the
appeal has lapsed. -/
example : reclamationTimely ⟨2025, 9, 1⟩ ⟨2025, 10, 2⟩ = true ∧
    appealTimely ⟨2025, 9, 1⟩ ⟨2025, 10, 2⟩ = false := by decide +kernel

/-! ## Art. 45: regulation -/

/-- Source: Lei 37/2015 [corpo] art. 45 (vigor 1900-01-01). The law was to be regulated within 90 days of its
publication (DR n.º 86/2015, 2015-05-05). -/
def regulationDeadline : Date := Date.addDays ⟨2015, 5, 5⟩ 90

example : regulationDeadline = ⟨2015, 8, 3⟩ := by decide

end Law.Acts.Lei_37_2015.P007
