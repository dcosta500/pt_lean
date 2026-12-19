import Law.Common

/-!
# DL 139/2009 (intangible cultural heritage) — arts. 13, 14, 15, 18, 24, 25, 26, 31

Formalized:
* art. 13 — prior opinions (pareceres) on registration in the national inventory: who must be consulted,
  40-day period, one extension by an equal period, electronic means by default.
* art. 14 — public consultation: minimum 30 days, mandatory contents of the notice.
* art. 15 — decision within 120 days after the consultation closes; publication duties.
* art. 18 — ordinary review every 10 years, request up to 180 days before the term; extraordinary
  review at any time by any interested party.
* art. 24 — 3-year term of Commission members, renewable once; replacement within 30 days, for the
  remainder of the replaced member's term.
* art. 25 — grounds for cessation; loss of mandate after three unjustified absences per calendar year;
  5-day period to justify an absence.
* art. 26 — quorum of five voting members; two-thirds qualified majority of those present for
  art. 21 n.º 2 b), c), h).
* art. 31 — entry into force 30 days after publication (published 2009-06-15).

Modelling choices:
* Periods are counted as plain day counts; the statute does not say here whether they are calendar or
  working days (art. 13 n.º 6 sends the pareceres subsidiarily to the CPA). Where a date is needed we use
  `Date.addDays` (calendar days) and say so.
* Judgment elements ("pedido fundamentado", "motivo justificado", "alterações relevantes",
  impossibility/inefficiency of electronic means) are `Bool` inputs.
* "faltem ... a três reuniões" is read as "three or more" unjustified absences in the same calendar year.
* "dois terços dos membros presentes" is read as `3 * favour ≥ 2 * present`.
* Art. 26 is silent on the majority for other matters; `passes .other` uses a simple majority of those
  present as an assumed reading (only used to compare with the qualified rule).
* "10 anos" term: the anniversary date is `y + 10` with same month/day; a 29 February registration is
  rolled to 1 March (the statute is silent; this is our choice).

Theorems of interest:
* `parecer_max_80` — a parecer period can never exceed 80 days.
* `review_statutory_max_exceeds_lead` — with an 80-day parecer stage, the 30-day minimum consultation and
  the full 120-day decision period, the review procedure that art. 18 n.º 3 imports from arts. 12–15 can
  take 230 days, more than the 180-day lead of art. 18 n.º 2. The decision period is only a ceiling, so this
  is not a conflict (the authority can decide faster); it is a note, not a finding.
* `qualified_at_quorum_below_full_majority` — at minimum quorum (5 of the 9 members of art. 22 n.º 1),
  a qualified two-thirds deliberation passes with 4 votes, fewer than a majority (5) of the full Commission.
* `mandate_max_six_years`, `replacement_never_extends_term`.
* `entry_into_force` — 2009-07-15 under calendar-day counting.

Notes (not findings):
* Arts. 24–26 (Chapter III, the Commission) carry DB vigor 1900-01-01, while arts. 13–15 and 18 (2015
  wording) give the decision on the inventory to the Direção-Geral do Património Cultural; art. 21 n.º 2 b)
  (read from the DB, vigor 1900-01-01) still lists "Deliberar sobre os pedidos de inventariação" as a
  Commission competence. We do not know from the DB whether Chapter III was revoked or altered; we
  formalize arts. 24–26 as printed and record the overlap here only.
* The Commission size 9 (2 + 5 + 2) is from art. 22 n.º 1 a)–d), read from the DB; defined locally.
-/

namespace Law.Acts.DL_139_2009.P007

open Law

/-! ## Art. 13 — Pareceres -/

/-- Source: DL 139/2009 [corpo] art. 13 n.º 1 (vigor 2015-08-09). Base period (days) for the regional culture directorates / municipalities to issue their opinion. -/
def parecerBaseDays : Nat := 40

/-- Kinds of entity consulted under art. 13. -/
inductive Consulted where
  | regionalCultureDirectorate
  | municipality
  | religiousCommunity
  | nationalCultureCouncil
  | meritEntity
  deriving DecidableEq, Repr

/-- Source: DL 139/2009 [corpo] art. 13 n.º 1, n.º 2, n.º 4 (vigor 2015-08-09). Whether DGPC must ask this entity for an opinion: regional directorates and relevant municipalities always (n.º 1), the church/religious community when the manifestation is religious (n.º 2), unless the entity is itself the proponent; the CNC and merit entities are optional (n.º 4, "pode"). -/
def parecerMandatory (e : Consulted) (relevant isProponent religiousManifestation : Bool) : Bool :=
  match e with
  | .regionalCultureDirectorate | .municipality => relevant && !isProponent
  | .religiousCommunity => religiousManifestation && !isProponent
  | .nationalCultureCouncil | .meritEntity => false

