import Law.Common
import Law.Prazos.Counting

/-!
# DL 104/98 (Estatuto da Ordem dos Enfermeiros, anexo), batch 014

## Articles formalized
art. 70 (prescription of the disciplinary procedure: 3 years or the longer criminal period, start by kind of
infraction, one year from knowledge without instauração, suspension and interruption), 76 (sanction ladder and
which infraction gets which sanction, suspension up to 5 years, encobrimento ≥ 2 years, quota default > 12 months,
extinction by payment, destitution from office), 77 (aggravating / attenuating circumstances that are decidable:
5 clean years, reincidence window, accumulation, damage above half the alçada da Relação), 78 (accessory
sanctions: fee loss only with suspension, fine up to 60 monthly quotas due in 30 days from notification,
demissão), 80 (suspension of sanctions below expulsion for 1 to 5 years, cessation), 81 (two-thirds majority for
suspension > 2 years or expulsion), 84 (fine due 30 days from the start of effects, suspension of inscription,
lifting only after payment), 86 (prescription of sanctions: 2 / 5 years), 91 (preventive suspension: two-thirds,
only for c)/d) infractions, ≤ 3 months, discounted), 94 (rehabilitation after 10 years plus cumulative
requirements), 97 (dated duties of effective members: 5-year records, 5 working days, 30 working days), 98
(incompatibilities of the profession and of organ membership, 30-day request, mutual incompatibility of organ
functions), 118 (reserve fund 10 % of the annual balance), 123-A (regulations: 2.ª série publication for external
efficacy, homologation deemed given after 90 days).

Triaged: none.

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete.
* Durations of sanctions are in months (5 years = 60, 2 years = 24). Money is `Cents`; the 10 % of art. 118 is kept
  exact with `Law.scaled` (10 % = 10 000 milli-percent).
* Year periods add years to the date (`addYears`) and are compared by `Date.key`; a 29 February
  start falls on the (non-existent) 29 February, i.e. between 28 February and 1 March, which is
  the usual civil reading. Where days are added to the end of the years (`deadline1`), that end is
  28 February (`Law.Prazos.addMonths`).
* A period in years lasts until 24:00 of the corresponding day (Código Civil, art. 279 c)): a
  prescription is complete, and the 10 years of art. 94 have passed, only on the next day.
* Art. 70: n.º 2 is read as "the longer of 3 years and the criminal period". An interruption (n.º 8) restarts the
  whole period from the notification; suspension days (n.os 6–7) after the last restart push the deadline. The same
  restart applies to the one-year period of n.º 5, as n.º 8 says.
* Art. 76: "é punido com sanção de suspensão nunca inferior a dois anos" (n.º 5) is exclusive; the quota rule of
  n.º 6 ("é, ainda, aplicável") only adds suspension as an option. Whether a grave infraction "afete a dignidade e
  o prestígio da profissão" (n.º 4) is a judgment input.
* Art. 77 n.º 2 a): «um período superior a cinco anos, seguidos ou interpolados» is more than
  five years from one day on. The input has the whole months and the days beyond them, and the
  caller adds up the periods. N.º 3 f) "exceda" is strict.
* Art. 97 k) / l) are in working days; the count of working days is an input (holidays are outside the DB text).
* Art. 98 n.os 4–5 and art. 84 / 78 n.º 4 deadlines are counted in calendar days; the articles do not say otherwise.
* Art. 123-A n.º 4: the 90 days run from the day after receipt; tacit homologation once they have elapsed.
* Art. 83 n.º 1 (outside the batch, read in this session) is defined locally for the start of effects (art. 84).

## Findings
* Art. 78 n.º 4 vs art. 84 n.º 1: the same fine must be paid «no prazo de 30 dias, a contar da notificação do
  acórdão» and «no prazo de 30 dias, a contar do início de produção de efeitos da sanção respetiva», which by art. 83
  n.º 1 is the day after the decision becomes definitive. The same fine has two 30-day deadlines
  with different starts, and the act does not say which prevails. They differ whenever the decision
  becomes definitive on the day of the notification or later (`fine_deadlines_never_agree`). The
  art. 78 one does not always end before the decision is final: it does when that takes 30 days or
  more from the notification, as may happen with the appeal of art. 93 n.º 1
  (`fine_due_before_final`).
