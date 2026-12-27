import Law.Common
import Law.Prazos.Counting

/-!
# Lei 157/2015 (Estatuto da Ordem dos Engenheiros Técnicos), arts. 72 to 119 — rights, discipline, report, revision

## Articles formalized (Lei 157/2015 [anexo])
72 h) (medal of merit: more than 15 years of inscription, no disciplinary record), 84 n.º 3 and 5 (suspension of the
disciplinary process pending criminal proceedings, at most one year), 87 (prescription of the disciplinary procedure:
five years or the longer criminal term, start by kind of infraction, one year from knowledge, interruptions,
suspensions, two-year cap), 90 n.º 3 (proceedings against the bastonário and others only by absolute majority of the
assembleia de representantes), 93 (sanction ladder, field of each sanction, quota suspension, free provision of
services, automatic removal from office, reincidence), 94 (attenuating and aggravating circumstances), 95 (accessory
sanctions, ineligibility up to 15 years, forfeiture), 97 (suspension of sanctions for one to five years), 98 (2/3 of
the members and public hearing), 102 (prescription of sanctions), 103 n.º 4 (elimination from the cadastro),
105 n.º 6 to 9 (provisional suspension of the process, caution 100–5 000 € / 1 000–50 000 €), 107 (preventive
suspension), 118-A n.º 1 (annual report by 31 March), 119 n.º 1 (at least 30 days of consultation).

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* Durations are whole months (`Nat`); "dois anos" = 24, "cinco anos" = 60, "15 anos" = 180, "três meses" = 3.
  "Até ao máximo de N" / "não pode exceder" / "período máximo" are `≤ N`; "superior a N" / "mais de N" are `> N`;
  "igual ou superior a dois dias" is `≥ 2`. Art. 72 h) is decided on calendar dates (strictly after the 15th
  anniversary of the inscription).
* Exception, art. 94 n.º 2 a): «por um período superior a cinco anos, seguidos ou interpolados» is
  five years and one day: the input has the whole months and the days beyond them, and the caller
  adds up the periods.
* Art. 93 n.º 1 c): a suspension of 0 months is not a suspension, so a valid one lasts 1 to 24 months.
* "Dois terços dos membros" (art. 98) and "dois terços dos membros em efetividade de funções" (art. 107) are read
  `3 * fav ≥ 2 * members`. "Maioria absoluta" in art. 90 n.º 3 is `2 * fav > base`, where `base` is left as an input
  (members of the assembly, or votes cast — the text does not say).
* Art. 87: the procedure is modelled as in `Law.Profissoes.Ordens` (start of the term, instauração notified at `a`,
  acusação at `b`, each interrupting a still-running term; the last term then runs `T` months plus the suspensions).
  The suspension of n.º 8 a) ("a aguardar despacho de acusação ou de pronúncia em processo penal") is read as the
  suspension of art. 84 n.º 3–4, hence at most 12 months; n.º 9 caps n.º 8 b) at 24 months. Suspensions are assumed
  to fall within the last running term. The "conhecimento" of n.º 5 is an input month.
* Art. 87 n.º 3 (the term runs from consummation) is read as stated in detail by n.º 4.
* Art. 93 n.º 2 to 5: gravity (leve / grave / muito grave) and the qualifying facts are `Bool` inputs. Art. 93 n.º 9
  (attempt specially attenuated), art. 94 n.º 1 and art. 97 n.º 1 criteria are judgment and enter as `Bool` inputs.
* Art. 93 n.º 11 (reincidence) is read in two ways: literal (any repetition before five years after the previous
  conviction became final) and strict (repetition after that day). Both are defined and compared with the
  accumulation aggravant of art. 94 n.º 3 d).
* Art. 94 n.º 3 f): the alçada dos tribunais da Relação is a parameter (cents); "exceda" is strict.
* Art. 72 h) "não tenham registo de qualquer infração disciplinar" is read in two ways: no entry in the current
  cadastro (art. 103, from which advertência and repreensão are eliminated after five years) or never sanctioned.

