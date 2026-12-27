import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 112/2015, Anexo II (Estatuto da Ordem dos Despachantes Oficiais) — batch 014

## Articles formalized
All `anexo2`: 62 (final exam), 64 n.º 1 g), h), i) and n.º 2 (communication deadlines,
collection of contributions), 65 (full exercise of rights; impediment for unpaid contributions), 69
(ineligibility), 74 n.º 3 (majority to open proceedings against the bastonário / council members), 76
(prescription of disciplinary proceedings), 79 (sanctions, fine frames, suspension bands, reincidence,
unanimity for expulsion, removal from office, LPS interdiction, publication), 81 (prescription of sanctions),
85 (defence: 20 days, witness caps), 91 (start of suspension / expulsion, 25-year bar), 92 n.º 2 (majority
for revision), 93 (rehabilitation), 101 n.º 3 (60-day identification), 102-A (equivalence of EU
professional organisations).
Triaged: none.

## Modelling choices and readings
* Calendar-day periods: an act is on time when `act.toDays ≤ trigger.toDays + k` (trigger day not
  counted). `pactDeliveredOnTime` and `defenceOnTime` also refuse an act dated before the trigger,
  because their articles count «a contar da data» of it. Arts. 64 n.ºs 1 g) and 2 and 101 n.º 3 only
  say «no prazo de», so an earlier act is on time there.
  Year periods use `addYears` (same day `n` years later, 29 February clamped to 28).
* Art. 62 n.º 2: grades on the 0–20 scale, here in tenths of a valor. "Superior a 8 valores" in the written
  test (strict), oral ≥ 10 and "no conjunto das duas provas perfaçam no mínimo igual média" read as
  arithmetic mean of the two ≥ 10 (written + oral ≥ 20).
* Art. 64 n.º 2: the late-payment rate is the legal rate (parameter) plus 3 percentage points, in
  milli-percent (`Law.Rate`, + 3000); "majorados de 3 %" read as additive points, not a 3 % multiplier.
* Art. 65 n.º 1: the list is given in two readings, cumulative (`fullExerciseCumulative`) and alternative
  (`fullExerciseAlternative`) — see the finding.
* Art. 65 n.º 2 «por um período superior a três meses» is counted between two dates, from the day
  the non-payment begins (`addMonths`, Código Civil art. 279 c)): more than three months is from the
  day after the corresponding one.
* Art. 74 n.º 3 "maioria absoluta" (assembleia representativa): more than half of the votes cast
  (abstentions count as cast). Art. 92 n.º 2 says "maioria absoluta dos membros": more than half of the
  members of the conselho deontológico (its size is a parameter; not in this batch).
* Art. 76: the start is the infraction date (n.º 1) or, for officeholders, the date they leave office
  (n.º 2); the term is 3 years or the longer criminal limitation period (n.º 3); each interruption (n.º 8:
  notification of instauration or of the accusation) restarts the term (n.º 9) — taken from the later of
  the base start and the last interruption (reading); suspension days (n.º 5) extend the term, with the
  n.º 5 b) suspension capped at 2 years = 730 days (n.º 6, years counted as 365 days here). The one-year
  bar of n.º 4 runs from the first knowledge by any organ of the Order, independently.
* Art. 79 n.º 4: suspension in whole months; band a) 1–6, b) 7–23, c) 25–120 (strict "superior"/"inferior").
  Art. 79 n.º 2 says "repreensão escrita" where n.º 1 b) says "repreensão registada": read as the same
  sanction (drafting slip, not a finding).
* Art. 79 n.º 8: reincidence if the new infraction is committed within 2 years of an infraction of the
  same type (`addYears`, last day included).
* Art. 91 n.º 5: the 25-year bar is counted from notification of the expulsion (n.º 2 sets that as the start
  of the sanction).
* Art. 102-A: votes counted as integers; "maioritariamente" = strictly more than half.

## Findings
* `suspension_two_years_unavailable` (art. 79 n.º 4): band b) is "superior a seis meses e inferior a dois
  anos" and band c) "superior a dois anos e até 10 anos"; a suspension of exactly two years fits no band,
  although n.º 1 d) allows any suspension "até 10 anos". Every other whole-month duration 1–120 has
  exactly one band (`suspension_band_unique`, `suspension_band_total_except_24`). Depends on reading
  "superior"/"inferior" strictly (the ordinary meaning, the same words "até" being used for inclusive limits).
