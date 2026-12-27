import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 101/2015 (Estatuto da Ordem dos Economistas), batch 016 — elections, referendum, fees, discipline

## Articles formalized (all from `Lei 101/2015 [anexo2]`)
* 62: posse of those elected in ordinary elections by 31 December of the year before the mandate; the
  non-elective posts of the conselho da profissão are appointed within 30 days of the posse, which ends the
  mandate of the previous holders.
* 63-A: binding force of the internal referendum (> 1/2 of the enrolled members vote, or > 66 % yes with
  participation > 40 %).
* 66 n.º 3: the quota of retired members is reduced by 50 %.
* 73 n.ºs 3, 5: suspension of the disciplinary process pending criminal proceedings, at most 18 months; after
  that the question is decided in the disciplinary process.
* 74: prescription of the procedure (3 years, or the longer criminal term; start by kind of infraction; one
  year from knowledge to start the process; interruptions; suspensions, the n.º 8 b) one capped at 2 years).
* 80: the sanction ladder (advertência; multa of 1–10 annual quotas; suspensão 6 months–10 years; expulsão),
  which sanction fits which case, destitution from office (n.º 6), reincidence (n.º 9).
* 81: attenuating and aggravating circumstances (the decidable ones computed).
* 82: accessory ineligibility for at most 15 years, cumulative with a sanction.
* 84: suspension of sanctions below expulsion for 1–5 years; cessation on a final accusation in a new process.
* 85: suspension > 2 years and expulsion only after public hearing and by 2/3 of the members of the organ.
* 88: 30-day payment period for fines; suspension of inscription on default, lifted only after payment.
* 90: prescription of sanctions (2 / 4 / 5 years).
* 91 n.ºs 1, 4: cadastro; advertência and multa erased 5 years after compliance.
* 93 n.ºs 6–9: provisional suspension of the process for advertência-level infractions, with a caução of
  1–5 annual quotas (1–10 for legal persons) payable within 10 working days, refunded on compliance.
* 95: preventive suspension (hearing or no-show, 2/3 of members in office, only for c)/d) infractions,
  at most 3 months, credited against a suspension sanction).
* 99: rehabilitation after expulsion (more than 15 years after trânsito em julgado, good conduct, request).

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* Durations in months (ℕ) unless stated; dates use `Law.Date`. "Cinco/quinze anos após" is `plusYears`
  (same day and month); a 29 February start gives an invalid date (not resolved).
* "30 dias" (arts. 62 n.º 3, 88 n.º 1) are calendar days (`Date.addDays`); the "10 dias úteis" of art. 93
  n.º 7 a) are an input count of working days (no holiday calendar).
* Judgment facts (good conduct, merit, gravity of the infraction, "gravemente lesiva", culpability, the
  organ's decisions) are `Bool` inputs. The annual quota `q` (cents) and the alçada of the Relação are
  parameters.
* Art. 80 n.º 1 b): "uma quota anual até 10 quotas anuais" is read with the annual quota owed by the member
  (`q`); for a retired member that quota is halved by art. 66 n.º 3 (`retired_fine_cap_halved`). Reading
  `standard` (the full quota) is also possible; the statute does not say.
* Art. 80 n.º 4 is ambiguous: reading `conj` = reincidence *and* gravely harmful; reading `disj` = either.
  Both are subject to Lei 2/2013 art. 18 n.ºs 3–5 ("sem prejuízo"): suspension only for grave / very grave
  infractions in professional practice, except culpable non-payment of quotas for more than 12 months, which
  voluntary payment bars or extinguishes.
* Art. 74 n.º 8 a) suspension is bounded through art. 73 n.º 3 (18 months); n.º 8 b) by n.º 9 (24 months).
* Art. 63-A: the 40 % participation is read against the same denominator (enrolled members).

## Notes (not findings)
* `referendum_matches_lapp`: art. 63-A reproduces Lei 2/2013 art. 21 n.º 5 (`Ordens.binding`), with the
  denominator "membros efetivos inscritos nos cadernos eleitorais" instead of "membros da associação";
  since the rule is antitone in the denominator, a smaller roll only makes binding easier
  (`roll_denominator_easier`).
