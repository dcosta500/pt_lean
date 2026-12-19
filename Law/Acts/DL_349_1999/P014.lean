import Law.Common
import Law.Majorias.Votes

/-!
# DL 349/1999, Anexo (Estatuto da Ordem dos Engenheiros Técnicos) — batch 014: arts. 63, 67, 68, 69, 70, 75, 80

Formalized (all seven articles; nothing is triaged):
* art. 63: the five disciplinary penalties, their duration frames, and the conditions under which each suspension
  may be applied (n.ºs 2–4).
* art. 67: contents of the accusation, mode of notification (personal / registered letter vs. edital), when preventive
  suspension may be proposed, its grounds, the three-month cap, discount in the final suspension, and procedural
  priority of cases with a preventively suspended accused.
* art. 68: 20-day defence period and the witness limits (≤ 5 per fact, ≤ 20 in total).
* art. 69: 20-day period for written alegações.
* art. 70: judging organ, two-thirds-of-all-members majority for suspensions of one to five years, appeal from the
  conselho disciplinar de secção to the conselho jurisdicional.
* art. 75: grounds and deadline (8 days from notification / 15 days from posting of the edital) for revision.
* art. 80: minimum 30-day consultation of the profession on statute revisions; five-yearly revision when justified.

Modelling choices and readings:
* Durations are whole months ("seis meses" = 6, "um ano" = 12, "cinco anos" = 60); a suspension has at least 1 month.
  Periods in "dias" are calendar days (`Date.addDays`); the text does not say "úteis".
* art. 63 n.º 4 says "é aplicável quando" whereas n.ºs 2–3 say "só pode ser aplicada"; it is read, like them, as the
  exclusive condition for penalty e). "Reincidência da infracção referida no número anterior" is an input Bool meaning
  a repeated infraction of the n.º 3 kind. The duties of arts. 52–58 listed in n.º 2 are not re-encoded: whether the
  infraction is grave negligence / marked disinterest in one of those duties is an input Bool.
* art. 67 n.º 5 lists grounds "em especial" (non-exhaustive): other grounds are an input Bool; the deliberation of the
  competent council is an input. Discount (n.º 6) is truncated at zero when the final suspension is shorter than the
  preventive one; when the final penalty is not a suspension there is nothing to discount from.
* art. 70 n.º 2 uses `Law.Majorias.Votes.twoThirdsEff` with the number of all members of the organ.
* art. 75 n.º 2 does not say what is notified; the start date is an input (naturally the notification of the decision
  to be revised, or of the edital's posting).
* art. 80 n.º 2 is read as: a revision is due when at least five years have passed since the last one and justified
  reasons exist (an input).

Notes (not findings):
* `suspension_six_months_in_c_and_d`: the frames of alíneas c) ("até seis meses") and d) ("de seis meses a um ano")
  share the 6-month point, so a 6-month suspension is available on the n.º 2 ground alone, without the n.º 3 gravity.
  Harmless boundary overlap.
* `crime_gap_skips_d`: an infraction that is a crime punishable by more than two years but does not gravely affect
  professional dignity may receive penalty e) but not d); the law's frames are not cumulative ladders.
* art. 71 n.º 1 (outside this batch, read in this session) notifies final acórdãos only "nos termos do n.º 2 do artigo
  67.º" (personal or registered letter); the 15-day edital branch of art. 75 n.º 2 thus has no matching edital rule for
  final decisions. Left as a note: it removes no rule.

Findings: none.

Left out: art. 63 n.º 5 (registration and publication by the conselho directivo nacional, no decidable condition);
art. 68 n.ºs 2–4 (right to a representative, form and contents of the defence).
-/

namespace Law.Acts.DL_349_1999.P014

open Law

/-! ## Art. 63 — penalties -/

/-- Source: DL 349/1999 [anexo] art. 63 n.º 1 (vigor 2011-07-27). The disciplinary penalties a)–e); suspension
durations in months. -/
inductive Pena where
  | advertencia
  | censura
  | suspC (months : Nat)
  | suspD (months : Nat)
  | suspE (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 349/1999 [anexo] art. 63 n.º 1 c)–e) (vigor 2011-07-27). Duration frames: c) up to six months,