## Notes (not findings)
* Art. 98 requires 2/3 of the members and a public hearing for "suspensão por período superior a dois anos", but
  art. 93 n.º 1 c) caps suspension at two years, so that branch is dead (`Art98.suspension_branch_dead`): only
  expulsion needs the qualified majority. Consequence: a preventive suspension (art. 107, 2/3 of members in office)
  needs a stricter vote than any final suspension (`Art107.preventive_stricter_than_final`). The rule remains
  consistent, so this is recorded as a note.
* Art. 93 n.º 7 converts for free-provision professionals only "as sanções previstas nos n.os 5 e 6" (expulsion,
  quota suspension); the ordinary suspension of n.º 4 is not mentioned (`Art93.n4_suspension_not_converted`). The
  sanction itself still applies; only its name is not adapted.
* Art. 93 n.º 2–5 read literally leave a gap: a grave infraction for which, given the culpa, mere advertência would
  do (n.º 2 covers only "leves", n.º 3 excludes it), and a muito grave one that does not make practice definitively
  unviable (`Art93.literal_gaps`). N.º 3's "não caiba mera advertência" implies advertência may apply to such grave
  infractions, and art. 94 governs graduation, so this is a drafting note.
* Art. 93 n.º 11 literal and art. 94 n.º 3 d) both fire for an infraction committed after a first one but before
  its conviction became final (`Art94.literal_double_counting`); the strict reading avoids it.
* Art. 87 n.º 6 speaks of "prazo de prescrição do processo disciplinar" where n.º 1 says "procedimento"; read as the
  same term. Art. 105 n.º 6–9 speak of "arguido" and "processo disciplinar suspenso" for a measure taken in the
  processo de inquérito; read as the same case.

## Findings
None.

## Left out
Art. 72 a) to g) (rights without a condition), art. 84 n.º 1, 2, 4, 6, 7, 8 (independence, communications, effect
of facts proved), art. 90 n.º 1, 2 (communication "de imediato", notice of unfounded participation), art. 93 n.º 9,
10, art. 103 n.º 1 to 3 (content and management of the cadastro), art. 105 n.º 1 to 5 (forms of process, judgment),
art. 118-A n.º 2, art. 119 n.º 2 (organisational).
-/

namespace Law.Acts.Lei_157_2015.P016

open Law

/-- At least two thirds of `members`. -/
def twoThirds (fav members : Nat) : Prop := 3 * fav ≥ 2 * members

instance (f m : Nat) : Decidable (twoThirds f m) := inferInstanceAs (Decidable (3 * f ≥ 2 * m))

/-- Principal disciplinary sanctions (suspension in months). -/
inductive Sanction
  | advertencia | repreensao | suspensao (months : Nat) | expulsao
  deriving DecidableEq, Repr

/-- Severity rank on the ladder of art. 93 n.º 1. -/
def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .repreensao => 1 | .suspensao _ => 2 | .expulsao => 3

/-! ## Art. 93 — sanctions -/
namespace Art93

/-- Source: Lei 157/2015 [anexo] art. 93 n.º 1 (vigor 2024-03-01). Advertência, repreensão registada, suspensão up to two years (1 to 24 months), expulsão. -/
def valid : Sanction → Bool
  | .suspensao m => 0 < m && m ≤ 24
  | _ => true

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq

/-- Facts of the infraction relevant to n.º 2 to 5 (judgment facts as `Bool`). -/
structure Facts where
  gravity : Gravity
  /-- n.º 3: given the culpa, mere advertência is not enough. -/
  culpaExcludesAdvertencia : Bool
  /-- n.º 4: endangered life or physical integrity, or gravely harmed honour, property or equivalent values. -/
  endangersLifeHonourProperty : Bool
  /-- n.º 5: affects dignity and prestige so as to make practice definitively unviable. -/
  makesPracticeUnviable : Bool