* `reincident_leve_never_suspended`: via the "sem prejuízo" of art. 80 n.º 4, the branch "reincidência de
  infração ... punida com ... advertência" only bites when the new infraction is itself grave or very grave.
* `fine_default_suspends_fast`: art. 88 n.º 2 suspends the inscription for a fine unpaid after 30 days, with
  no culpability or 12-month condition, while unpaid quotas need both (Lei 2/2013 art. 18 n.º 4). Read as an
  enforcement measure, not the disciplinary sanction of art. 18 n.º 3; a tension, not a contradiction.
* `coletiva_caucao_reaches_max_fine`: for legal persons the caução of art. 93 n.º 7 a), imposed for an
  advertência-level infraction, can reach the maximum fine for grave infractions (10 quotas); it is refunded
  on compliance (n.º 9).
* `preventive_easier_than_final`: art. 95 n.º 1 counts 2/3 of members "em efetividade de funções", art. 85
  n.º 2 2/3 "dos membros do órgão"; with vacancies, preventive suspension can pass with votes that would not
  impose the final sanction. `preventive_not_credited_unless_suspension`: art. 95 n.º 3 credits only a
  suspension sanction.
* `proc_bound`, `proc_bound_attained`, `econ_bound_below_osae`: with both interruptions and maximal
  suspensions, a procedure (3-year base) can run up to 148 months after the facts (OSAE: 202).
* `heavy_iff_destitution`: arts. 80 n.º 6 and 85 use the same "suspensão superior a dois anos / expulsão"
  threshold. `nomination_spills_into_mandate_year`: with posse on 31 December, the 30-day appointment window
  of art. 62 n.º 3 ends on 30 January of the mandate year; the outgoing holders stay until then.
* Art. 99 n.º 2 refers to "n.os 2 a 4 do artigo 91.º" for publicity; those paragraphs manage the cadastro
  (no publicity rule). Read "com as necessárias adaptações" as averbamento in the cadastro; drafting slip.
* Art. 90 does not say from when sanctions prescribe; `prescriptionMonths` gives only the length.

## Findings
None.

## Left out
* Art. 62 n.º 2 (who confers posse), art. 66 n.ºs 1–2 (amounts and payment modes left to regulation),
  art. 73 n.ºs 1–2, 4, 6–8 (independence and communication duties), art. 80 n.ºs 7–8 (attenuated attempt,
  duty still owed), the open weighing of arts. 81 n.º 1 / 82 n.º 2 / 84 n.º 1, art. 91 n.ºs 2–3, art. 93
  n.ºs 1–5 (choice of form of process).
-/

namespace Law.Acts.Lei_101_2015.P016

open Law

/-- Same day and month, `k` years later (calendar-year arithmetic). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-! ## Art. 62 — posse and appointments -/

/-- Source: Lei 101/2015 [anexo2] art. 62 n.º 1 (vigor 1900-01-01). Members elected in ordinary elections
take office by 31 December of the year before the start of their mandate (`startYear`). -/
def posseDeadline (startYear : Nat) : Date := ⟨startYear - 1, 12, 31⟩

def posseOnTime (startYear : Nat) (posse : Date) : Prop := posse ≤ posseDeadline startYear

/-- Source: Lei 101/2015 [anexo2] art. 62 n.º 3 (vigor 1900-01-01). The non-elective posts of the conselho
da profissão are appointed within at most 30 days of the posse. -/
def nominationDeadline (posse : Date) : Date := posse.addDays 30

/-- Source: Lei 101/2015 [anexo2] art. 62 n.º 3 (vigor 1900-01-01). The previous holders' mandate ends with
the appointment: they are in office on `today` iff no appointment has been made by then. -/
def previousHolderInOffice (appointment : Option Date) (today : Date) : Prop :=
  match appointment with
  | some a => today < a
  | none => True

/-- With posse on the last allowed day, the appointment window runs to 30 January of the mandate year,
and an appointment on that day leaves the outgoing holders in office on 1 January. -/
theorem nomination_spills_into_mandate_year :
    posseOnTime 2027 ⟨2026, 12, 31⟩ ∧ nominationDeadline ⟨2026, 12, 31⟩ = ⟨2027, 1, 30⟩ ∧
    previousHolderInOffice (some ⟨2027, 1, 30⟩) ⟨2027, 1, 1⟩ := by
  unfold posseOnTime posseDeadline nominationDeadline previousHolderInOffice
  decide