* `cumulative_payer_ineligible`, `alternative_suspended_exempt_eligible` (art. 65 n.º 1 with art. 69
  a)): n.º 1 gives full exercise of rights to the members who «a) Beneficiem do regime de isenção de
  quotas; b) Não se encontrem em situação de suspensão». The list leaves out whoever pays the quotas
  and does not say how the two alíneas combine. Only this defect of the list is claimed. That a
  member who pays is ineligible (cumulative) is not: by n.º 2 only «O não pagamento de contribuições
  por um período superior a três meses» bars a member. Nor is it claimed that a suspended member who
  is exempt is eligible (alternative; suspension is itself a ground of exemption, art. 63 g)). The
  2015 text (annex I of the same act) already had the same n.º 1.

## Other theorems (no findings)
* `exam_written_below_ten_needs_compensation`, `exam_minimum_written` (art. 62).
* `dolo_ineligibility_implies_removal`: any sanction that makes a member ineligible under art. 69 b)
  (≥ multa) also removes him from office under art. 79 n.º 10.
* `prescription_b_capped`, `officeholder_unbounded` (art. 76): the n.º 5 b) suspension is capped; an
  officeholder's term does not start while in office.
* `sanction_prescription_monotone` (art. 81).
* `witness_total_binds` (art. 85 n.º 5): with 4 or more facts the total cap of 10 binds.
* `rehabilitation_inside_bar` (arts. 91 n.º 5 and 93): rehabilitation can be requested while the 25-year
  bar still runs; the effects of rehabilitation are not stated in these articles (note, not a finding).
* `no_capital_stricter` (art. 102-A).

## Left out
Art. 62 n.ºs 1, 3 (composition of the exam and jury); art. 64 n.º 1 a)–f), j)–o) (duties turning on
judgment or without a deadline); art. 74 n.ºs 1–2 (procedure); art. 85 n.ºs 1, 3–4 (content of the
defence); art. 91 n.º 1 (competence); art. 92 n.º 1 grounds (judgment, kept as a `Bool`); art. 101 n.ºs 1,
2, 4 (references to Lei 9/2009, Lei 2/2013 and customs legislation).
-/

namespace Law.Acts.Lei_112_2015.P014

open Law

/-! ## Calendar helpers -/

/-- `act` is within `k` calendar days after `trigger` (trigger day not counted, last day counted). -/
def withinDays (trigger act : Date) (k : Nat) : Prop := act.toDays ≤ trigger.toDays + k

instance (t a : Date) (k : Nat) : Decidable (withinDays t a k) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- Same day `n` years later (29 February → 28 February in a common year). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Art. 62 — final exam -/

/-- Source: Lei 112/2015 [anexo2] art. 62 n.º 2 (vigor 2024-03-01). Pass iff written > 8 valores, oral ≥ 10
and mean of both ≥ 10 (grades in tenths of a valor). -/
def examPassed (written oral : Nat) : Prop :=
  written > 80 ∧ oral ≥ 100 ∧ written + oral ≥ 200

instance (w o : Nat) : Decidable (examPassed w o) := by unfold examPassed; infer_instance

theorem exam_written_below_ten_needs_compensation (w o : Nat) (h : examPassed w o) (hw : w < 100) :
    o > 100 := by
  unfold examPassed at h; omega

theorem exam_minimum_written : examPassed 81 119 ∧ ¬ examPassed 80 200 := by decide

/-! ## Art. 64 — duties with deadlines; collection of contributions -/

/-- Source: Lei 112/2015 [anexo2] art. 64 n.º 1 g) (vigor 2024-03-01). A change of professional domicile or
other relevant occurrence is communicated to the Order within 30 days. -/
def changeCommunicatedOnTime (change communication : Date) : Prop := withinDays change communication 30

/-- Source: Lei 112/2015 [anexo2] art. 64 n.º 1 h) (vigor 2024-03-01). Constituting or amending the statute
of a sociedade de despachantes oficiais requires prior authorisation of the conselho diretivo. -/
def companyActLawful (authorisedByConselhoDiretivo : Bool) : Bool := authorisedByConselhoDiretivo

/-- Source: Lei 112/2015 [anexo2] art. 64 n.º 1 i) (vigor 2024-03-01). The updated articles of association
are delivered to the conselho diretivo within 30 days of the constitution or amendment. -/
def pactDeliveredOnTime (constitutionOrAmendment delivery : Date) : Prop :=
  constitutionOrAmendment.toDays ≤ delivery.toDays ∧ withinDays constitutionOrAmendment delivery 30