/-- Source: Lei 157/2015 [anexo] art. 93 n.º 2 a 5 (vigor 2024-03-01). Field of each sanction: advertência for leves; repreensão for graves where culpa excludes mere advertência; suspensão for graves endangering life, integrity, honour or property; expulsão for muito graves making practice definitively unviable. -/
def applicable (f : Facts) : Sanction → Prop
  | .advertencia => f.gravity = .leve
  | .repreensao => f.gravity = .grave ∧ f.culpaExcludesAdvertencia = true
  | .suspensao m => valid (.suspensao m) = true ∧ f.gravity = .grave ∧ f.endangersLifeHonourProperty = true
  | .expulsao => f.gravity = .muitoGrave ∧ f.makesPracticeUnviable = true

/-- Read literally, n.º 2 to 5 leave two gaps: a grave infraction with low culpa that does not endanger life etc.,
and a muito grave one that does not make practice unviable. -/
theorem literal_gaps (e : Bool) :
    (∀ s, ¬ applicable ⟨.grave, false, false, e⟩ s) ∧ (∀ s, ¬ applicable ⟨.muitoGrave, e, e, false⟩ s) := by
  constructor <;> intro s <;> cases s <;> simp [applicable]

/-- Source: Lei 157/2015 [anexo] art. 93 n.º 6 (vigor 2024-03-01). Non-payment of quotas may lead to suspension only if culpable and lasting more than 12 months. -/
def quotaSuspensionAllowed (culpable : Bool) (unpaidSince today : Date) : Prop :=
  culpable = true ∧ Law.Prazos.addMonths unpaidSince 12 < today

/-- Unpaid since 10 January 2025: more than twelve months from 11 January 2026 on, although only
twelve are complete. -/
example : ¬ quotaSuspensionAllowed true ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ ∧
    quotaSuspensionAllowed true ⟨2025, 1, 10⟩ ⟨2026, 1, 11⟩ := by
  unfold quotaSuspensionAllowed
  decide

/-- The paragraph that grounds a sanction. -/
inductive Ground | n2 | n3 | n4 | n5 | n6
  deriving DecidableEq

inductive LpsForm | unchanged | interdicaoDefinitiva | interdicaoTemporaria
  deriving DecidableEq

/-- Source: Lei 157/2015 [anexo] art. 93 n.º 7 (vigor 2024-03-01). For free provision of services, the sanctions of n.º 5 and n.º 6 become, respectively, definitive and temporary interdiction. -/
def lpsForm : Ground → LpsForm
  | .n5 => .interdicaoDefinitiva
  | .n6 => .interdicaoTemporaria
  | _ => .unchanged

/-- The ordinary suspension of n.º 4 is not converted for free-provision professionals (literal reading). -/
theorem n4_suspension_not_converted : lpsForm .n4 = .unchanged := rfl

/-- Source: Lei 157/2015 [anexo] art. 93 n.º 8 (vigor 2024-03-01). A sanction more serious than repreensão registada removes an office-holder automatically. -/
def automaticRemoval (holdsOffice : Bool) (s : Sanction) : Prop :=
  holdsOffice = true ∧ s.rank > Sanction.repreensao.rank

theorem removal_iff (s : Sanction) :
    automaticRemoval true s ↔ (∃ m, s = .suspensao m) ∨ s = .expulsao := by
  cases s <;> simp [automaticRemoval, Sanction.rank]

/-- Source: Lei 157/2015 [anexo] art. 93 n.º 11 (vigor 2024-03-01). Reincidence (literal): the conduct is repeated before five years after the previous conviction became final (`convFinal`, month). -/
def reincidentLiteral (convFinal t2 : Nat) : Prop := t2 < convFinal + 60

/-- Strict reading of n.º 11: repetition after the previous conviction became final. -/
def reincidentStrict (convFinal t2 : Nat) : Prop := convFinal ≤ t2 ∧ t2 < convFinal + 60

end Art93

/-! ## Art. 94 — graduation -/
namespace Art94

/-- Source: Lei 157/2015 [anexo] art. 94 n.º 2 (vigor 1900-01-01). Attenuating circumstances: more
than five years of effective practice without any sanction; spontaneous confession; collaboration;
repair of damage.