/-! ## Art. 63-A — binding referendum -/

/-- Source: Lei 101/2015 [anexo2] art. 63-A (vigor 2024-03-01). Binding if voters exceed half the effective
members on the electoral rolls (`roll`), or the proposal obtains more than 66 % of the votes with
participation above 40 %. `v` voters, `y` yes votes. -/
def econBinding (roll v y : Nat) : Prop := 2 * v > roll ∨ (100 * y > 66 * v ∧ 100 * v > 40 * roll)

/-- Same test as Lei 2/2013 art. 21 n.º 5 (as encoded in `Law.Profissoes.Ordens.binding`). -/
theorem referendum_matches_lapp (m v y : Nat) : econBinding m v y ↔ Law.Profissoes.Ordens.binding m v y :=
  Iff.rfl

/-- If the roll is smaller than the full membership, binding under the full-membership test implies
binding under art. 63-A, not conversely. -/
theorem roll_denominator_easier (roll m v y : Nat) (h : roll ≤ m)
    (hb : Law.Profissoes.Ordens.binding m v y) : econBinding roll v y := by
  unfold Law.Profissoes.Ordens.binding econBinding at *; omega

theorem roll_denominator_strict :
    econBinding 90 46 10 ∧ ¬ Law.Profissoes.Ordens.binding 100 46 10 := by
  unfold econBinding Law.Profissoes.Ordens.binding; omega

/-! ## Art. 66 — quotas -/

/-- Source: Lei 101/2015 [anexo2] art. 66 n.º 3 (vigor 1900-01-01). The quota of retired members is
reduced by 50 % (exact, in units of 10⁻⁵ cent: `scaled q r` with `r` in milli-percent). -/
def quotaScaled (q : Cents) (retired : Bool) : Int :=
  if retired then Law.scaled q 50000 else Law.scaled q 100000

/-! ## The sanction ladder (art. 80) -/

/-- Source: Lei 101/2015 [anexo2] art. 80 n.º 1 (vigor 2024-03-01). a) advertência; b) multa (cents);
c) suspensão da inscrição (months); d) expulsão. -/
inductive Sanction
  | adv | multa (c : Int) | susp (m : Nat) | expulsao
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 80 n.º 1 b)–c) (vigor 2024-03-01). Fine of one to ten annual quotas
(`q`, cents); suspension between six months and ten years. -/
def Sanction.valid (q : Int) : Sanction → Prop
  | .multa c => q ≤ c ∧ c ≤ 10 * q
  | .susp m => 6 ≤ m ∧ m ≤ 120
  | _ => True

def Sanction.rank : Sanction → Nat
  | .adv => 0 | .multa _ => 1 | .susp _ => 2 | .expulsao => 3

/-- Reading `own` of art. 80 n.º 1 b) with art. 66 n.º 3: a retired member's maximum fine is ten halved
quotas, i.e. five full quotas (scaled units). -/
theorem retired_fine_cap_halved (q : Int) :
    10 * quotaScaled q true = 5 * quotaScaled q false := by
  unfold quotaScaled Law.scaled; simp; omega

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Inputs to art. 80 n.ºs 2–5 (and Lei 2/2013 art. 18 n.ºs 3–5, which n.º 4 preserves). -/
structure Case where
  gravity : Gravity
  inProfession : Bool
  /-- reincident (n.º 9) in an infraction punished with advertência or multa -/
  reincidentLight : Bool
  /-- gravely harmful to the honour or property of others or equivalent values (judgment) -/
  gravelyHarmful : Bool
  /-- culpable non-payment of quotas, and the day since which they are unpaid -/
  culpableQuota : Bool
  quotaUnpaidSince : Date
  today : Date
  /-- quotas in debt paid voluntarily -/
  voluntarilyPaid : Bool
  /-- affects dignity and prestige so as to rule out participation definitively (judgment) -/
  dignityDestroyed : Bool
  /-- reincident in infractions punished with suspension for gravely harmful conduct -/
  reincidentSuspGrave : Bool