/-- Source: Lei 112/2015 [anexo2] art. 64 n.º 2 (vigor 2024-03-01). After the treasurer's registered-letter
notice, the contribution is paid within 15 days. -/
def contributionPaidAfterNotice (notice payment : Date) : Prop := withinDays notice payment 15

/-- Source: Lei 112/2015 [anexo2] art. 64 n.º 2 (vigor 2024-03-01). Interest on contributions collected after
notice: legal rate plus 3 percentage points (milli-percent). -/
def lateInterestRate (legalRate : Rate) : Rate := legalRate + 3000

/-! ## Art. 65 — full exercise of rights -/

/-- Source: Lei 112/2015 [anexo2] art. 65 n.º 1 (vigor 2024-03-01). Cumulative reading of a) and b). -/
def fullExerciseCumulative (quotaExempt suspended : Bool) : Bool := quotaExempt && !suspended

/-- Source: Lei 112/2015 [anexo2] art. 65 n.º 1 (vigor 2024-03-01). Alternative reading of a) or b). -/
def fullExerciseAlternative (quotaExempt suspended : Bool) : Bool := quotaExempt || !suspended

/-- Source: Lei 112/2015 [anexo2] art. 65 n.º 2 (vigor 2024-03-01). Non-payment of contributions for more than
three months, after prior notice, bars participation in the Order's institutional life and use of its
services while it lasts. -/
def impededForNonPayment (unpaidSince today : Date) (priorNoticeGiven stillUnpaid : Bool) : Bool :=
  decide (Law.Prazos.addMonths unpaidSince 3 < today) && priorNoticeGiven && stillUnpaid

/-- Unpaid since 15 January 2025: three months end on 15 April; from the 16th the member is barred.
-/
example : [15, 16].map (fun d =>
    impededForNonPayment ⟨2025, 1, 15⟩ ⟨2025, 4, d⟩ true true) = [false, true] := by
  decide +kernel

/-! ## Art. 79 — sanctions -/

/-- Sanctions of art. 79 n.º 1 (plus the LPS form of n.º 6), in increasing order of severity. -/
inductive Sanction
  | reprimand | registeredReprimand | fine | suspension | expulsion | definitiveInterdiction
  deriving DecidableEq, Repr

/-- Severity rank (art. 79 n.º 1 order; the n.º 6 interdiction replaces suspension/expulsion). -/
def Sanction.rank : Sanction → Nat
  | .reprimand => 0 | .registeredReprimand => 1 | .fine => 2
  | .suspension => 3 | .expulsion => 4 | .definitiveInterdiction => 4

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 1 c) (vigor 1900-01-01). Fine frame in cents:
50–100 000 € for natural persons, 100–200 000 € for legal persons. -/
def fineBounds (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (10000, 20000000) else (5000, 10000000)

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 1 c) (vigor 1900-01-01). A fine is within its frame. -/
def fineLawful (legalPerson : Bool) (amount : Cents) : Prop :=
  (fineBounds legalPerson).1 ≤ amount ∧ amount ≤ (fineBounds legalPerson).2

/-- Suspension bands of art. 79 n.º 4. -/
inductive SuspensionBand | upTo6 | over6Under24 | over24UpTo120
  deriving DecidableEq, Repr

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 4 (vigor 1900-01-01). Whether a suspension of `m` whole months
fits a band: a) ≤ 6 months; b) > 6 and < 24; c) > 24 and ≤ 120. -/
def fitsBand : SuspensionBand → Nat → Bool
  | .upTo6, m => 1 ≤ m && m ≤ 6
  | .over6Under24, m => 6 < m && m < 24
  | .over24UpTo120, m => 24 < m && m ≤ 120

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 1 d) (vigor 1900-01-01). Suspension "até 10 anos". -/
def suspensionWithinGeneralCap (m : Nat) : Bool := 1 ≤ m && m ≤ 120

/-- Some band of art. 79 n.º 4 admits `m` months. -/
def someBand (m : Nat) : Bool :=
  fitsBand .upTo6 m || fitsBand .over6Under24 m || fitsBand .over24UpTo120 m

theorem suspension_two_years_unavailable :
    suspensionWithinGeneralCap 24 = true ∧ someBand 24 = false := by decide

theorem suspension_band_total_except_24 :
    ∀ m : Fin 121, (suspensionWithinGeneralCap m.val && m.val != 24) = someBand m.val := by decide