`daysPracticeWithoutSanction`: days beyond the whole months. -/
def attenuating (monthsPracticeWithoutSanction daysPracticeWithoutSanction : Nat)
    (confession collaboration repair : Bool) : Prop :=
  (60 < monthsPracticeWithoutSanction ∨
    (monthsPracticeWithoutSanction = 60 ∧ 0 < daysPracticeWithoutSanction)) ∨
  confession = true ∨ collaboration = true ∨ repair = true

/-- Five years and twenty days are more than five years; five years to the day are not. -/
example : attenuating 60 20 false false false ∧ ¬ attenuating 60 0 false false false := by
  unfold attenuating
  decide

/-- Source: Lei 157/2015 [anexo] art. 94 n.º 3 a) (vigor 1900-01-01). Premeditation: intent manifested two days or more before the infraction. -/
def premeditation (daysBefore : Nat) : Prop := daysBefore ≥ 2

/-- Source: Lei 157/2015 [anexo] art. 94 n.º 3 d) (vigor 1900-01-01). Accumulation: two infractions at the same moment, or another committed before the earlier one was punished (`punished1`, month). -/
def accumulation (t1 punished1 t2 : Nat) : Prop := t2 = t1 ∨ (t1 < t2 ∧ t2 < punished1)

/-- Source: Lei 157/2015 [anexo] art. 94 n.º 3 f) (vigor 1900-01-01). Damage of considerable value: exceeding half the alçada of the Relação. -/
def considerableDamage (alcadaRelacao damage : Cents) : Prop := 2 * damage > alcadaRelacao

/-- Facts for the aggravating circumstances of n.º 3. -/
structure AggrFacts where
  daysPremeditation : Nat
  conluio : Bool
  t1 : Nat          -- month of the earlier infraction
  convFinal1 : Nat  -- month its conviction became final (= when it was punished)
  t2 : Nat          -- month of this infraction
  duringSanctionOrSuspension : Bool
  damage : Cents
  harmsOrdem : Bool

/-- Source: Lei 157/2015 [anexo] art. 94 n.º 3 (vigor 1900-01-01). Some aggravating circumstance is present (reincidence in the literal reading of art. 93 n.º 11). -/
def aggravating (alcadaRelacao : Cents) (f : AggrFacts) : Prop :=
  premeditation f.daysPremeditation ∨ f.conluio = true ∨
  Art93.reincidentLiteral f.convFinal1 f.t2 ∨ accumulation f.t1 f.convFinal1 f.t2 ∨
  f.duringSanctionOrSuspension = true ∨ considerableDamage alcadaRelacao f.damage ∨ f.harmsOrdem = true

/-- Under the literal reading of art. 93 n.º 11, an infraction committed between a first infraction and its final
conviction is at once reincidence and accumulation; the strict reading counts it only as accumulation. -/
theorem literal_double_counting (t1 c t2 : Nat) (h1 : t1 < t2) (h2 : t2 < c) :
    Art93.reincidentLiteral c t2 ∧ accumulation t1 c t2 ∧ ¬ Art93.reincidentStrict c t2 := by
  unfold Art93.reincidentLiteral accumulation Art93.reincidentStrict; omega

end Art94

/-! ## Art. 95 — accessory sanctions -/
namespace Art95

inductive Accessory
  | formacao | restituicao | perdaHonorarios | perdaBeneficio | inelegibilidade (months : Nat)
  deriving DecidableEq

/-- Source: Lei 157/2015 [anexo] art. 95 n.º 1 e) (vigor 1900-01-01). Ineligibility for organs of the Ordem for at most 15 years. -/
def Accessory.valid : Accessory → Bool
  | .inelegibilidade m => 0 < m && m ≤ 180
  | _ => true

/-- Source: Lei 157/2015 [anexo] art. 95 n.º 1 e 2 (vigor 1900-01-01). Accessory sanctions only cumulatively with a principal sanction; they may be cumulated among themselves. -/
def validPackage (principal : Option Sanction) (acc : List Accessory) : Bool :=
  (acc.isEmpty || principal.isSome) && acc.all Accessory.valid && principal.all Art93.valid