/-- Source: Lei 2/2013 [corpo] art. 18 n.ºs 3–5 (vigor 2023-04-27). Suspension only for grave / very grave
infractions in professional practice, except culpable non-payment of quotas over 12 months, unless the
quotas were paid voluntarily. -/
def lappSuspAllowedInfraction (k : Case) : Prop := k.gravity ≠ .leve ∧ k.inProfession = true
def lappSuspAllowedQuota (k : Case) : Prop :=
  k.culpableQuota = true ∧ Law.Prazos.addMonths k.quotaUnpaidSince 12 < k.today ∧
    k.voluntarilyPaid = false

/-- Unpaid since 10 January 2025: more than twelve months from 11 January 2026 on, although only
twelve are complete. -/
example :
    let k : Date → Case :=
      fun t => ⟨.leve, true, false, false, true, ⟨2025, 1, 10⟩, t, false, false, false⟩
    ¬ lappSuspAllowedQuota (k ⟨2026, 1, 10⟩) ∧ lappSuspAllowedQuota (k ⟨2026, 1, 11⟩) := by
  unfold lappSuspAllowedQuota
  decide

/-- Source: Lei 101/2015 [anexo2] art. 80 n.º 4 (vigor 2024-03-01). Suspension, reading `conj`
(reincidence *and* gravely harmful) or `disj` (either), plus the quota case; subject to Lei 2/2013. -/
def suspApplicable (conj : Bool) (k : Case) : Prop :=
  (lappSuspAllowedInfraction k ∧
    (if conj then k.reincidentLight = true ∧ k.gravelyHarmful = true
     else k.reincidentLight = true ∨ k.gravelyHarmful = true)) ∨
  lappSuspAllowedQuota k

/-- Source: Lei 101/2015 [anexo2] art. 80 n.ºs 2, 3, 5 (vigor 2024-03-01). Advertência for light
infractions; multa for grave ones; expulsão for very grave infractions destroying professional dignity,
or reincidence in gravely harmful infractions punished with suspension. -/
def applicable (conj : Bool) (k : Case) : Sanction → Prop
  | .adv => k.gravity = .leve
  | .multa _ => k.gravity = .grave
  | .susp _ => suspApplicable conj k
  | .expulsao => (k.gravity = .muitoGrave ∧ k.dignityDestroyed = true) ∨ k.reincidentSuspGrave = true

/-- A reincident light infraction (outside the quota case) is never punishable with suspension. -/
theorem reincident_leve_never_suspended (conj : Bool) (k : Case) (m : Nat) (hl : k.gravity = .leve)
    (hq : ¬ lappSuspAllowedQuota k) : ¬ applicable conj k (.susp m) := by
  simp only [applicable, suspApplicable, lappSuspAllowedInfraction, hl]
  intro h; rcases h with ⟨⟨h1, _⟩, _⟩ | h
  · exact h1 rfl
  · exact hq h

/-- The two readings of n.º 4 differ exactly on a grave infraction that is gravely harmful but not
reincident (or reincident but not gravely harmful). -/
theorem readings_differ (m : Nat) :
    let k : Case :=
      ⟨.grave, true, false, true, false, ⟨2025, 1, 10⟩, ⟨2025, 1, 10⟩, false, false, false⟩
    applicable false k (.susp m) ∧ ¬ applicable true k (.susp m) := by
  simp [applicable, suspApplicable, lappSuspAllowedInfraction, lappSuspAllowedQuota]

/-- Voluntary payment of the quotas in debt bars suspension on the quota ground. -/
theorem voluntary_payment_bars (conj : Bool) (k : Case) (m : Nat) (hp : k.voluntarilyPaid = true)
    (hi : ¬ lappSuspAllowedInfraction k) : ¬ applicable conj k (.susp m) := by
  simp only [applicable, suspApplicable, lappSuspAllowedQuota, hp]
  intro h; rcases h with ⟨h1, _⟩ | ⟨_, _, h3⟩
  · exact hi h1
  · exact Bool.noConfusion h3

/-- "Heavy" sanctions: suspension over two years, or expulsion (arts. 80 n.º 6, 85). -/
def heavy : Sanction → Prop
  | .susp m => m > 24
  | .expulsao => True
  | _ => False