* `n98_2d_never_applies`: depends on the reading. Art. 98 n.º 2 d) makes membership of the organs
  incompatible with «quaisquer funções dirigentes superiores em estabelecimentos de ensino superior
  público e privado de enfermagem ou área equiparada», and n.º 3 excepts from n.º 2 «os cargos
  dirigentes em instituições de ensino superior».
  - n.º 3 covers every post of dirigente, the «superiores» included: d) can never apply;
  - d) is the special rule for the «superiores», and n.º 3 serves the other dirigentes of higher
    education that n.º 2 a) («funções dirigentes na Administração Pública») would catch: both have
    an effect. No defect.
* `n98_3_exception_void_for_public_dirigentes`: depends on the reading. Art. 98 n.º 7 makes office
  in the Ordem incompatible with «quaisquer funções dirigentes na função pública».
  - the public posts that n.º 3 excepts (nursing direction, dirigentes of higher education) are such
    functions: n.º 7 imposes again what n.º 3 had exempted from n.º 2 a), and for them the exception
    is void;
  - those posts are not «funções dirigentes na função pública»: the exception keeps its effect. No
    defect.

## Notes (not findings)
* Art. 76 n.º 11 and art. 78 n.º 2 say the same thing in two words (destituição / demissão) for the same set of
  sanctions (`n76_11_same_as_n78_2`).
* Art. 78 n.º 3 allows loss of fees only together with suspension, so it is not available with expulsion, the
  harsher sanction (`fee_loss_not_with_expulsion`). Read as a deliberate design choice.
* Art. 70 n.º 8 a) lets the notification of instauração of the disciplinary process interrupt the n.º 5 period,
  which by then can no longer run (the process has been initiated); only the averiguações case matters there.
* Art. 70 n.º 3 and n.º 4 overlap (n.º 4 refines n.º 3 by kind of infraction); n.º 4 is encoded.

## Left out
Art. 76 n.os 9, 10, 12 (effects in other fora, free provision of services, duty still owed); art. 77 n.º 1
(weighing criteria) and n.º 3 a), b) (premeditation, conluio: judgment inputs only); art. 78 n.os 5–7; art. 81 n.º 1
(optional public hearing); art. 97 n.º 1 other alíneas and n.º 2 (non-dated duties); art. 98 n.º 1 e) / n.º 2 e)
beyond the judgment input; art. 123-A n.os 1–2.
-/

namespace Law.Acts.DL_104_1998.P014

open Law