/-- Source: Lei 157/2015 [anexo] art. 95 n.º 4 (vigor 1900-01-01). The proceeds of c) and d) are forfeited to the Ordem. -/
def forfeitedToOrdem : Accessory → Bool
  | .perdaHonorarios | .perdaBeneficio => true
  | _ => false

theorem no_accessory_alone (a : Accessory) (as : List Accessory) : validPackage none (a :: as) = false := by
  simp [validPackage]

end Art95

/-! ## Art. 97 — suspension of sanctions -/
namespace Art97

/-- Source: Lei 157/2015 [anexo] art. 97 n.º 1 (vigor 1900-01-01). Sanctions below expulsion may be suspended for one to five years, when culpa, conduct and circumstances warrant it. -/
def maySuspend (s : Sanction) (warranted : Bool) (months : Nat) : Prop :=
  s.rank < Sanction.expulsao.rank ∧ warranted = true ∧ 12 ≤ months ∧ months ≤ 60

/-- Source: Lei 157/2015 [anexo] art. 97 n.º 2 (vigor 1900-01-01). The suspension ceases on a final accusation decision in a new disciplinary process, or at the end of its period. -/
def suspensionRunning (elapsed period : Nat) (newAccusation : Bool) : Bool :=
  !newAccusation && elapsed < period

theorem expulsion_not_suspendable (w : Bool) (m : Nat) : ¬ maySuspend .expulsao w m := by
  simp [maySuspend, Sanction.rank]

end Art97

/-! ## Art. 98 — qualified majority -/
namespace Art98

/-- Source: Lei 157/2015 [anexo] art. 98 (vigor 1900-01-01). Suspension above two years and expulsion need 2/3 of the members of the competent organ, after a public hearing. -/
def needsQualified : Sanction → Bool
  | .suspensao m => decide (m > 24)
  | .expulsao => true
  | _ => false

def applicationOk (s : Sanction) (fav members : Nat) (publicHearing : Bool) : Prop :=
  needsQualified s = true → twoThirds fav members ∧ publicHearing = true

/-- With the two-year cap of art. 93 n.º 1 c), only expulsion ever needs the qualified majority. -/
theorem suspension_branch_dead (s : Sanction) (hv : Art93.valid s = true) (h : needsQualified s = true) :
    s = .expulsao := by
  cases s with
  | suspensao m => simp [Art93.valid, needsQualified] at hv h; omega
  | _ => simp_all [needsQualified]

end Art98

/-! ## Art. 102 — prescription of sanctions -/
namespace Art102

/-- Source: Lei 157/2015 [anexo] art. 102 (vigor 1900-01-01). Advertência and repreensão registada prescribe in two years; suspensão and expulsão in five. -/
def prescription : Sanction → Nat
  | .advertencia | .repreensao => 24
  | .suspensao _ | .expulsao => 60

theorem monotone (s t : Sanction) (h : s.rank ≤ t.rank) : prescription s ≤ prescription t := by
  cases s <;> cases t <;> simp_all [Sanction.rank, prescription]

end Art102

/-! ## Art. 103 — cadastro -/
namespace Art103

/-- Source: Lei 157/2015 [anexo] art. 103 n.º 4 (vigor 1900-01-01). Advertência and repreensão registada are eliminated from the cadastro five years after being served; other sanctions stay. -/
def eliminated (s : Sanction) (monthsSinceServed : Nat) : Bool :=
  decide (s.rank ≤ 1) && decide (monthsSinceServed ≥ 60)

theorem severe_never_eliminated (s : Sanction) (h : 2 ≤ s.rank) (n : Nat) : eliminated s n = false := by
  simp [eliminated]; omega

end Art103

/-! ## Art. 72 h) — medal of merit -/
namespace Art72

/-- Fifteenth anniversary of a date. -/
def fifteenYearsAfter (d : Date) : Date := ⟨d.y + 15, d.m, d.d⟩