d) six months to one year, e) one to five years. -/
def Pena.inFrame : Pena → Bool
  | .advertencia | .censura => true
  | .suspC m => 1 ≤ m && m ≤ 6
  | .suspD m => 6 ≤ m && m ≤ 12
  | .suspE m => 12 ≤ m && m ≤ 60

/-- Suspension length in months (0 for advertência / censura). -/
def Pena.suspensionMonths : Pena → Nat
  | .advertencia | .censura => 0
  | .suspC m | .suspD m | .suspE m => m

/-- Facts about the infraction relevant to art. 63 n.ºs 2–4 (judgments of the organ are inputs). -/
structure Infraction where
  /-- n.º 2: grave negligence or marked disinterest in the duties of arts. 52 a), 55 b)–c), 56 b)–c), 57, 58 a), c), d). -/
  negligenceListedDuties : Bool
  /-- n.º 3: gravely affects the dignity and professional prestige of the engenheiro técnico. -/
  gravelyAffectsDignity : Bool
  /-- n.º 4: maximum prison term (months) of the crime the infraction also constitutes; 0 if no crime. -/
  crimeMaxPrisonMonths : Nat
  /-- n.º 4: recidivism of an infraction of the n.º 3 kind. -/
  recidivismN3 : Bool
  deriving Repr

/-- Source: DL 349/1999 [anexo] art. 63 n.ºs 2–4 (vigor 2011-07-27). When each penalty may be applied: c) only for
the n.º 2 negligence; d) only when dignity is gravely affected; e) when the infraction is also a crime punishable with
more than two years' prison, or on recidivism of an n.º 3 infraction. Frames of n.º 1 apply. -/
def admissible (i : Infraction) (p : Pena) : Bool :=
  p.inFrame &&
  match p with
  | .advertencia | .censura => true
  | .suspC _ => i.negligenceListedDuties
  | .suspD _ => i.gravelyAffectsDignity
  | .suspE _ => decide (i.crimeMaxPrisonMonths > 24) || i.recidivismN3

theorem suspension_six_months_in_c_and_d (i : Infraction) (h : i.negligenceListedDuties = true) :
    admissible i (.suspC 6) = true ∧ (Pena.suspD 6).inFrame = true := by
  simp [admissible, Pena.inFrame, h]

/-- A crime with > 2 years' prison not affecting dignity admits e) but not d). -/
theorem crime_gap_skips_d :
    ∃ i : Infraction, admissible i (.suspE 12) = true ∧ ∀ m, admissible i (.suspD m) = false :=
  ⟨⟨false, false, 36, false⟩, by decide, fun m => by simp [admissible]⟩

/-- Any admissible suspension of alínea e) lasts at least a year and at most five. -/
theorem suspE_bounds (i : Infraction) (m : Nat) (h : admissible i (.suspE m) = true) : 12 ≤ m ∧ m ≤ 60 := by
  simp [admissible, Pena.inFrame] at h
  omega

/-! ## Art. 70 — judgment -/

/-- Judging organs. -/
inductive Organ where
  | conselhoDisciplinarSeccao
  | conselhoJurisdicional
  deriving DecidableEq, Repr

/-- Source: DL 349/1999 [anexo] art. 70 n.º 2 (vigor 2011-07-27). Suspension of one to five years needs two thirds
of the votes of all members of the competent organ; no special majority is set here for the other penalties. -/
def majorityOk (p : Pena) (members votesFor : Nat) : Prop :=
  match p with
  | .suspE _ => Law.Majorias.Votes.twoThirdsEff members votesFor
  | _ => True

instance (p : Pena) (e f : Nat) : Decidable (majorityOk p e f) := by
  unfold majorityOk Law.Majorias.Votes.twoThirdsEff; cases p <;> infer_instance