/-- Source: DL 139/2009 [corpo] art. 13 n.º 3 (vigor 2015-08-09). Applicable period: 40 days, extended once by an equal period on a reasoned request of the consulted entity. -/
def parecerPeriod (extensionRequestedWithReasons : Bool) : Nat :=
  if extensionRequestedWithReasons then 2 * parecerBaseDays else parecerBaseDays

/-- Source: DL 139/2009 [corpo] art. 13 n.º 3 (vigor 2015-08-09). An extension is valid only if it is the first one, reasoned, and of exactly the base length. -/
def extensionValid (priorExtensions : Nat) (reasoned : Bool) (lengthDays : Nat) : Bool :=
  priorExtensions == 0 && reasoned && lengthDays == parecerBaseDays

/-- Source: DL 139/2009 [corpo] art. 13 n.º 5 (vigor 2015-08-09). Electronic means are required unless a reasoned impossibility, inefficiency or public-interest ground applies. -/
def electronicRequired (impossible inefficient publicInterest reasoned : Bool) : Bool :=
  !(reasoned && (impossible || inefficient || publicInterest))

theorem parecer_max_80 (b : Bool) : parecerPeriod b ≤ 80 := by
  cases b <;> decide

/-- A proponent entity is never compulsorily consulted. -/
theorem proponent_never_consulted (e : Consulted) (r g : Bool) :
    parecerMandatory e r true g = false := by
  cases e <;> cases r <;> cases g <;> rfl

theorem no_second_extension (n l : Nat) (r : Bool) (h : n ≥ 1) : extensionValid n r l = false := by
  unfold extensionValid
  have : (n == 0) = false := by
    cases n with
    | zero => omega
    | succ k => rfl
  simp [this]

/-! ## Art. 14 — Consulta pública -/

/-- Source: DL 139/2009 [corpo] art. 14 n.º 2 (vigor 2015-08-09). Minimum length (days) of the public consultation. -/
def consultaMinDays : Nat := 30

/-- Contents of the consultation notice. -/
structure ConsultaNotice where
  publishedInDR : Bool
  providesElectronicParticipation : Bool
  periodDays : Nat
  statesPeriod : Bool
  identifiesManifestation : Bool
  statesConsultationPlaces : Bool
  statesHowToComment : Bool
  deriving Repr

/-- Source: DL 139/2009 [corpo] art. 14 n.º 1, n.º 2, n.º 3 a)-d) (vigor 2015-08-09). A notice is valid iff published in the DR, provides for electronic participation, lasts at least 30 days and contains the four mandatory elements. -/
def ConsultaNotice.valid (n : ConsultaNotice) : Bool :=
  n.publishedInDR && n.providesElectronicParticipation && decide (consultaMinDays ≤ n.periodDays) &&
  n.statesPeriod && n.identifiesManifestation && n.statesConsultationPlaces && n.statesHowToComment

theorem consulta_short_invalid (n : ConsultaNotice) (h : n.periodDays < 30) : n.valid = false := by
  unfold ConsultaNotice.valid
  have : decide (consultaMinDays ≤ n.periodDays) = false := by
    unfold consultaMinDays; simp; omega
  simp [this]

/-! ## Art. 15 — Decisão -/

/-- Source: DL 139/2009 [corpo] art. 15 n.º 1 (vigor 2015-08-09). Days DGPC has to decide, counted from the close of the public consultation. -/
def decisionDays : Nat := 120

/-- Source: DL 139/2009 [corpo] art. 15 n.º 1 (vigor 2015-08-09). Decision deadline (calendar-day reading) from the date the consultation closes. -/
def decisionDeadline (consultationEnd : Date) : Date := consultationEnd.addDays decisionDays

/-- Source: DL 139/2009 [corpo] art. 15 n.º 1 (vigor 2015-08-09). A decision is timely iff taken after the consultation closed and within 120 days. -/
def decisionTimely (consultationEnd decision : Date) : Bool :=
  consultationEnd.toDays ≤ decision.toDays && decision.toDays ≤ consultationEnd.toDays + decisionDays

/-- Source: DL 139/2009 [corpo] art. 15 n.º 2 (vigor 2015-08-09). Publicity duties: DR plus DGPC and regional directorates' websites. -/
def decisionPublicityComplete (inDR onDGPCSite onRegionalSites : Bool) : Bool :=
  inDR && onDGPCSite && onRegionalSites

/-! ## Art. 18 — Revisão -/

/-- Source: DL 139/2009 [corpo] art. 18 n.º 1 (vigor 2015-08-09). Ordinary review period, in years. -/
def reviewPeriodYears : Nat := 10

/-- Source: DL 139/2009 [corpo] art. 18 n.º 2 (vigor 2015-08-09). Lead time (days) before the term by which the ordinary review request must be filed. -/
def reviewLeadDays : Nat := 180