/-- The same day and month `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

theorem key_addYears (t : Date) (n : Nat) : (addYears t n).key = t.key + 10000 * n := by
  simp only [addYears, Date.key]; omega

/-- The later of two dates. -/
def later (a b : Date) : Date := if a.key ≤ b.key then b else a

/-! ## Art. 70 — prescription of the disciplinary procedure -/

/-- Kind of infraction for the start of the period. -/
inductive InfractionKind
  | instantanea | continuada | permanente
  deriving DecidableEq, Repr

/-- Source: DL 104/1998 [anexo] art. 70 n.º 4 (vigor 1900-01-01). Start of the prescription period: practice
(instantaneous), last act (continued), end of consummation (permanent). -/
def prescriptionStart (k : InfractionKind) (practice lastAct cessation : Date) : Date :=
  match k with
  | .instantanea => practice
  | .continuada => lastAct
  | .permanente => cessation

/-- Source: DL 104/1998 [anexo] art. 70 n.º 1 (vigor 1900-01-01). Three years, unless n.º 2 applies.
Source: DL 104/1998 [anexo] art. 70 n.º 2 (vigor 1900-01-01). Longer criminal prescription period prevails. -/
def procedureYears (criminalYears : Option Nat) : Nat :=
  max 3 (criminalYears.getD 0)

theorem procedureYears_ge (c : Option Nat) : 3 ≤ procedureYears c ∧ c.getD 0 ≤ procedureYears c := by
  unfold procedureYears; omega

/-- Facts relevant to the prescription of a procedure. -/
structure ProcFacts where
  kind : InfractionKind
  practice : Date
  lastAct : Date
  cessation : Date
  criminalYears : Option Nat        -- n.º 2: criminal period when the infraction is also a crime
  knowledge : Date                  -- n.º 5: knowledge by the competent organ / participation
  processStarted : Option Date      -- n.º 5: date the disciplinary process was initiated
  interruptions : List Date         -- n.º 8 a), b): notifications of instauração or accusation
  suspendedDays : Nat               -- n.os 6–7: days of suspension after the last restart

/-- Latest of a base date and a list of interruption dates. -/
def restart (base : Date) : List Date → Date
  | [] => base
  | d :: ds => restart (later base d) ds

/-- Source: DL 104/1998 [anexo] art. 70 n.º 8 (vigor 1900-01-01). Interruption by notification
restarts the periods of n.os 1 and 5.
Source: DL 104/1998 [anexo] art. 70 n.º 6 (vigor 1900-01-01). Suspension while the process awaits
the criminal accusation/pronúncia; n.º 7: it runs again afterwards. Last day of n.º 1. -/
def deadline1 (f : ProcFacts) : Date :=
  Date.addDays
    (Law.Prazos.addMonths
      (restart (prescriptionStart f.kind f.practice f.lastAct f.cessation) f.interruptions)
      (12 * procedureYears f.criminalYears))
    f.suspendedDays

/-- Source: DL 104/1998 [anexo] art. 70 n.º 5 (vigor 1900-01-01). One year from knowledge without the
disciplinary process being initiated (restarted by the interruptions of n.º 8).

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def prescribed5 (f : ProcFacts) (t : Date) : Bool :=
  let dl := addYears (restart f.knowledge f.interruptions) 1
  dl.key < t.key &&
    (match f.processStarted with
     | none => true
     | some s => dl.key < s.key)

/-- Knowledge on 1 March 2024: the last day to start the process is 1 March 2025. -/
example :
    let f : ProcFacts := ⟨.instantanea, ⟨2024, 2, 1⟩, ⟨2024, 2, 1⟩, ⟨2024, 2, 1⟩, none,
      ⟨2024, 3, 1⟩, none, [], 0⟩
    prescribed5 f ⟨2025, 3, 1⟩ = false ∧ prescribed5 f ⟨2025, 3, 2⟩ = true ∧
    prescribed5 { f with processStarted := some ⟨2025, 3, 1⟩ } ⟨2025, 6, 1⟩ = false ∧
    prescribed5 { f with processStarted := some ⟨2025, 3, 2⟩ } ⟨2025, 6, 1⟩ = true := by
  decide

/-- Source: DL 104/1998 [anexo] art. 70 n.º 1 (vigor 1900-01-01). The procedure is extinguished at `t` when
either period has run.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def procedureExtinct (f : ProcFacts) (t : Date) : Bool :=
  (deadline1 f).key < t.key || prescribed5 f t

/-- An instantaneous infraction of 2020-01-10, instauração notified on 2022-06-01: not prescribed
on 2024-01-10 (it would have been without the interruption), nor on 2025-06-01, the last day;
prescribed on the next day. -/
example :
    let f : ProcFacts := ⟨.instantanea, ⟨2020,1,10⟩, ⟨2020,1,10⟩, ⟨2020,1,10⟩, none, ⟨2020,3,1⟩,
      some ⟨2020,9,1⟩, [⟨2022,6,1⟩], 0⟩
    procedureExtinct f ⟨2024,1,10⟩ = false ∧ procedureExtinct f ⟨2025,6,1⟩ = false ∧
    procedureExtinct f ⟨2025,6,2⟩ = true ∧
    procedureExtinct { f with interruptions := [] } ⟨2024,1,10⟩ = true := by
  decide

/-! ## Art. 76 — sanctions -/

/-- Source: DL 104/1998 [anexo] art. 76 n.º 1 (vigor 1900-01-01). Advertência escrita, censura escrita,
suspensão até cinco anos (months), expulsão. -/
inductive Sanction
  | advertencia | censura | suspensao (months : Nat) | expulsao
  deriving DecidableEq, Repr

def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .censura => 1 | .suspensao _ => 2 | .expulsao => 3

/-- Source: DL 104/1998 [anexo] art. 76 n.º 1 c) (vigor 1900-01-01). Suspension of at most 60 months. -/
def Sanction.valid : Sanction → Prop
  | .suspensao m => 0 < m ∧ m ≤ 60
  | _ => True

instance (s : Sanction) : Decidable s.valid := by
  cases s <;> simp only [Sanction.valid] <;> infer_instance

inductive Severity
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Culpa
  | negligencia | dolo
  deriving DecidableEq, Repr

/-- The facts that select the sanction. -/
structure Case76 where
  sev : Severity
  culpa : Culpa
  affectsDignity : Bool        -- n.º 4 judgment: grave infraction affecting dignity and prestige
  encobrimento : Bool          -- n.º 5: covering up illegal practice of nursing
  -- n.º 6: the quotas (art. 97 n.º 1 m)) are culpably unpaid since this day; `none`, no default
  culpableQuotaSince : Option Date
  today : Date

/-- Source: DL 104/1998 [anexo] art. 76 n.º 6 (vigor 1900-01-01). Culpable quota default of more than 12 months
also admits suspension: it does from the day after the one on which the 12 months end. -/
def quotaRule (c : Case76) : Bool :=
  c.culpableQuotaSince.any fun d => decide (Law.Prazos.addMonths d 12 < c.today)

/-- Unpaid since 10 January 2025: more than twelve months from 11 January 2026 on, although only
twelve are complete. -/
example : [10, 11].map (fun d =>
    quotaRule ⟨.leve, .dolo, false, false, some ⟨2025, 1, 10⟩, ⟨2026, 1, d⟩⟩) = [false, true] := by
  decide

/-- Source: DL 104/1998 [anexo] art. 76 n.os 2-5, 8 (vigor 1900-01-01). Which sanction is applicable:
advertência for negligent leves; censura for dolous leves and grave without suspension; suspension for grave
affecting dignity, for encobrimento (≥ 24 months, exclusive) and for quota default > 12 months; expulsão for
muito graves. -/
def allowed (c : Case76) : Sanction → Prop
  | .advertencia => c.encobrimento = false ∧ c.sev = .leve ∧ c.culpa = .negligencia
  | .censura => c.encobrimento = false ∧
      ((c.sev = .leve ∧ c.culpa = .dolo) ∨ (c.sev = .grave ∧ c.affectsDignity = false))
  | .suspensao m => (Sanction.suspensao m).valid ∧
      (if c.encobrimento then 24 ≤ m
       else (c.sev = .grave ∧ c.affectsDignity = true) ∨ quotaRule c = true)
  | .expulsao => c.encobrimento = false ∧ c.sev = .muitoGrave

/-- Every case has at least one applicable sanction (no gap in n.os 2–8). -/
theorem n76_no_gap (c : Case76) : ∃ s, allowed c s := by
  rcases c with ⟨sev, culpa, dig, enc, q, t⟩
  cases enc
  · cases sev
    · cases culpa
      · exact ⟨.advertencia, by simp [allowed]⟩
      · exact ⟨.censura, by simp [allowed]⟩
    · cases dig
      · exact ⟨.censura, by simp [allowed]⟩
      · exact ⟨.suspensao 60, by simp [allowed, Sanction.valid]⟩
    · exact ⟨.expulsao, by simp [allowed]⟩
  · exact ⟨.suspensao 60, by simp [allowed, Sanction.valid]⟩

/-- Source: DL 104/1998 [anexo] art. 76 n.º 7 (vigor 1900-01-01). A suspension applied only under the quota rule
is prevented / extinguished by voluntary payment of the quotas owed. -/
def quotaSuspensionInForce (appliedUnderQuotaRule paidVoluntarily : Bool) : Bool :=
  !(appliedUnderQuotaRule && paidVoluntarily)

/-- Source: DL 104/1998 [anexo] art. 76 n.º 11 (vigor 1900-01-01). A sanction harsher than advertência
escrita removes an office-holder from office. -/
def destitution76 (s : Sanction) : Bool := decide (s.rank > Sanction.advertencia.rank)

/-- Source: DL 104/1998 [anexo] art. 78 n.º 2 (vigor 1900-01-01). Sanctions of art. 76 n.º 1 b), c), d)
imply demissão of an organ member. -/
def demissao78 : Sanction → Bool
  | .censura | .suspensao _ | .expulsao => true
  | .advertencia => false

theorem n76_11_same_as_n78_2 (s : Sanction) : destitution76 s = demissao78 s := by
  cases s <;> rfl

/-! ## Art. 81 — qualified majority -/

/-- Source: DL 104/1998 [anexo] art. 81 n.º 2 (vigor 1900-01-01). Suspension above two years or expulsion needs
two thirds of the members of the competent organ. -/
def needsTwoThirds : Sanction → Bool
  | .suspensao m => decide (24 < m)
  | .expulsao => true
  | _ => false

/-- Source: DL 104/1998 [anexo] art. 81 n.º 2 (vigor 1900-01-01). Deliberation valid with `fav` votes out of
`members`. -/
def deliberationOk (s : Sanction) (fav members : Nat) : Prop :=
  needsTwoThirds s = true → 3 * fav ≥ 2 * members

/-- The minimum suspension for encobrimento (exactly two years) escapes the two-thirds rule; any longer one needs it. -/
theorem encobrimento_minimum_simple_majority :
    needsTwoThirds (.suspensao 24) = false ∧ ∀ m, 24 < m → needsTwoThirds (.suspensao m) = true := by
  refine ⟨rfl, fun m h => ?_⟩
  simp [needsTwoThirds, h]

/-! ## Art. 77 — circumstances -/

/-- Source: DL 104/1998 [anexo] art. 77 n.º 2 a) (vigor 1900-01-01). More than five years of
practice without any sanction (`cleanDays`: days beyond the whole months). -/
def attenuatingCleanRecord (cleanMonths cleanDays : Nat) : Bool :=
  decide (60 < cleanMonths) || (cleanMonths == 60 && decide (0 < cleanDays))

/-- Five clean years to the day do not attenuate; five years and twenty days do. -/
example : attenuatingCleanRecord 60 0 = false ∧ attenuatingCleanRecord 60 20 = true := by
  decide +kernel

/-- Source: DL 104/1998 [anexo] art. 77 n.º 3 c) (vigor 1900-01-01). Reincidence: new infraction before five
years from the day the earlier condemnation became definitive. -/
def reincidence (priorDefinitive newInfraction : Date) : Bool :=
  decide (priorDefinitive.key ≤ newInfraction.key ∧ newInfraction.key < (addYears priorDefinitive 5).key)

/-- Source: DL 104/1998 [anexo] art. 77 n.º 3 d) (vigor 1900-01-01). Accumulation: same moment, or a new
infraction before the earlier one was punished (`punished` = date of punishment, if any). -/
def accumulation (first second : Date) (punished : Option Date) : Bool :=
  decide (first.key = second.key) ||
    (match punished with
     | none => true
     | some p => decide (second.key < p.key))

/-- Source: DL 104/1998 [anexo] art. 77 n.º 3 f) (vigor 1900-01-01). Damage exceeding half the alçada of the
tribunais da relação (parameter `alcadaRel`, cents). -/
def aggravatingDamage (alcadaRel damage : Cents) : Bool := decide (2 * damage > alcadaRel)

/-! ## Art. 78 — accessory sanctions -/

/-- Source: DL 104/1998 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Perda de honorários, multa, publicidade,
impedimento. -/
inductive Accessory
  | perdaHonorarios | multa (c : Cents) | publicidade | impedimento
  deriving DecidableEq, Repr

/-- Source: DL 104/1998 [anexo] art. 78 n.º 3 (vigor 1900-01-01). Fee loss only with suspension. Source:
DL 104/1998 [anexo] art. 78 n.º 4 (vigor 1900-01-01). Fine up to 60 times the monthly quota. -/
def accessoryAllowed (main : Sanction) (monthlyQuota : Cents) : Accessory → Prop
  | .perdaHonorarios => ∃ m, main = .suspensao m
  | .multa c => 0 < c ∧ c ≤ 60 * monthlyQuota
  | _ => True

theorem fee_loss_not_with_expulsion (q : Cents) : ¬ accessoryAllowed .expulsao q .perdaHonorarios := by
  simp [accessoryAllowed]

/-! ## Art. 78 n.º 4 / art. 84 — paying the fine (finding) -/

/-- Source: DL 104/1998 [anexo] art. 83 n.º 1 (vigor 1900-01-01). Sanctions take effect the day after the
decision becomes definitive (day number). -/
def effectsStartDay (definitive : Date) : Nat := definitive.toDays + 1

/-- Source: DL 104/1998 [anexo] art. 78 n.º 4 (vigor 1900-01-01). Fine due within 30 days of notification of
the acórdão (last day, as a day number). -/
def fineDeadline78 (notification : Date) : Nat := notification.toDays + 30

/-- Source: DL 104/1998 [anexo] art. 84 n.º 1 (vigor 1900-01-01). Fine due within 30 days of the start of
effects of the sanction (last day, as a day number). -/
def fineDeadline84 (definitive : Date) : Nat := effectsStartDay definitive + 30

/-- Source: DL 104/1998 [anexo] art. 84 n.º 2 (vigor 1900-01-01). Unpaid at the deadline: inscription
suspended by deliberation of the plenário of the conselho jurisdicional. Source: DL 104/1998 [anexo] art. 84 n.º 3
(vigor 1900-01-01). Lifted only after payment. -/
def inscriptionSuspended (definitive : Date) (paidDay : Option Nat) (deliberated : Bool) (today : Nat) : Bool :=
  deliberated && decide (fineDeadline84 definitive < today) &&
    (match paidDay with
     | none => true
     | some p => decide (fineDeadline84 definitive < p ∧ today < p))

/-- Finding: if the decision becomes definitive on the day of the notification or later (`h`), the
two deadlines for the same fine differ, and the one of art. 84 ends later. -/
theorem fine_deadlines_never_agree (notification definitive : Date)
    (h : notification.toDays ≤ definitive.toDays) :
    fineDeadline78 notification < fineDeadline84 definitive := by
  simp only [fineDeadline78, fineDeadline84, effectsStartDay]; omega

/-- When the decision becomes definitive 30 days or more after notification (e.g. after a challenge), the art. 78
deadline has passed before the sanction even takes effect. -/
theorem fine_due_before_final (notification definitive : Date)
    (h : notification.toDays + 30 ≤ definitive.toDays) :
    fineDeadline78 notification < effectsStartDay definitive := by
  simp only [fineDeadline78, effectsStartDay]; omega

example : Date.ofDays (fineDeadline78 ⟨2025,3,3⟩) = ⟨2025,4,2⟩ ∧
    Date.ofDays (fineDeadline84 ⟨2025,4,10⟩) = ⟨2025,5,11⟩ := by decide

/-! ## Art. 80 / 86 — suspension and prescription of sanctions -/

/-- Source: DL 104/1998 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Sanctions below expulsion may be suspended
for 1 to 5 years (months). -/
def suspensionOfSanctionOk (s : Sanction) (months : Nat) : Bool :=
  decide (s ≠ .expulsao ∧ 12 ≤ months ∧ months ≤ 60)

/-- Source: DL 104/1998 [anexo] art. 80 n.º 2 (vigor 1900-01-01). The suspension ceases with a condemnation in a
new disciplinary process within the period. -/
def suspensionOfSanctionInForce (start periodEnd : Date) (newCondemnation : Option Date) (t : Date) : Bool :=
  decide (start.key ≤ t.key ∧ t.key < periodEnd.key) &&
    (match newCondemnation with
     | none => true
     | some d => decide (t.key < d.key))

/-- Source: DL 104/1998 [anexo] art. 86 (vigor 1900-01-01). Sanctions prescribe in 2 years (advertência,
censura) or 5 years (suspensão, expulsão), from the date the decision became unchallengeable. -/
def sanctionPrescriptionYears : Sanction → Nat
  | .advertencia | .censura => 2
  | .suspensao _ | .expulsao => 5

theorem sanctionPrescription_monotone (s t : Sanction) (h : s.rank ≤ t.rank) :
    sanctionPrescriptionYears s ≤ sanctionPrescriptionYears t := by
  cases s <;> cases t <;> simp_all [Sanction.rank, sanctionPrescriptionYears]

/-- Source: DL 104/1998 [anexo] art. 86 (vigor 1900-01-01). Whether the sanction has prescribed at
`t`.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def sanctionPrescribed (s : Sanction) (unchallengeable t : Date) : Bool :=
  decide ((addYears unchallengeable (sanctionPrescriptionYears s)).key < t.key)

/-- With a decision unchallengeable since 10 March 2023, an advertência can be enforced until 10
March 2025. -/
example :
    sanctionPrescribed .advertencia ⟨2023, 3, 10⟩ ⟨2025, 3, 10⟩ = false ∧
    sanctionPrescribed .advertencia ⟨2023, 3, 10⟩ ⟨2025, 3, 11⟩ = true := by
  decide

/-! ## Art. 91 — preventive suspension -/

/-- Source: DL 104/1998 [anexo] art. 91 n.os 1-3 (vigor 1900-01-01). After hearing (or non-appearance of) the
arguido, by two thirds of the plenário of the conselho jurisdicional, only with indications of an infraction
punishable with suspension or expulsion, at most three months. -/
def preventiveOk (c : Case76) (heardOrAbsent : Bool) (fav members months : Nat) : Prop :=
  heardOrAbsent = true ∧ 3 * fav ≥ 2 * members ∧ months ≤ 3 ∧
    ((∃ m, allowed c (.suspensao m)) ∨ allowed c .expulsao)

/-- Source: DL 104/1998 [anexo] art. 91 n.º 3 (vigor 1900-01-01). Preventive suspension is always discounted in
the suspension sanction (months left to serve). -/
def suspensionToServe (sanctionMonths preventiveMonths : Nat) : Nat := sanctionMonths - preventiveMonths

/-- A negligent leve infraction, without encobrimento or quota default, never allows preventive suspension. -/
theorem no_preventive_for_negligent_leve (c : Case76) (h1 : c.sev = .leve) (h2 : c.encobrimento = false)
    (h3 : quotaRule c = false) (b : Bool) (f n m : Nat) : ¬ preventiveOk c b f n m := by
  rintro ⟨-, -, -, ⟨k, hk⟩ | hk⟩
  · simp [allowed, h1, h2, h3] at hk
  · simp [allowed, h1, h2] at hk

/-! ## Art. 94 — rehabilitation -/

/-- Source: DL 104/1998 [anexo] art. 94 (vigor 1900-01-01). Cumulative requirements: 10 years since the
expulsion became definitive, request to the president of the conselho jurisdicional, exemplary conduct proved,
opinion of the conselho jurisdicional issued after the 10 years.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def rehabilitationAdmissible (expulsionDefinitive t : Date) (request exemplaryConduct : Bool)
    (opinion : Option Date) : Bool :=
  let ten := (addYears expulsionDefinitive 10).key
  decide (ten < t.key) && request && exemplaryConduct &&
    (match opinion with
     | none => false
     | some o => decide (ten < o.key ∧ o.key ≤ t.key))

/-- Expulsion definitive on 10 March 2015: an opinion of 10 March 2025 is early, one of the 11th
is not. -/
example :
    rehabilitationAdmissible ⟨2015, 3, 10⟩ ⟨2025, 4, 1⟩ true true (some ⟨2025, 3, 10⟩) = false ∧
    rehabilitationAdmissible ⟨2015, 3, 10⟩ ⟨2025, 4, 1⟩ true true (some ⟨2025, 3, 11⟩) = true := by
  decide

/-! ## Art. 97 — dated duties of effective members -/

inductive MemberKind
  | efetivo | honorario | correspondente
  deriving DecidableEq, Repr

/-- Source: DL 104/1998 [anexo] art. 97 n.º 1 c) (vigor 1900-01-01). Records of liberal practice kept for five
years (only effective members). -/
def mustStillKeepRecord (k : MemberKind) (recordDate t : Date) : Bool :=
  k == .efetivo && decide (t.key < (addYears recordDate 5).key)

/-- Source: DL 104/1998 [anexo] art. 97 n.º 1 k) (vigor 1900-01-01). Loss of the cédula reported within five
working days. Source: DL 104/1998 [anexo] art. 97 n.º 1 l) (vigor 1900-01-01). Change of professional domicile
and residence reported within 30 working days. Inputs: working days elapsed. -/
def reportingCompliant (k : MemberKind) (cedulaLostWd addressChangeWd : Option Nat) : Bool :=
  k != .efetivo ||
    ((match cedulaLostWd with | none => true | some w => decide (w ≤ 5)) &&
     (match addressChangeWd with | none => true | some w => decide (w ≤ 30)))

/-! ## Art. 98 — incompatibilities (finding) -/

/-- Source: DL 104/1998 [anexo] art. 98 n.º 1 (vigor 2024-04-01). Activities incompatible with practising
nursing (a) to d), and e) any other incompatible by law). -/
def professionIncompatible (medicalRep pharmacy labOwner funeral otherByLaw : Bool) : Bool :=
  medicalRep || pharmacy || labOwner || funeral || otherByLaw

/-- A function held by a candidate / member of an organ of the Ordem. -/
structure Function98 where
  dirigente : Bool            -- a leadership (dirigente) post
  superior : Bool             -- a senior leadership post (dirigente superior)
  publicSector : Bool         -- in the Administração Pública / função pública
  higherEd : Bool             -- in a higher-education institution
  nursingField : Bool         -- higher education of nursing or equivalent area
  nursingManagement : Bool    -- cargo de gestão e direção de enfermagem
  nursingUnionOrAssoc : Bool  -- office in a union or association of nursing (n.º 2 b))
  employerAssocNursing : Bool -- office in an employer association interacting with nursing (n.º 2 c))
  healthUnionOrEmployer : Bool -- office in union / employer association of the health sector (n.º 7)
  manifestConflict : Bool     -- n.º 2 e) / n.º 7 judgment

/-- Source: DL 104/1998 [anexo] art. 98 n.º 2 (vigor 2024-04-01). Incompatibilities with organ membership,
a) to e). -/
def n98_2 (f : Function98) : Bool :=
  (f.dirigente && f.publicSector) || f.nursingUnionOrAssoc || f.employerAssocNursing ||
    (f.dirigente && f.superior && f.higherEd && f.nursingField) || f.manifestConflict

/-- n.º 2 without alínea d). -/
def n98_2_without_d (f : Function98) : Bool :=
  (f.dirigente && f.publicSector) || f.nursingUnionOrAssoc || f.employerAssocNursing || f.manifestConflict

/-- Source: DL 104/1998 [anexo] art. 98 n.º 3 (vigor 2024-04-01). Exceptions to n.º 2: nursing management and
direction, dirigentes of higher-education institutions. -/
def n98_3 (f : Function98) : Bool := f.nursingManagement || (f.dirigente && f.higherEd)

/-- Source: DL 104/1998 [anexo] art. 98 n.º 7 (vigor 2024-04-01). Office in the Ordem incompatible with any
dirigente function in the função pública and with manifest conflicts (e.g. health unions / employer bodies). -/
def n98_7 (f : Function98) : Bool :=
  (f.dirigente && f.publicSector) || f.manifestConflict || f.healthUnionOrEmployer

/-- Incompatible with an organ office under n.os 2, 3 and 7 together. -/
def organIncompatible (f : Function98) : Bool := (n98_2 f && !n98_3 f) || n98_7 f

/-- Finding that depends on the reading: if the exception of n.º 3 covers every dirigente of higher
education, as `n98_3` encodes it, n.º 2 d) never makes a difference. No defect if d) is the special
rule for the «funções dirigentes superiores». -/
theorem n98_2d_never_applies (f : Function98) :
    (n98_2 f && !n98_3 f) = (n98_2_without_d f && !n98_3 f) := by
  rcases f with ⟨a, b, c, d, e, g, h, i, j, k⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> cases h <;> cases i <;>
    cases k <;> rfl

/-- Finding that depends on the reading: if a public-sector dirigente excepted by n.º 3 holds
«funções dirigentes na função pública», n.º 7 makes the post incompatible all the same. No defect if
those posts are not such functions. -/
theorem n98_3_exception_void_for_public_dirigentes (f : Function98)
    (hd : f.dirigente = true) (hp : f.publicSector = true) :
    n98_3 f = true → organIncompatible f = true := by
  intro _; simp [organIncompatible, n98_7, hd, hp]

/-- Source: DL 104/1998 [anexo] art. 98 n.º 4 (vigor 2024-04-01). Suspension of inscription requested within 30
days of the incompatibility. Source: DL 104/1998 [anexo] art. 98 n.º 5 (vigor 2024-04-01). Otherwise the
regional conselho jurisdicional may propose the suspension. -/
def cjrMayProposeSuspension (arises : Date) (communicated : Option Date) (t : Date) : Bool :=
  match communicated with
  | some c => decide (arises.toDays + 30 < c.toDays ∧ arises.toDays + 30 < t.toDays)
  | none => decide (arises.toDays + 30 < t.toDays)

/-- Source: DL 104/1998 [anexo] art. 98 n.º 6 (vigor 2024-04-01). Executive, disciplinary, inspection and
supervisory functions in organs of the Ordem are mutually incompatible. -/
def n98_6Ok (executive disciplinary inspection supervision : Bool) : Bool :=
  decide ((cond executive 1 0) + (cond disciplinary 1 0) + (cond inspection 1 0) + (cond supervision 1 0) ≤ 1)

/-! ## Art. 118 / 123-A -/

/-- Source: DL 104/1998 [anexo] art. 118 n.º 1 (vigor 1900-01-01). Reserve fund: 10 % of the annual balance of
the management accounts (none when the balance is not positive), in units of 10⁻⁵ cent. -/
def reserveFund (annualBalance : Cents) : Int := scaled (max annualBalance 0) 10000

theorem reserveFund_nonneg (b : Cents) : 0 ≤ reserveFund b := by
  unfold reserveFund scaled; unfold Cents at *
  have : 0 ≤ max b 0 := Int.le_max_right b 0
  omega

/-- Source: DL 104/1998 [anexo] art. 123-A n.º 3 (vigor 2024-04-01). External-efficacy regulations are published
in the 2.ª série. Source: DL 104/1998 [anexo] art. 123-A n.º 4 (vigor 2024-04-01). Regulations on stages,
specialties, colleges and SNS technical norms take effect only after homologation, deemed given absent a contrary
decision within 90 days of receipt. -/
def regulationEffective (externalEfficacy publishedSerie2 needsHomologation : Bool) (receipt : Date)
    (decision : Option (Date × Bool)) (t : Date) : Bool :=
  (!externalEfficacy || publishedSerie2) &&
    (!needsHomologation ||
      match decision with
      | some (d, approve) =>
          if d.toDays ≤ receipt.toDays + 90 then approve && decide (d.toDays ≤ t.toDays)
          else decide (receipt.toDays + 90 < t.toDays)
      | none => decide (receipt.toDays + 90 < t.toDays))

/-- A contrary decision within the 90 days blocks the regulation for good; silence lets it take effect. -/
theorem homologation_tacit (r t : Date) (h : r.toDays + 90 < t.toDays) :
    regulationEffective false false true r none t = true := by
  simp [regulationEffective, h]

end Law.Acts.DL_104_1998.P014