theorem suspension_band_unique :
    ∀ m : Fin 121, ∀ b₁ b₂ : SuspensionBand,
      fitsBand b₁ m.val = true → fitsBand b₂ m.val = true → b₁ = b₂ := by
  intro m b₁ b₂ h₁ h₂
  cases b₁ <;> cases b₂ <;> simp [fitsBand] at h₁ h₂ ⊢ <;> omega

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 6 (vigor 1900-01-01). For providers under free provision of
services, suspension and expulsion take the form of definitive interdiction of activity in Portugal. -/
def appliedSanction (freeProvision : Bool) (s : Sanction) : Sanction :=
  match freeProvision, s with
  | true, .suspension => .definitiveInterdiction
  | true, .expulsion => .definitiveInterdiction
  | _, s => s

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 8 (vigor 1900-01-01). Reincidence: an infraction committed within
two years of an earlier infraction of the same type. -/
def reincidence (sameType : Bool) (earlier later : Date) : Prop :=
  sameType = true ∧ earlier.toDays ≤ later.toDays ∧ later.toDays ≤ (addYears earlier 2).toDays

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 9 (vigor 1900-01-01). Expulsion only by unanimous deliberation of
the conselho deontológico (every member voting votes for; at least one vote). -/
def expulsionApproved (forV against abst : Nat) : Prop := forV ≥ 1 ∧ against = 0 ∧ abst = 0

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 10 (vigor 1900-01-01). A sanction more severe than registered
reprimand removes an officeholder from office immediately. -/
def removedFromOffice (holdsOffice : Bool) (s : Sanction) : Bool := holdsOffice && decide (s.rank > 1)

/-- Source: Lei 112/2015 [anexo2] art. 79 n.º 11 (vigor 1900-01-01). Suspension and expulsion are communicated to
the Autoridade Tributária e Aduaneira and published in the 2.ª série of the DR; the rest are only published. -/
def communicatedToAT (s : Sanction) : Bool :=
  match s with
  | .suspension | .expulsion | .definitiveInterdiction => true
  | _ => false

/-! ## Art. 69 — ineligibility -/

/-- Source: Lei 112/2015 [anexo2] art. 69 (vigor 2024-03-01). Eligible iff in full exercise of rights (a),
no sanction ≥ multa for dolo in the two years before the election (b), and not in the governing bodies of a
sector trade union or employers' association (c). -/
def eligible (fullExercise : Bool) (dolusSanctionWithin2y : Option Sanction) (inSectorAssociationBody : Bool) :
    Bool :=
  fullExercise &&
  (match dolusSanctionWithin2y with
   | some s => decide (s.rank < 2)
   | none => true) &&
  !inSectorAssociationBody

/-- Finding, in the list of art. 65 n.º 1 only: with a) and b) cumulative, a member who pays the
quotas would be ineligible. It is not the effect of the law, since n.º 2 bars only whoever does not
pay. -/
theorem cumulative_payer_ineligible (s : Option Sanction) (c : Bool) :
    eligible (fullExerciseCumulative false false) s c = false := by
  simp [eligible, fullExerciseCumulative]

/-- With a) and b) alternative, a suspended member who is exempt from quotas would be eligible. Like
the cumulative reading, it shows that the list does not say how its alíneas combine. -/
theorem alternative_suspended_exempt_eligible :
    fullExerciseAlternative true true = true ∧ eligible (fullExerciseAlternative true true) none false = true := by
  decide

theorem dolo_ineligibility_implies_removal (s : Sanction) (fe c : Bool)
    (h : eligible fe (some s) c = false) (hfe : fe = true) (hc : c = false) :
    removedFromOffice true s = true := by
  subst hfe hc
  cases s <;> simp_all [eligible, removedFromOffice, Sanction.rank]

/-! ## Arts. 74 n.º 3 and 92 n.º 2 — majorities -/

/-- Source: Lei 112/2015 [anexo2] art. 74 n.º 3 (vigor 2024-03-01). Proceedings against the bastonário or a
serving member of the conselho deontológico / de supervisão only by deliberation of the assembleia
representativa by absolute majority (more than half of votes cast); otherwise any organ refers the facts. -/
def proceedingsMayOpen (protectedOfficeholder : Bool) (forV against abst : Nat) : Prop :=
  protectedOfficeholder = false ∨ 2 * forV > forV + against + abst

/-- Source: Lei 112/2015 [anexo2] art. 92 n.º 2 (vigor 1900-01-01). Revision of a final disciplinary decision
(n.º 1 grounds as input) needs the votes of more than half of the members of the conselho deontológico. -/
def revisionGranted (groundsOfN1 : Bool) (members forV : Nat) : Prop :=
  groundsOfN1 = true ∧ 2 * forV > members