/-- Source: Lei 157/2015 [anexo] art. 72 h) (vigor 2024-03-01). An effective member may ask the conselho diretivo nacional for the medal of merit with more than 15 years of inscription and no record of any disciplinary infraction. -/
def mayRequestMedal (effective : Bool) (inscription request : Date) (hasRecord : Bool) : Prop :=
  effective = true ∧ fifteenYearsAfter inscription < request ∧ hasRecord = false

/-- Reading "registo" as an entry in the cadastro of art. 103: a member once given an advertência regains access
after its elimination; under the reading "never sanctioned" he never does. A suspension bars him in both. -/
theorem readings_diverge (insc req : Date) (h : fifteenYearsAfter insc < req) :
    mayRequestMedal true insc req (!Art103.eliminated .advertencia 60) ∧
    ¬ mayRequestMedal true insc req true ∧
    ∀ m n, ¬ mayRequestMedal true insc req (!Art103.eliminated (.suspensao m) n) := by
  refine ⟨⟨rfl, h, by decide⟩, fun ⟨_, _, h3⟩ => by simp at h3, fun m n ⟨_, _, h3⟩ => ?_⟩
  simp [Art103.eliminated, Sanction.rank] at h3

example : mayRequestMedal true ⟨2009, 5, 10⟩ ⟨2024, 5, 11⟩ false ∧
    ¬ mayRequestMedal true ⟨2009, 5, 10⟩ ⟨2024, 5, 10⟩ false := by
  unfold mayRequestMedal fifteenYearsAfter; decide

end Art72

/-! ## Art. 84 — disciplinary and criminal proceedings -/
namespace Art84

/-- Source: Lei 157/2015 [anexo] art. 84 n.º 3 (vigor 2024-03-01). With criminal proceedings on the same facts and a question that cannot be conveniently resolved in the disciplinary process, the latter may be suspended for at most one year. -/
def maySuspendProcess (criminalSameFacts questionNeedsCriminal : Bool) (months : Nat) : Prop :=
  criminalSameFacts = true ∧ questionNeedsCriminal = true ∧ months ≤ 12

/-- Source: Lei 157/2015 [anexo] art. 84 n.º 5 (vigor 2024-03-01). Once the fixed period has run without the question being resolved, it is decided in the disciplinary process. -/
def decidedInDisciplinary (fixedMonths elapsed : Nat) (resolved : Bool) : Bool :=
  !resolved && decide (elapsed ≥ fixedMonths)

end Art84

/-! ## Art. 87 — prescription of the disciplinary procedure -/
namespace Art87

/-- Source: Lei 157/2015 [anexo] art. 87 n.º 1 e 2 (vigor 1900-01-01). Five years, or the criminal prescription term if the infraction is also a crime with a longer term. -/
def term (criminalTerm : Option Nat) : Nat :=
  match criminalTerm with
  | some c => max 60 c
  | none => 60

inductive Kind | instantanea | continuada | permanente

/-- Source: Lei 157/2015 [anexo] art. 87 n.º 3 e 4 (vigor 1900-01-01). The term runs from the practice (instantaneous), the last act (continued), or the end of consummation (permanent). -/
def start : Kind → (practice lastAct cessation : Nat) → Nat
  | .instantanea, p, _, _ => p
  | .continuada, _, l, _ => l
  | .permanente, _, _, c => c

/-- A procedural history (months). -/
structure Schedule where
  start : Nat
  knowledge : Nat     -- conhecimento or participação (n.º 5)
  instauracao : Nat   -- notification of the instauração (n.º 6 a))
  acusacao : Nat      -- notification of the acusação (n.º 6 b))
  suspA : Nat         -- process suspended awaiting the criminal acusação / pronúncia (n.º 8 a))
  suspB : Nat         -- final decision cannot be notified, by the arguido's fault (n.º 8 b))