/-- Source: DL 139/2009 [corpo] art. 18 n.º 1 (vigor 2015-08-09). End of the 10-year period from the registration date (29 Feb rolled to 1 Mar: modelling choice). -/
def reviewTerm (registration : Date) : Date :=
  let t : Date := ⟨registration.y + reviewPeriodYears, registration.m, registration.d⟩
  if t.valid then t else ⟨t.y, 3, 1⟩

/-- Source: DL 139/2009 [corpo] art. 18 n.º 2 (vigor 2015-08-09). Ordinary review request is timely iff filed at least 180 days before the term. -/
def ordinaryRequestTimely (registration request : Date) : Bool :=
  request.toDays + reviewLeadDays ≤ (reviewTerm registration).toDays

/-- Source: DL 139/2009 [corpo] art. 18 n.º 1, n.º 4 (vigor 2015-08-09). A review may be opened: ordinary at the 10-year term, early when relevant changes are known, extraordinary at any time on request of any interested party. -/
def reviewAdmissible (ordinaryTermReached relevantChangesKnown extraordinaryRequest : Bool) : Bool :=
  ordinaryTermReached || relevantChangesKnown || extraordinaryRequest

/-- Source: DL 139/2009 [corpo] art. 18 n.º 3 (vigor 2015-08-09). Longest statutory duration of the imported steps (arts. 13–15): extended parecer, minimum consultation, full decision period. -/
def reviewStatutoryMaxDays (consultationDays : Nat) : Nat :=
  parecerPeriod true + consultationDays + decisionDays

theorem review_statutory_max_exceeds_lead :
    reviewStatutoryMaxDays consultaMinDays > reviewLeadDays := by decide

/-- Even without parecer extension, consultation + full decision period exceed the 180-day lead. -/
theorem consult_plus_decision_lead_gap (c : Nat) (hc : c ≥ consultaMinDays) :
    c + decisionDays + parecerBaseDays > reviewLeadDays := by
  unfold consultaMinDays at hc; unfold decisionDays parecerBaseDays reviewLeadDays; omega

example : reviewTerm ⟨2016, 2, 29⟩ = ⟨2026, 3, 1⟩ := by decide
example : ordinaryRequestTimely ⟨2016, 5, 10⟩ ⟨2025, 11, 11⟩ = true := by decide
example : ordinaryRequestTimely ⟨2016, 5, 10⟩ ⟨2025, 11, 13⟩ = false := by decide

/-! ## Art. 22 n.º 1 (outside the batch) — Commission size -/

/-- Source: DL 139/2009 [corpo] art. 22 n.º 1 a)-d) (vigor 1900-01-01). Commission membership: 2 ex officio + 5 government designees + 2 ANMP designees. -/
def commissionSize : Nat := 2 + 5 + 2

/-! ## Art. 24 — Duração do mandato -/

/-- Source: DL 139/2009 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Term of appointment, in years. -/
def mandateYears : Nat := 3

/-- Source: DL 139/2009 [corpo] art. 24 n.º 1 (vigor 1900-01-01). A (re)appointment is allowed iff the member has served at most one prior term (renewable only once). -/
def appointmentAllowed (priorTerms : Nat) : Bool := priorTerms ≤ 1

/-- Source: DL 139/2009 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Total years a member may serve on consecutive appointments. -/
def maxServiceYears : Nat := mandateYears * 2

theorem mandate_max_six_years (n : Nat) (h : appointmentAllowed n = true) :
    (n + 1) * mandateYears ≤ maxServiceYears := by
  unfold appointmentAllowed at h; unfold maxServiceYears mandateYears; simp at h
  have : n + 1 ≤ 2 := by omega
  omega

/-- Source: DL 139/2009 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Days to appoint a replacement after early cessation. -/
def replacementDays : Nat := 30

/-- Source: DL 139/2009 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Replacement is timely iff within 30 days of the early cessation. -/
def replacementTimely (cessation appointment : Date) : Bool :=
  cessation.toDays ≤ appointment.toDays && appointment.toDays ≤ cessation.toDays + replacementDays

/-- Source: DL 139/2009 [corpo] art. 24 n.º 3 (vigor 1900-01-01). The replacement's term ends when the replaced member's term would have ended (day number). -/
def replacementTermEnd (_appointment : Nat) (replacedTermEnd : Nat) : Nat := replacedTermEnd

theorem replacement_never_extends_term (a e : Nat) : replacementTermEnd a e ≤ e := Nat.le_refl _

/-! ## Art. 25 — Cessação do mandato -/

/-- Categories of members, art. 22 n.º 1 a)-d). -/
inductive MemberCat where
  | presidentIMC      -- a)
  | directorDPI       -- b)
  | govDesignee       -- c)
  | anmpDesignee      -- d)
  deriving DecidableEq, Repr