/-! ## Art. 76 — prescription of disciplinary proceedings -/

/-- Inputs to art. 76. -/
structure ProcFacts where
  infraction : Date
  /-- `some d`: an officeholder who left office on `d` (n.º 2); `none` for others. -/
  leftOffice : Option Date
  /-- Criminal limitation period in years when the facts are also a crime (n.º 3). -/
  criminalYears : Option Nat
  /-- Last notification of instauration or accusation (n.ºs 8–9). -/
  lastInterruption : Option Date
  /-- Days suspended under n.º 5 a) (criminal proceedings). -/
  suspA : Nat
  /-- Days suspended under n.º 5 b) (final decision not notifiable, imputable to the defendant). -/
  suspB : Nat

/-- Source: Lei 112/2015 [anexo2] art. 76 n.ºs 1–3 (vigor 1900-01-01). Term in years: 3, or the criminal
limitation period when longer. -/
def termYears (f : ProcFacts) : Nat :=
  match f.criminalYears with
  | some c => max 3 c
  | none => 3

/-- Source: Lei 112/2015 [anexo2] art. 76 n.ºs 1, 2, 8, 9 (vigor 1900-01-01). Start of the running term:
infraction (n.º 1) or end of office (n.º 2), restarted by the last interruption (n.º 9). -/
def termStart (f : ProcFacts) : Date :=
  let base := f.leftOffice.getD f.infraction
  match f.lastInterruption with
  | some i => if base.toDays ≤ i.toDays then i else base
  | none => base

/-- Source: Lei 112/2015 [anexo2] art. 76 n.ºs 5–7 (vigor 1900-01-01). Suspended days added to the term; the
n.º 5 b) suspension counts for at most two years (730 days). -/
def suspendedDays (f : ProcFacts) : Nat := f.suspA + min f.suspB 730

/-- Source: Lei 112/2015 [anexo2] art. 76 (vigor 1900-01-01). Last day before prescription under n.ºs 1–3, 5–9. -/
def prescriptionDay (f : ProcFacts) : Nat :=
  (addYears (termStart f) (termYears f)).toDays + suspendedDays f

/-- Source: Lei 112/2015 [anexo2] art. 76 n.º 4 (vigor 1900-01-01). Prescribed if proceedings were not opened
within one year of the first knowledge of the infraction by any organ of the Order. -/
def lateOpening (knowledge : Option Date) (opened : Option Date) (today : Date) : Prop :=
  match knowledge with
  | none => False
  | some k =>
    let limit := (addYears k 1).toDays
    match opened with
    | some o => o.toDays > limit
    | none => today.toDays > limit

/-- Source: Lei 112/2015 [anexo2] art. 76 (vigor 1900-01-01). The right to discipline has prescribed on `today`.
`stillInOffice`: an officeholder whose functions have not ceased (n.º 2: the term has not started). -/
def procPrescribed (f : ProcFacts) (stillInOffice : Bool) (knowledge opened : Option Date) (today : Date) : Prop :=
  (stillInOffice = false ∧ today.toDays > prescriptionDay f) ∨ lateOpening knowledge opened today

theorem prescription_b_capped (f : ProcFacts) (h : f.suspB ≥ 730) :
    prescriptionDay f = prescriptionDay { f with suspB := 730 } := by
  simp only [prescriptionDay, suspendedDays, termStart, termYears]
  rw [Nat.min_eq_right h, Nat.min_self]

theorem officeholder_unbounded (f : ProcFacts) (today : Date) :
    ¬ procPrescribed f true none none today := by
  simp [procPrescribed, lateOpening]

/-! ## Art. 81 — prescription of sanctions -/

/-- Source: Lei 112/2015 [anexo2] art. 81 (vigor 1900-01-01). Prescription of sanctions in years: reprimands 2,
fine 4, suspension / expulsion / definitive interdiction 5. -/
def sanctionPrescriptionYears : Sanction → Nat
  | .reprimand | .registeredReprimand => 2
  | .fine => 4
  | .suspension | .expulsion | .definitiveInterdiction => 5

theorem sanction_prescription_monotone :
    ∀ a b : Sanction, a.rank ≤ b.rank → sanctionPrescriptionYears a ≤ sanctionPrescriptionYears b := by
  intro a b; cases a <;> cases b <;> decide

/-! ## Art. 85 — defence -/