/-- Source: DL 349/1999 [anexo] art. 70 n.º 3 (vigor 2011-07-27). Decisions of a conselho disciplinar de secção are
appealable to the conselho jurisdicional (nothing is said of appeals from the latter). -/
def appealTo : Organ → Option Organ
  | .conselhoDisciplinarSeccao => some .conselhoJurisdicional
  | .conselhoJurisdicional => none

/-- Source: DL 349/1999 [anexo] art. 70 n.º 1 (vigor 2011-07-27) with art. 63 and art. 70 n.º 2. A conviction is
valid when the penalty is admissible and, for e), the two-thirds majority of all members is reached. -/
def convictionValid (i : Infraction) (p : Pena) (members votesFor : Nat) : Prop :=
  admissible i p = true ∧ majorityOk p members votesFor

/-- With a 9-member organ, 5 votes (a simple majority) do not suffice for e); 6 do. -/
theorem suspE_nine_members : ¬ majorityOk (.suspE 24) 9 5 ∧ majorityOk (.suspE 24) 9 6 := by decide

/-! ## Art. 67 — accusation, notification, preventive suspension -/

/-- Source: DL 349/1999 [anexo] art. 67 n.º 1 (vigor 2011-07-27). Required contents of the accusation. -/
structure Accusation where
  identity : Bool
  factsAndCircumstances : Bool
  normsInfringed : Bool
  evidence : Bool
  defenceDeadline : Bool

/-- Source: DL 349/1999 [anexo] art. 67 n.º 1 (vigor 2011-07-27). The accusation is complete when it states all
five elements. -/
def Accusation.complete (a : Accusation) : Bool :=
  a.identity && a.factsAndCircumstances && a.normsInfringed && a.evidence && a.defenceDeadline

/-- Notification modes. -/
inductive NotifMode where
  | personalOrRegisteredLetter
  | edital
  deriving DecidableEq, Repr

/-- Source: DL 349/1999 [anexo] art. 67 n.ºs 2–3 (vigor 2011-07-27). Personal notification or registered letter with
acknowledgement of receipt; edital only if the accused is in an unknown place and the residence is unknown. -/
def notifMode (whereaboutsUnknown residenceUnknown : Bool) : NotifMode :=
  if whereaboutsUnknown && residenceUnknown then .edital else .personalOrRegisteredLetter

/-- Source: DL 349/1999 [anexo] art. 67 n.º 4 (vigor 2011-07-27). Preventive suspension may be proposed only with an
accusation concluding for a penalty not lower than six months' suspension. -/
def preventiveProposable (accused : Pena) : Bool := 6 ≤ accused.suspensionMonths

/-- Source: DL 349/1999 [anexo] art. 67 n.ºs 4–6 (vigor 2011-07-27). Preventive suspension is lawful when
proposable, deliberated by the competent council, on a ground (n.º 5 a), b) or another, "em especial"), and for at most
three months. -/
def preventiveLawful (accused : Pena) (deliberated riskNewInfractions riskInstruction otherGround : Bool)
    (months : Nat) : Bool :=
  preventiveProposable accused && deliberated &&
  (riskNewInfractions || riskInstruction || otherGround) && months ≤ 3

/-- Source: DL 349/1999 [anexo] art. 67 n.º 6 (vigor 2011-07-27). Preventive suspension is discounted in the final
suspension (truncated at zero). -/
def suspensionToServe (final : Pena) (preventiveMonths : Nat) : Nat :=
  final.suspensionMonths - preventiveMonths

/-- For any final suspension of alínea d) or e), a lawful preventive suspension is always fully discounted and at
least three months remain to serve. -/
theorem discount_full_for_d_e (final : Pena) (pm : Nat)
    (hde : 6 ≤ final.suspensionMonths) (hp : pm ≤ 3) :
    suspensionToServe final pm + pm = final.suspensionMonths ∧ 3 ≤ suspensionToServe final pm := by
  unfold suspensionToServe; omega

/-- A suspension of alínea c) shorter than the preventive one leaves part of the preventive suspension
undiscounted. -/
theorem discount_partial_for_short_c :
    suspensionToServe (.suspC 2) 3 + 3 > (Pena.suspC 2).suspensionMonths := by decide