/-- Source: Lei 157/2015 [anexo] art. 87 n.º 5 a 9 (vigor 1900-01-01). The procedure is still alive: instauração within a year of knowledge and before the term ran out; acusação before the new term (n.º 7) ran out; suspension b) at most two years; suspension a) at most one year (art. 84 n.º 3). -/
def Schedule.ok (T : Nat) (σ : Schedule) : Prop :=
  σ.start ≤ σ.knowledge ∧ σ.instauracao ≤ σ.knowledge + 12 ∧ σ.instauracao < σ.start + T ∧
  σ.instauracao ≤ σ.acusacao ∧ σ.acusacao < σ.instauracao + T ∧ σ.suspA ≤ 12 ∧ σ.suspB ≤ 24

/-- Source: Lei 157/2015 [anexo] art. 87 n.º 7 e 10 (vigor 1900-01-01). After the last interruption a new term runs, extended by the time suspended. -/
def Schedule.deadline (T : Nat) (σ : Schedule) : Nat := σ.acusacao + T + σ.suspA + σ.suspB

/-- Absolute bound: with the five-year term the procedure prescribes at most 214 months (17 years 10 months)
after the start of the term. -/
theorem deadline_bound (σ : Schedule) (h : σ.ok 60) : σ.deadline 60 ≤ σ.start + 214 := by
  unfold Schedule.ok Schedule.deadline at *; omega

theorem deadline_bound_attained :
    (Schedule.mk 0 47 59 118 12 24).ok 60 ∧ (Schedule.mk 0 47 59 118 12 24).deadline 60 = 214 := by
  unfold Schedule.ok Schedule.deadline; decide

/-- With a longer criminal term `T`, the bound is `3 T + 34` months. -/
theorem deadline_bound_general (T : Nat) (σ : Schedule) (h : σ.ok T) :
    σ.deadline T + 2 ≤ σ.start + 3 * T + 36 := by
  unfold Schedule.ok Schedule.deadline at *; omega

/-- N.º 5: if the process is not started within a year of knowledge, the procedure prescribes even though the
five-year term is still running. -/
theorem one_year_rule_binds : ¬ (Schedule.mk 0 0 13 13 0 0).ok 60 ∧ 13 < 0 + term none := by
  unfold Schedule.ok term; decide

end Art87

/-! ## Art. 90 n.º 3 — protected office-holders -/
namespace Art90

inductive Role | bastonario | vicePresidente | conselhoSupervisao | conselhoJurisdicional | outro
  deriving DecidableEq

/-- Source: Lei 157/2015 [anexo] art. 90 n.º 3 (vigor 2024-03-01). Against the bastonário, vice-presidents or members of the conselho de supervisão or jurisdicional in office, proceedings need a deliberation of the assembleia de representantes by absolute majority; otherwise the competent organ institutes them. -/
def mayInstitute (r : Role) (inOffice : Bool) (fav base : Nat) (byCompetentOrgan : Bool) : Prop :=
  if r ≠ .outro ∧ inOffice = true then 2 * fav > base else byCompetentOrgan = true

theorem bastonario_needs_assembly (f b : Nat) (c : Bool) :
    mayInstitute .bastonario true f b c ↔ 2 * f > b := by
  simp [mayInstitute]

end Art90

/-! ## Art. 105 n.º 6 to 9 — provisional suspension of the process -/
namespace Art105

/-- Source: Lei 157/2015 [anexo] art. 105 n.º 6 (vigor 1900-01-01). Allowed when the inquiry gives sufficient proof of an infraction abstractly punishable with advertência or repreensão registada, with no earlier provisional suspension for the same type and no high culpa. -/
def mayProvisionallySuspend (abstractSanction : Sanction) (sufficientProof priorSameType highCulpa : Bool) : Prop :=
  abstractSanction.rank ≤ 1 ∧ sufficientProof = true ∧ priorSameType = false ∧ highCulpa = false

/-- Source: Lei 157/2015 [anexo] art. 105 n.º 7 (vigor 1900-01-01). Amount between 100 € and 5 000 € (natural persons) or 1 000 € and 50 000 € (legal persons), in cents. -/
def amountOk (legalPerson : Bool) (c : Cents) : Prop :=
  if legalPerson then 100000 ≤ c ∧ c ≤ 5000000 else 10000 ≤ c ∧ c ≤ 500000