/-- Source: Lei 101/2015 [anexo2] art. 80 n.º 6 (vigor 2024-03-01). Suspension over two years or expulsion
of an office-holder in the organs of the Ordem entails immediate destitution. -/
def destitution (s : Sanction) (holdsOffice : Bool) : Prop :=
  holdsOffice = true ∧ ((∃ m, s = .susp m ∧ m > 24) ∨ s = .expulsao)

/-- Source: Lei 101/2015 [anexo2] art. 85 n.ºs 1–2 (vigor 1900-01-01). Suspension over two years or
expulsion only after a public hearing and by 2/3 of the members of the competent organ. -/
def heavyProcedureOk (s : Sanction) (publicHearing : Bool) (organMembers yes : Nat) : Prop :=
  heavy s → publicHearing = true ∧ 3 * yes ≥ 2 * organMembers

theorem heavy_iff_destitution (s : Sanction) : destitution s true ↔ heavy s := by
  cases s <;> simp [destitution, heavy]

/-- Source: Lei 101/2015 [anexo2] art. 80 n.º 9 (vigor 2024-03-01). Reincidence: the conduct is repeated
before five years have passed after the day the prior conviction became final (and not before it). -/
def reincidentAt (priorFinal : Option Date) (infraction : Date) : Prop :=
  match priorFinal with
  | some p => p ≤ infraction ∧ infraction < plusYears p 5
  | none => False

/-! ## Art. 81 — graduation -/

structure Facts where
  /-- lengths (months) of the periods of effective practice as economist without any sanction -/
  cleanPeriods : List Nat
  confession : Bool
  collaboration : Bool
  repair : Bool
  premeditation : Bool
  conluio : Bool
  infraction : Date
  priorFinal : Option Date
  sameMoment : Bool
  duringSanction : Bool
  damage : Int

/-- Source: Lei 101/2015 [anexo2] art. 81 n.º 2 (vigor 1900-01-01). a) more than five years (60 months),
seguidos ou interpolados, of practice without sanction; b) confession; c) collaboration; d) repair. -/
def attenuating (f : Facts) : Prop :=
  Law.Profissoes.Ordens.sumL f.cleanPeriods > 60 ∨ f.confession = true ∨ f.collaboration = true ∨
    f.repair = true

/-- Source: Lei 101/2015 [anexo2] art. 81 n.º 3 d) (vigor 1900-01-01). Accumulation: same moment, or
committed before the prior one was punished (read: before the prior conviction became final). -/
def accumulation (f : Facts) : Prop :=
  f.sameMoment = true ∨
    (match f.priorFinal with
     | some p => f.infraction < p
     | none => False)

/-- Source: Lei 101/2015 [anexo2] art. 81 n.º 3 (vigor 1900-01-01). a) premeditation; b) conluio;
c) reincidence (art. 80 n.º 9); d) accumulation; e) during a sanction or its suspension; f) damage above
half the alçada of the Relação (`alcadaRel`, cents). -/
def aggravating (alcadaRel : Int) (f : Facts) : Prop :=
  f.premeditation = true ∨ f.conluio = true ∨ reincidentAt f.priorFinal f.infraction ∨ accumulation f ∨
    f.duringSanction = true ∨ 2 * f.damage > alcadaRel

/-- Reincidence (c) and accumulation (d, second limb) never overlap, and together cover every infraction
before the end of the five-year window. -/
theorem reincidence_accumulation_partition (f : Facts) (p : Date) (hp : f.priorFinal = some p)
    (hs : f.sameMoment = false) (h : f.infraction < plusYears p 5) :
    (reincidentAt f.priorFinal f.infraction ∨ accumulation f) ∧
      ¬ (reincidentAt f.priorFinal f.infraction ∧ accumulation f) := by
  unfold reincidentAt accumulation
  rw [hp, hs]
  simp only [date_le_iff, date_lt_iff, Date.key, plusYears, Bool.false_eq_true, false_or] at *
  omega

/-! ## Art. 82 — accessory sanction -/

/-- Source: Lei 101/2015 [anexo2] art. 82 n.º 1 (vigor 1900-01-01). Ineligibility for the organs of the
Ordem, only together with a disciplinary sanction, for at most 15 years (180 months). -/
def accessoryOk (main : Option Sanction) (months : Nat) : Prop := main.isSome ∧ months ≤ 180