/-- Source: DL 349/1999 [anexo] art. 67 n.º 7 (vigor 2011-07-27). Cases with a preventively suspended accused take
precedence over all others. -/
def takesPrecedence (aSuspended bSuspended : Bool) : Bool := aSuspended && !bSuspended

/-! ## Art. 68 — defence -/

/-- Source: DL 349/1999 [anexo] art. 68 n.º 1 (vigor 1900-01-01). Defence must be filed within 20 days of
notification of the accusation. -/
def defenceInTime (notified filed : Date) : Bool := decide (filed ≤ notified.addDays 20)

/-- Source: DL 349/1999 [anexo] art. 68 n.º 5 (vigor 1900-01-01). At most 5 witnesses per fact and 20 in total
(list: witnesses offered for each fact). -/
def witnessesOk (perFact : List Nat) : Bool :=
  perFact.all (· ≤ 5) && decide (perFact.foldr (· + ·) 0 ≤ 20)

/-- With at most four facts, the 20-witness total never binds beyond the per-fact limit. -/
theorem total_cap_idle_up_to_four (a b c d : Nat) :
    witnessesOk [a, b, c, d] = (a ≤ 5 && b ≤ 5 && c ≤ 5 && d ≤ 5) := by
  simp only [witnessesOk, List.all_cons, List.all_nil, List.foldr]
  by_cases ha : a ≤ 5 <;> by_cases hb : b ≤ 5 <;> by_cases hc : c ≤ 5 <;> by_cases hd : d ≤ 5 <;>
    simp [ha, hb, hc, hd] <;> omega

/-- With five facts, five witnesses each are within the per-fact limit but exceed the total. -/
theorem total_cap_binds_at_five : witnessesOk [5, 5, 5, 5, 5] = false := by decide

/-! ## Art. 69 — alegações -/

/-- Source: DL 349/1999 [anexo] art. 69 (vigor 1900-01-01). After the diligences, the interessado and the accused
have 20 days from notification to submit written alegações. -/
def alegacoesInTime (notified filed : Date) : Bool := decide (filed ≤ notified.addDays 20)

/-! ## Art. 75 — revision -/

/-- Source: DL 349/1999 [anexo] art. 75 n.º 1 (vigor 2011-07-27). A definitive decision may be revised at the
request of the interested party, on new facts or evidence capable of changing it, or when another definitive decision
holds decisive evidence false. -/
def revisionGround (definitive requested newFactsOrEvidence capableOfChanging otherDecisionFalseEvidence : Bool) :
    Bool :=
  definitive && requested && ((newFactsOrEvidence && capableOfChanging) || otherDecisionFalseEvidence)

/-- Source: DL 349/1999 [anexo] art. 75 n.º 2 (vigor 2011-07-27). Revision period: 8 days from notification, or 15
days from posting of the edital. -/
def revisionPeriodDays : NotifMode → Nat
  | .personalOrRegisteredLetter => 8
  | .edital => 15

/-- Source: DL 349/1999 [anexo] art. 75 n.º 2 (vigor 2011-07-27). Revision request in time. -/
def revisionInTime (mode : NotifMode) (start filed : Date) : Bool :=
  decide (filed ≤ start.addDays (revisionPeriodDays mode))

/-! ## Art. 80 — revision of the Statute -/

/-- Source: DL 349/1999 [anexo] art. 80 n.º 1 (vigor 2011-07-27). Every revision initiative must be circulated to the
profession for comments for at least 30 days. -/
def consultationOk (days : Nat) : Bool := 30 ≤ days

/-- Source: DL 349/1999 [anexo] art. 80 n.º 2 (vigor 2011-07-27). The Statute is to be revised every five years,
provided there are justified reasons. -/
def revisionDue (lastRevisionYear year : Nat) (justified : Bool) : Bool :=
  justified && lastRevisionYear + 5 ≤ year

/-- Without justified reasons no revision is ever due, however long ago the last one was. -/
theorem no_revision_without_reasons (l y : Nat) : revisionDue l y false = false := rfl

end Law.Acts.DL_349_1999.P014