/-- Source: DL 139/2009 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Unjustified absences in a calendar year that trigger loss of mandate. -/
def absenceLimit : Nat := 3

/-- Source: DL 139/2009 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Loss of mandate: three or more unjustified absences from regularly convened meetings in the same calendar year. -/
def losesMandate (unjustifiedAbsencesThisYear : Nat) : Bool :=
  absenceLimit ≤ unjustifiedAbsencesThisYear

/-- Source: DL 139/2009 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Days to submit a justification, counted from the end of the justifying fact. -/
def justificationDays : Nat := 5

/-- Source: DL 139/2009 [corpo] art. 25 n.º 3 (vigor 1900-01-01). An absence counts as justified iff the justification was submitted within 5 days of the end of the fact and accepted by the president. -/
def absenceJustified (factEnd submitted : Nat) (acceptedByPresident : Bool) : Bool :=
  decide (submitted ≤ factEnd + justificationDays) && acceptedByPresident

/-- Source: DL 139/2009 [corpo] art. 25 n.º 1 a)-d), n.º 4 (vigor 1900-01-01). Functions cease on breach of duties, incompatible impossibility, resignation (only c)/d) members may resign) or loss of mandate (effective with the published exoneration order). -/
def functionsCease (cat : MemberCat) (breachOfDuties incompatibleImpossibility resigned : Bool)
    (unjustifiedAbsences : Nat) (exonerationPublished : Bool) : Bool :=
  breachOfDuties || incompatibleImpossibility ||
  (resigned && (cat == .govDesignee || cat == .anmpDesignee)) ||
  (losesMandate unjustifiedAbsences && exonerationPublished)

/-- Ex officio members (a), b)) cannot end their functions by resignation. -/
theorem ex_officio_resignation_ineffective (n : Nat) :
    functionsCease .presidentIMC false false true n false = false ∧
    functionsCease .directorDPI false false true n false = false := by
  unfold functionsCease losesMandate; simp

/-- Loss of mandate alone does not end functions until the exoneration order is published. -/
theorem loss_needs_publication (c : MemberCat) (n : Nat) :
    functionsCease c false false false n false = false := by
  unfold functionsCease; simp

/-! ## Art. 26 — Deliberações -/

/-- Source: DL 139/2009 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Quorum: five voting members present. -/
def quorum : Nat := 5

/-- Matters of art. 21 n.º 2 subject to the qualified majority. -/
inductive Matter where
  | b_inventoryRequests | c_urgentSafeguard | h_proposeProcedure | other
  deriving DecidableEq, Repr

/-- Source: DL 139/2009 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Matters b), c) and h) of art. 21 n.º 2 need two-thirds of the voting members present. -/
def needsQualified : Matter → Bool
  | .other => false
  | _ => true

/-- Source: DL 139/2009 [corpo] art. 26 n.º 1, n.º 2 (vigor 1900-01-01). A deliberation passes iff quorum is met and the votes in favour reach two-thirds of those present (qualified matters) or exceed half (other matters, simple-majority reading). -/
def passes (m : Matter) (presentVoting favour : Nat) : Bool :=
  decide (quorum ≤ presentVoting) && decide (favour ≤ presentVoting) &&
  (if needsQualified m then decide (2 * presentVoting ≤ 3 * favour) else decide (presentVoting < 2 * favour))

/-- At minimum quorum a qualified deliberation passes with 4 votes, below a majority (5) of the 9-member Commission. -/
theorem qualified_at_quorum_below_full_majority :
    passes .b_inventoryRequests quorum 4 = true ∧ 2 * 4 < commissionSize + 1 ∧ 4 < commissionSize / 2 + 1 := by
  decide

/-- Below quorum nothing passes, even unanimously. -/
theorem no_quorum_no_deliberation (m : Matter) (p f : Nat) (h : p < quorum) : passes m p f = false := by
  unfold passes
  have : decide (quorum ≤ p) = false := by simp; omega
  simp [this]

/-- Qualified majority is never easier than the simple-majority reading. -/
theorem qualified_implies_simple (p f : Nat) (h : passes .c_urgentSafeguard p f = true) :
    passes .other p f = true := by
  unfold passes needsQualified quorum at *
  simp at *
  omega

/-! ## Art. 31 — Entrada em vigor -/

/-- Source: DL 139/2009 [corpo] art. 31 (vigor 1900-01-01). Publication date of the act (DR n.º 113/2009, 2009-06-15, as shown in the DB header). -/
def publication : Date := ⟨2009, 6, 15⟩

/-- Source: DL 139/2009 [corpo] art. 31 (vigor 1900-01-01). Entry into force 30 days after publication (calendar-day reading). -/
def entryIntoForce : Date := publication.addDays 30

theorem entry_into_force : entryIntoForce = ⟨2009, 7, 15⟩ := by decide +kernel

end Law.Acts.DL_139_2009.P007