/-! ## Art. 84 — suspension of sanctions -/

/-- Source: Lei 101/2015 [anexo2] art. 84 n.º 1 (vigor 1900-01-01). Sanctions below expulsion may be
suspended for one to five years (12–60 months) on a judgment of culpability and conduct (`merited`). -/
def maySuspend (s : Sanction) (months : Nat) (merited : Bool) : Prop :=
  s ≠ .expulsao ∧ 12 ≤ months ∧ months ≤ 60 ∧ merited = true

/-- Source: Lei 101/2015 [anexo2] art. 84 n.º 2 (vigor 1900-01-01). The suspension ceases when a final
accusation decision is issued in a new disciplinary process during the suspension period. -/
def suspensionCeases (start finish : Date) (newAccusation : Option Date) : Prop :=
  match newAccusation with
  | some c => start ≤ c ∧ c < finish
  | none => False

/-! ## Art. 88 — payment of fines -/

/-- Source: Lei 101/2015 [anexo2] art. 88 n.º 1 (vigor 1900-01-01). Fines under art. 80 n.º 1 b) are due
within 30 days of the start of effects of the sanction. -/
def fineDue (effectStart : Date) : Date := effectStart.addDays 30

/-- Source: Lei 101/2015 [anexo2] art. 88 n.º 2 (vigor 1900-01-01). Inscription suspended, by decision of
the competent organ (`decided`), when the fine is still unpaid after the deadline. -/
def inscriptionSuspended (effectStart today : Date) (paidOn : Option Date) (decided : Bool) : Prop :=
  fineDue effectStart < today ∧ decided = true ∧
    (match paidOn with
     | some d => today ≤ d
     | none => True)

/-- Source: Lei 101/2015 [anexo2] art. 88 n.º 3 (vigor 1900-01-01). The suspension can only be lifted after
payment of the amount due. -/
def mayLift (today : Date) (paidOn : Option Date) : Prop :=
  match paidOn with
  | some d => d ≤ today
  | none => False

theorem timely_payment_protects (e t d : Date) (b : Bool) (h : d ≤ fineDue e) :
    ¬ inscriptionSuspended e t (some d) b := by
  simp only [inscriptionSuspended, date_le_iff, date_lt_iff] at *
  omega

/-- An unpaid fine can lead to suspension of the inscription 31 days after effects start, with no
culpability or duration condition, whereas unpaid quotas require culpability and more than 12 months. -/
theorem fine_default_suspends_fast :
    inscriptionSuspended ⟨2027, 1, 1⟩ ⟨2027, 2, 1⟩ none true ∧
    ¬ Law.Profissoes.Ordens.lappQuotaSusp false ⟨2027, 1, 1⟩ ⟨2027, 2, 1⟩ := by
  unfold inscriptionSuspended fineDue Law.Profissoes.Ordens.lappQuotaSusp
  decide

/-! ## Art. 90 — prescription of sanctions -/

/-- Source: Lei 101/2015 [anexo2] art. 90 (vigor 1900-01-01). a) advertência 2 years; b) multa 4 years;
c) suspensão and expulsão 5 years (months). -/
def prescriptionMonths : Sanction → Nat
  | .adv => 24 | .multa _ => 48 | .susp _ => 60 | .expulsao => 60

theorem prescription_monotone (s t : Sanction) (h : s.rank ≤ t.rank) :
    prescriptionMonths s ≤ prescriptionMonths t := by
  cases s <;> cases t <;> simp_all [Sanction.rank, prescriptionMonths]

/-- Map to the OSAE ladder (expulsão ↦ interdição definitiva). -/
def toOsae : Sanction → Law.Profissoes.Ordens.OsaeSanction
  | .adv => .adv | .multa c => .multa c | .susp m => .susp m | .expulsao => .interdicao

/-- The Economistas periods are never shorter than the OSAE ones on the shared ladder. -/
theorem prescription_ge_osae (s : Sanction) :
    Law.Profissoes.Ordens.osaeSanctionPrescription (toOsae s) ≤ prescriptionMonths s := by
  cases s <;> simp [toOsae, Law.Profissoes.Ordens.osaeSanctionPrescription, prescriptionMonths]

/-! ## Art. 91 — cadastro -/