/-- Source: Lei 157/2015 [anexo] art. 105 n.º 7 a 9 (vigor 1900-01-01). Measures complied with (payment within 10 working days, rules of conduct kept): archive and refund the amount paid; otherwise the process continues. Result: `some refund` when archived, `none` when it continues. -/
def outcome (paymentImposed rulesImposed : Bool) (paidOnWorkingDay : Option Nat) (rulesKept : Bool)
    (amount : Cents) : Option Cents :=
  let paidOk := !paymentImposed || (match paidOnWorkingDay with | some d => decide (d ≤ 10) | none => false)
  let rulesOk := !rulesImposed || rulesKept
  if paidOk && rulesOk then some (if paymentImposed then amount else 0) else none

theorem late_payment_continues (r k : Bool) (a : Cents) : outcome true r (some 11) k a = none := by
  simp [outcome]

theorem compliance_refunds_all (a : Cents) : outcome true false (some 10) false a = some a := by
  simp [outcome]

/-- The two bands overlap exactly on 1 000 € to 5 000 €. -/
theorem bands_overlap (c : Int) : (amountOk true c ∧ amountOk false c) ↔ 100000 ≤ c ∧ c ≤ 500000 := by
  simp only [amountOk]; simp
  constructor
  · intro ⟨⟨h1, _⟩, _, h4⟩; exact ⟨h1, h4⟩
  · intro ⟨h1, h2⟩; exact ⟨⟨h1, Int.le_trans h2 (by decide)⟩, Int.le_trans (by decide) h1, h2⟩

end Art105

/-! ## Art. 107 — preventive suspension -/
namespace Art107

/-- Source: Lei 157/2015 [anexo] art. 107 n.º 1 a 3 (vigor 1900-01-01). After hearing the arguido (or his non-appearance), by 2/3 of the members in office, only with indications of an infraction punishable by suspension or expulsion, for at most three months. -/
def mayOrder (heardOrAbsent : Bool) (fav inOffice : Nat) (indicated : Sanction) (months : Nat) : Prop :=
  heardOrAbsent = true ∧ twoThirds fav inOffice ∧ indicated.rank ≥ 2 ∧ months ≤ 3

/-- Source: Lei 157/2015 [anexo] art. 107 n.º 3 (vigor 1900-01-01). The preventive suspension is always deducted from a suspension sanction; it is not deducted from other sanctions. -/
def monthsToServe (final : Sanction) (preventive : Nat) : Nat :=
  match final with
  | .suspensao m => m - preventive
  | _ => 0

/-- A preventive suspension needs 2/3 of the members, whereas no valid final suspension needs a qualified
majority under art. 98. -/
theorem preventive_stricter_than_final (m : Nat) (hv : Art93.valid (.suspensao m) = true) :
    Art98.applicationOk (.suspensao m) 0 1 false ∧ ¬ mayOrder true 0 1 (.suspensao m) 3 := by
  constructor
  · intro h; exact absurd (Art98.suspension_branch_dead _ hv h) (by simp)
  · intro ⟨_, h, _⟩; simp [twoThirds] at h

end Art107

/-! ## Art. 118-A, 119 -/
namespace Art118A

/-- Source: Lei 157/2015 [anexo] art. 118-A n.º 1 (vigor 2024-03-01). The annual report reaches the Assembleia da República and the Government by 31 March of each year. -/
def onTime (year : Nat) (submitted : Date) : Prop := submitted ≤ ⟨year, 3, 31⟩

example : onTime 2025 ⟨2025, 3, 31⟩ ∧ ¬ onTime 2025 ⟨2025, 4, 1⟩ := by unfold onTime; decide

end Art118A

namespace Art119

/-- Source: Lei 157/2015 [anexo] art. 119 n.º 1 (vigor 2024-03-01). Every revision initiative is disclosed to the profession for comment for at least 30 days. -/
def consultationOk (days : Nat) : Prop := days ≥ 30

end Art119

end Law.Acts.Lei_157_2015.P016