/-- Source: Lei 112/2015 [anexo2] art. 85 n.º 2 (vigor 1900-01-01). The defence is filed within 20 days of
notification of the accusation. -/
def defenceOnTime (notification filing : Date) : Prop :=
  notification.toDays ≤ filing.toDays ∧ withinDays notification filing 20

/-- Source: Lei 112/2015 [anexo2] art. 85 n.º 5 (vigor 1900-01-01). At most 3 witnesses per fact and 10 in total. -/
def witnessesAdmissible (perFact : List Nat) : Prop :=
  (∀ w ∈ perFact, w ≤ 3) ∧ perFact.foldr (· + ·) 0 ≤ 10

theorem witness_total_binds : ¬ witnessesAdmissible [3, 3, 3, 3] := by
  simp [witnessesAdmissible]

/-! ## Art. 91 — execution -/

/-- Source: Lei 112/2015 [anexo2] art. 91 n.ºs 2–3 (vigor 1900-01-01). Start of a suspension: the notification
day; if registration was cancelled or suspended at that date (or an earlier suspension is running), the day
after it is lifted / re-registration / the earlier suspension ends (`unblocked`). -/
def suspensionStart (notification : Date) (unblocked : Option Date) : Date :=
  match unblocked with
  | some u => u.addDays 1
  | none => notification

/-- Source: Lei 112/2015 [anexo2] art. 91 n.º 4 (vigor 1900-01-01). A member who asked for cancellation or
suspension of registration while proceedings or a suspension were pending may represent before customs
only after the proceedings end or the suspension is served. -/
def mayRepresentAfterWithdrawal (requestedWhilePending pendingResolved : Bool) : Bool :=
  !requestedWhilePending || pendingResolved

/-- Source: Lei 112/2015 [anexo2] art. 91 n.º 5 (vigor 1900-01-01). After expulsion, customs representation is
barred for 25 years from notification. -/
def expulsionBarActive (notification today : Date) : Prop :=
  notification.toDays ≤ today.toDays ∧ today.toDays < (addYears notification 25).toDays

/-! ## Art. 93 — rehabilitation -/

/-- Source: Lei 112/2015 [anexo2] art. 93 (vigor 2024-03-01). An expelled member may be subject to
rehabilitation if more than five years have passed since the expulsion decision and good conduct is shown. -/
def rehabilitationAdmissible (decision request : Date) (goodConduct : Bool) : Prop :=
  request.toDays > (addYears decision 5).toDays ∧ goodConduct = true

theorem rehabilitation_inside_bar :
    rehabilitationAdmissible ⟨2020, 1, 10⟩ ⟨2026, 1, 10⟩ true ∧
    expulsionBarActive ⟨2020, 1, 10⟩ ⟨2026, 1, 10⟩ := by
  unfold rehabilitationAdmissible expulsionBarActive; decide

/-! ## Arts. 101 and 102-A — EU professionals and organisations -/

/-- Source: Lei 112/2015 [anexo2] art. 101 n.º 3 (vigor 2024-03-01). A professional organisation joined after
the recognition request is identified to the Order within 60 days. -/
def organisationIdentifiedOnTime (fact identification : Date) : Prop := withinDays fact identification 60

/-- Inputs to art. 102-A. -/
structure EUOrg where
  managerIsProfessional : Bool
  hasShareCapital : Bool
  totalVotes : Nat
  /-- Votes held by the professionals themselves. -/
  professionalVotes : Nat
  /-- Votes held by other organisations whose capital and votes belong mostly to such professionals. -/
  qualifyingOrgVotes : Nat

/-- Source: Lei 112/2015 [anexo2] art. 102-A (vigor 2024-03-01). A permanent representation of an EU/EEA
organisation is treated as a sociedade de despachantes oficiais iff its manager is a professional and the
majority of voting capital belongs to professionals and/or qualifying organisations (n.º 1) — or, without
share capital, the majority of voting rights belongs to the professionals (n.º 2). -/
def equatedToCompany (o : EUOrg) : Prop :=
  o.managerIsProfessional = true ∧
  (if o.hasShareCapital then 2 * (o.professionalVotes + o.qualifyingOrgVotes) > o.totalVotes
   else 2 * o.professionalVotes > o.totalVotes)

theorem no_capital_stricter (o : EUOrg) (h : equatedToCompany { o with hasShareCapital := false }) :
    equatedToCompany { o with hasShareCapital := true } := by
  simp only [equatedToCompany, if_true, if_false, Bool.false_eq_true] at *
  exact ⟨h.1, by omega⟩

end Law.Acts.Lei_112_2015.P014