/-- Source: Lei 101/2015 [anexo2] art. 91 n.ºs 1, 4 (vigor 1900-01-01). Every sanction is entered in the
cadastro; advertência and multa are erased 5 years (60 months) after compliance, the others never (`none`). -/
def cadastroRetention : Sanction → Option Nat
  | .adv => some 60 | .multa _ => some 60 | .susp _ => none | .expulsao => none

theorem cadastro_monotone (s t : Sanction) (h : s.rank ≤ t.rank) :
    Law.Profissoes.Ordens.leInf (cadastroRetention s) (cadastroRetention t) := by
  cases s <;> cases t <;> simp_all [Sanction.rank, cadastroRetention, Law.Profissoes.Ordens.leInf]

/-! ## Art. 93 — provisional suspension of the process -/

/-- Source: Lei 101/2015 [anexo2] art. 93 n.º 6 (vigor 1900-01-01). Available when the inquiry gives
sufficient proof of an infraction abstractly punishable with advertência, with no previous provisional
suspension for the same type of infraction and no high degree of culpability. -/
def provisionalOk (proofAdv priorSameType highCulpa : Bool) : Prop :=
  proofAdv = true ∧ priorSameType = false ∧ highCulpa = false

/-- Source: Lei 101/2015 [anexo2] art. 93 n.º 7 a) (vigor 1900-01-01). Caução between one and five annual
quotas (one and ten for legal persons), paid within 10 working days. -/
def caucaoOk (coletiva : Bool) (q c : Int) (workingDaysToPay : Nat) : Prop :=
  q ≤ c ∧ c ≤ (if coletiva then 10 else 5) * q ∧ workingDaysToPay ≤ 10

/-- Source: Lei 101/2015 [anexo2] art. 93 n.ºs 8–9 (vigor 1900-01-01). Non-compliance resumes the
disciplinary process; compliance archives it and refunds the amounts paid. -/
inductive Outcome | resumed | archivedRefunded
  deriving DecidableEq, Repr

def provisionalOutcome (complied : Bool) : Outcome :=
  if complied then .archivedRefunded else .resumed

/-- For legal persons the caução can reach the maximum fine of art. 80 n.º 1 b) (10 quotas). -/
theorem coletiva_caucao_reaches_max_fine (q : Int) (hq : 0 ≤ q) :
    caucaoOk true q (10 * q) 10 ∧ (Sanction.multa (10 * q)).valid q ∧
      ∀ c d, caucaoOk false q c d → 2 * c ≤ 10 * q := by
  refine ⟨?_, ?_, ?_⟩
  · simp [caucaoOk]; omega
  · simp [Sanction.valid]; omega
  · intro c d h; simp [caucaoOk] at h; omega

/-! ## Art. 95 — preventive suspension -/

/-- Source: Lei 101/2015 [anexo2] art. 95 n.ºs 1–3 (vigor 1900-01-01). After hearing (or no-show), by 2/3
of members in office, only on indications of an infraction punishable under art. 80 n.º 1 c)–d), for at
most three months. -/
def preventiveOk (heardOrNoShow : Bool) (inOffice yes : Nat) (indicated : Sanction) (months : Nat) : Prop :=
  heardOrNoShow = true ∧ 3 * yes ≥ 2 * inOffice ∧ 2 ≤ indicated.rank ∧ months ≤ 3

/-- Source: Lei 101/2015 [anexo2] art. 95 n.º 3 (vigor 1900-01-01). Preventive months are always deducted
from a suspension sanction. -/
def afterCredit (final : Sanction) (preventive : Nat) : Sanction :=
  match final with
  | .susp m => .susp (m - preventive)
  | s => s

theorem preventive_not_credited_unless_suspension (s : Sanction) (p : Nat)
    (h : ∀ m, s ≠ .susp m) : afterCredit s p = s := by
  cases s <;> simp_all [afterCredit]

/-- With vacancies, a preventive suspension can be voted by members who could not impose a heavy sanction. -/
theorem preventive_easier_than_final :
    preventiveOk true 6 4 (.susp 36) 3 ∧ ¬ heavyProcedureOk (.susp 36) true 9 4 := by
  simp [preventiveOk, heavyProcedureOk, heavy, Sanction.rank]

/-! ## Art. 99 — rehabilitation -/

/-- Source: Lei 101/2015 [anexo2] art. 99 n.º 1 (vigor 1900-01-01). An expelled member may be rehabilitated
on a reasoned request if more than 15 years have passed since trânsito em julgado and good conduct is shown. -/
def rehabEligible (s : Sanction) (transit today : Date) (goodConduct reasonedRequest : Bool) : Prop :=
  s = .expulsao ∧ plusYears transit 15 < today ∧ goodConduct = true ∧ reasonedRequest = true

/-! ## Art. 73 — suspension pending criminal proceedings -/

/-- Source: Lei 101/2015 [anexo2] art. 73 n.º 3 (vigor 2024-03-01). The disciplinary process may be
suspended, for at most 18 months, when criminal proceedings on the same facts are pending and a question
cannot be conveniently resolved in the disciplinary process. -/
def suspensionForCriminalOk (criminalPending notResolvable : Bool) (months : Nat) : Prop :=
  criminalPending = true ∧ notResolvable = true ∧ months ≤ 18

/-- Source: Lei 101/2015 [anexo2] art. 73 n.º 5 (vigor 2024-03-01). Once the period has run without the
question being resolved, it is decided in the disciplinary process (`true` = decided there). -/
def decidedInDisciplinary (elapsed fixed : Nat) (resolvedInCriminal : Bool) : Bool :=
  decide (fixed ≤ elapsed) && !resolvedInCriminal

/-! ## Art. 74 — prescription of the procedure (months) -/

inductive Kind | instantanea | continuada | permanente
  deriving DecidableEq, Repr

/-- Source: Lei 101/2015 [anexo2] art. 74 n.º 4 (vigor 1900-01-01). Start of the term: the practice
(instantaneous), the last act (continued), the end of consummation (permanent). -/
def termStart (k : Kind) (practice lastAct consummationEnd : Nat) : Nat :=
  match k with
  | .instantanea => practice
  | .continuada => lastAct
  | .permanente => consummationEnd

/-- Source: Lei 101/2015 [anexo2] art. 74 n.ºs 1–2 (vigor 1900-01-01). Three years (36 months), or the
criminal prescription term if the infraction is also a crime with a longer term. -/
def procTerm (criminalTerm : Option Nat) : Nat :=
  match criminalTerm with
  | some c => max 36 c
  | none => 36

/-- Source: Lei 101/2015 [anexo2] art. 74 n.º 5 (vigor 1900-01-01). The procedure also prescribes if the
process is not started within one year (12 months) of knowledge or participation. -/
def lateStart (knowledge start : Nat) : Prop := start > knowledge + 12

/-- Source: Lei 101/2015 [anexo2] art. 74 n.ºs 6–10 (vigor 1900-01-01), with art. 73 n.º 3. Valid schedule
from the start of the term (time 0): notification of instauração at `a` and of acusação at `b`, each before
the running term `T` expired (n.ºs 6–7); suspension `sa` (n.º 8 a), ≤ 18 via art. 73 n.º 3) and `sb`
(n.º 8 b), ≤ 24 by n.º 9). -/
def schedOk (T a b sa sb : Nat) : Prop := a < T ∧ a ≤ b ∧ b < a + T ∧ sa ≤ 18 ∧ sb ≤ 24

/-- Prescription date after the last interruption, extended by the suspensions (n.ºs 7, 10). -/
def deadline (T b sa sb : Nat) : Nat := b + T + sa + sb

theorem proc_bound (a b sa sb : Nat) (h : schedOk 36 a b sa sb) : deadline 36 b sa sb ≤ 148 := by
  unfold schedOk deadline at *; omega

theorem proc_bound_attained : schedOk 36 35 70 18 24 ∧ deadline 36 70 18 24 = 148 := by
  unfold schedOk deadline; decide

/-- The maximal Economistas procedure (no criminal term) is shorter than the OSAE bound of 202 months. -/
theorem econ_bound_below_osae (a b sa sb : Nat) (h : schedOk 36 a b sa sb) :
    deadline 36 b sa sb < Law.Profissoes.Ordens.plainDeadline 118 24 := by
  unfold schedOk deadline Law.Profissoes.Ordens.plainDeadline at *; omega

end Law.Acts.Lei_101_2015.P016
