import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1858 — Lei 93/2019 arts. 11–12, Lei 5-A/2026 (RTRI), Portaria 260-A/2014,
# Portaria 157-A/2015, Portaria 45/2021

## Articles formalized (text read from `data/dre.sqlite3`)
* `Lei 93/2019 [corpo] art. 11` (labour-code amendment, transitional law): which regime (old or
  amended Código do Trabalho) governs a contract by matter (`regime`), the IRCT nullity rule of
  n.ºs 2–3 (`irctNull`) and the end of the individual banco de horas (n.º 5, `bancoHorasEnd`).
* `Lei 93/2019 [corpo] art. 12`: evaluation due 24 months after entry into force (`evaluationDue`).
  Entry into force from art. 13 n.º 1 (read from the DB: "primeiro dia útil do mês seguinte ao da
  sua publicação"), publication 2019-09-04 (DB header): 2019-10-01 (`lei93Entry`).
* `Lei 5-A/2026 [decreto]` (Registo de Transparência da Representação de Interesses, RTRI):
  art. 4 (automatic registration, 15-day request), art. 5 (mandatory content, cancellation,
  30-day update), art. 11 (sanctions ≤ 2 years, a) barred for automatic registrants), art. 12
  (3-year cooling-off, incompatibilities), art. 14 n.º 2 (six-month deadline for the management
  model), art. 20 (three-year review), art. 21 (entry into force 180 days after publication).
  Publication 2026-01-28 (DB header).
* `Portaria 260-A/2014 [corpo]` arts. 3, 4, 5 (qualification for recruitment group 120),
  7 (structure of the complementos de formação superior), 10 (registration), 11 (creditation caps).
* `Portaria 157-A/2015 [anexo]` arts. 7, 9, 10, 12 (concurso for conselheiro de embaixada:
  working-day deadlines).
* `Portaria 45/2021 [decreto]` arts. 5 (reservation of places at ≥ 85 % occupancy), 9 (annual CPI
  update), 10 (+25 € per day for pressure ulcers in long-term units, at most six months).

## Modelling choices
* Periods use `Law.Prazos`: statutory periods in days/months/years by the CC regime (CC 279/296:
  `ccEnd`, `addMonths`), administrative procedure periods (Portaria 157-A/2015) by the CPA regime
  (`cpaEnd`, weekends and holidays suspended). Days are `Date.toDays` numbers.
* "180 dias após a sua publicação" (Lei 5-A/2026 art. 21): publication day excluded, 180
  calendar days: 2026-07-27 (`rtriEntry_value`).
* Lei 93/2019 art. 11 n.º 1 "condições de validade" and "efeitos de factos ou situações
  anteriores" are matters (`Matter`); whether a fact is prior is decided by its date.
* Portaria 260-A/2014 art. 5 n.º 1: the clause "que não tenham realizado a prática de ensino
  supervisionada de Inglês no 1.º ciclo" is attached to the master's-degree holders only (reading).
* Portaria 45/2021 art. 9: the CPI coefficient is an input (`Rate`, milli-percent); the result is
  exact in 10⁻⁵ cent (`scaled`), rounding is not specified by the text.
* Judgment inputs are `Bool`s: "medidas adequadas" (Lei 5-A/2026 art. 12 n.º 3), "sempre que
  necessário, fundamentadamente" (Portaria 45/2021 art. 9 n.º 2), monthly assessment/validation
  (art. 10 n.ºs 3–4), the jury's appraisal (Portaria 157-A/2015 art. 9 n.ºs 1–2).

## Theorems
* `n4_readings_differ`: Lei 93/2019 art. 11 n.º 4 "celebrados antes da entrada em vigor da referida
  lei" — if "referida lei" is Lei 7/2009 (reading B) instead of Lei 93/2019 (reading A), every
  fixed-term contract concluded between the two entries changes regime as to renewal/duration.
* `irct_no_revision_escapes`: n.º 2 nullity only bites if a revision occurs within 12 months.
* `rtriEntry_value`, `mgmtDeadline_after_entry`: the RTRI law enters into force (2026-07-27) one day
  before the deadline for approving its management model (2026-07-28).
* `autoReg_no_suspension`, `autoReg_consultation_exclusion`: art. 11 n.º 4 shields automatic
  registrants only from sanction a); c) (exclusion from public consultation) still applies.
* `active_cannot_self_cancel`: art. 5 n.º 3 a) gives no voluntary exit while still active.
* `coolingOff_last_day`: the three-year ban covers the corresponding day.
* `art7_matches_arts3to5`: the component credits of art. 7 add up to the 40 / 30 / 30 credits
  required by arts. 3–5. `creditation_max`, `art4_fully_creditable_without_degree`.
* `cpa_ten_days_eq_ten_working_days`: under the CPA regime, the "10 dias" of Portaria 157-A/2015
  annex art. 10 n.º 2 coincide with the "10 dias úteis" used elsewhere.
* `reservation_threshold_inclusive`, `update_mono`, `ulcer_window_closed`.

## Notes (not findings)
* Lei 93/2019 art. 11 n.º 4: reading A is the evident intent (n.º 1 already uses "desta lei");
  the ambiguity is recorded with `n4_readings_differ`, not claimed as an error.
* Lei 5-A/2026 art. 11 n.º 1 c) can exclude from consultation an entity automatically registered
  precisely because it has a constitutional or legal right of consultation (art. 4 n.º 2); whether
  that is lawful turns on norms not in this batch — no claim made.
* Lei 5-A/2026 art. 4 n.º 3 "após notificação ao órgão de gestão do RTRI de que estão em falta":
  the notifying party is unclear; modelled as a trigger date.
* Portaria 260-A/2014 art. 7 n.º 2 "a que se referem os artigos 4.º": plural slip, harmless.
  Art. 11 lets the whole 30-credit complement of art. 4 be credited from b) + c) alone
  (`art4_fully_creditable_without_degree`); creditation is the institution's decision (n.º 2).
* Portaria 157-A/2015 annex art. 12 n.º 2 still names the "Ministro de Estado e dos Negócios
  Estrangeiros" while n.º 4 (and art. 10 n.º 4) say "Ministro dos Negócios Estrangeiros"; harmless.
* Portaria 45/2021 art. 10 n.º 5 (cost sharing for PP-SNS establishments) has no figure; left out.

## Left out
Lei 93/2019 art. 12 n.ºs 2–3 (hearing, report), Lei 5-A/2026 art. 4 n.º 4, art. 5 n.º 5, art. 11
n.ºs 2–3, 5–6, art. 14 n.º 1 (organisational). Portaria 260-A/2014 art. 12 and Portaria 157-A/2015
[decreto] art. 4 are triaged.

## Findings
None.
-/

namespace Law.Acts.Varios.P1858

open Law Law.Prazos

/-! ## Lei 93/2019 -/

/-- Source: Lei 93/2019 [corpo] art. 13 n.º 1 (vigor 2023-05-01). "entra em vigor no primeiro dia
útil do mês seguinte ao da sua publicação"; publication 2019-09-04 (DB header): the first business
day from 2019-10-01. -/
def lei93Entry : Nat := roll pt.biz (Date.toDays ⟨2019, 10, 1⟩)

theorem lei93Entry_value : lei93Entry = Date.toDays ⟨2019, 10, 1⟩ := by decide +kernel

/-- Old (pre-amendment) or new (amended) Código do Trabalho. -/
inductive Regime | old | new
  deriving DecidableEq, Repr

/-- Matters distinguished by art. 11 n.ºs 1 and 4. -/
inductive Matter
  | validity                  -- condições de validade
  | effectsOfFact (fact : Nat) -- effects of a fact/situation occurring on day `fact`
  | fixedTermAdmissibility | fixedTermRenewal | fixedTermDuration -- contrato a termo resolutivo
  | tempWorkRenewal           -- renovação de contrato de trabalho temporário
  | other

/-- Source: Lei 93/2019 [corpo] art. 11 n.ºs 1, 4 (vigor 1900-01-01). Regime governing a contract
concluded on day `concl` as to matter `m`, given the entry date `E4` of the law that n.º 4 calls
"a referida lei" (reading A: `E4 = lei93Entry`; reading B: the entry of Lei 7/2009).
n.º 1: pre-existing contracts are subject to the amended Code, except validity and effects of prior
facts; n.º 4: not as to admissibility, renewal and duration of fixed-term contracts and renewal of
temporary-work contracts concluded before `E4`. -/
def regime (E4 concl : Nat) : Matter → Regime
  | .validity => if concl < lei93Entry then .old else .new
  | .effectsOfFact f => if f < lei93Entry then .old else .new
  | .fixedTermAdmissibility | .fixedTermRenewal | .fixedTermDuration | .tempWorkRenewal =>
      if concl < E4 then .old else .new
  | .other => .new

def regimeA (concl : Nat) (m : Matter) : Regime := regime lei93Entry concl m

/-- Reading B ("referida lei" = Lei 7/2009, entered into force on some day `E7` before Lei 93/2019)
differs from reading A for renewal of every fixed-term contract concluded in `[E7, lei93Entry)`. -/
theorem n4_readings_differ (E7 concl : Nat) (h1 : E7 ≤ concl) (h2 : concl < lei93Entry) :
    regimeA concl .fixedTermRenewal = .old ∧ regime E7 concl .fixedTermRenewal = .new := by
  simp [regimeA, regime, h2, Nat.not_lt.mpr h1]

/-- Source: Lei 93/2019 [corpo] art. 11 n.ºs 2–3 (vigor 1900-01-01). An IRCT clause contrary to
imperative norms of the Code is null if the first revision within the 12 months after entry into
force (`rev`, day of that revision if any) did not amend it; n.º 3: nullity under the revoked law is
not cured. -/
def twelveMonthsEnd : Date := addMonths ⟨2019, 10, 1⟩ 12

def irctNull (contrary amendedAtRevision nullUnderOldLaw : Bool) (rev : Option Nat) : Bool :=
  nullUnderOldLaw ||
  (contrary && match rev with
    | some r => decide (lei93Entry < r ∧ r ≤ twelveMonthsEnd.toDays) && !amendedAtRevision
    | none => false)

/-- With no revision in the 12-month window, n.º 2 never produces nullity. -/
theorem irct_no_revision_escapes (amended : Bool) :
    irctNull true amended false none = false := by simp [irctNull]

/-- Source: Lei 93/2019 [corpo] art. 11 n.º 5 (vigor 1900-01-01). The individual banco de horas
in force at entry ceases within one year from entry (CC 279 c): 2020-10-01. -/
def bancoHorasEnd : Date := addMonths ⟨2019, 10, 1⟩ 12

theorem bancoHorasEnd_value : bancoHorasEnd = ⟨2020, 10, 1⟩ := by decide +kernel

/-- Source: Lei 93/2019 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The Government evaluates the law
once 24 months have elapsed from its entry into force: 2021-10-01. -/
def evaluationDue : Date := addMonths ⟨2019, 10, 1⟩ 24

theorem evaluationDue_value : evaluationDue = ⟨2021, 10, 1⟩ := by decide +kernel

/-! ## Lei 5-A/2026 (RTRI) -/

/-- Publication date (DB header, DR n.º 19/2026, Suplemento, 2026-01-28). -/
def rtriPub : Date := ⟨2026, 1, 28⟩

/-- Source: Lei 5-A/2026 [decreto] art. 21 (vigor 1900-01-01). "entra em vigor 180 dias após a sua
publicação" (publication day excluded). -/
def rtriEntry : Date := Date.addDays rtriPub 180

theorem rtriEntry_value : rtriEntry = ⟨2026, 7, 27⟩ := by decide +kernel

/-- Source: Lei 5-A/2026 [decreto] art. 14 n.º 2 (vigor 1900-01-01). The management model is
approved by the AR "nos seis meses após a publicação" (CC 279 c)). -/
def mgmtDeadline : Date := addMonths rtriPub 6

/-- The law is in force one day before the deadline for defining the body that runs it. -/
theorem mgmtDeadline_after_entry :
    mgmtDeadline = ⟨2026, 7, 28⟩ ∧ rtriEntry < mgmtDeadline := by decide +kernel

/-- Source: Lei 5-A/2026 [decreto] art. 20 (vigor 1900-01-01). Evaluation report with a view to
revision once three years have elapsed from entry into force: 2029-07-27. -/
def reviewDue : Date := addMonths rtriEntry 36

theorem reviewDue_value : reviewDue = ⟨2029, 7, 27⟩ := by decide +kernel

/-- An entity, for RTRI purposes. -/
structure Entity where
  hasConsultationRight : Bool    -- constitutional or legal right of consultation/participation
  autoRegistered : Bool          -- actually inscribed automatically
  public_ : Bool                 -- public entity covered by the law
  deriving Repr

/-- Source: Lei 5-A/2026 [decreto] art. 4 n.ºs 1–3 (vigor 1900-01-01). n.º 1: covered public
entities must use the RTRI. n.º 2: entities with a right of consultation are inscribed
automatically. n.º 3: those not inscribed may request inclusion within 15 days after the
notification (day `notif`) that they are missing (CC count, `ccEnd`). -/
def mustUseRTRI (e : Entity) : Bool := e.public_
def requestDeadline (notif : Nat) : Nat := ccEnd pt notif 15
def requestTimely (e : Entity) (notif req : Nat) : Bool :=
  e.hasConsultationRight && !e.autoRegistered && decide (req ≤ requestDeadline notif)

/-- Registration content of art. 5 n.º 1 a)–f). `Option`-free flags: whether each item is given. -/
structure Filing where
  nameAndContacts : Bool      -- a)
  hasWebsite : Bool
  websiteGiven : Bool
  onBehalfOfThirdParties : Bool
  clientsGiven : Bool         -- b)
  officersAndCapital : Bool   -- c)
  hasResponsible : Bool
  responsibleGiven : Bool     -- d)
  annualIncome : Bool         -- e)
  subsidies : Bool            -- f)

/-- Source: Lei 5-A/2026 [decreto] art. 5 n.º 1 a)–f) (vigor 1900-01-01). Mandatory content:
a) always (website "quando exista"); b) only for representation on behalf of third parties;
c), e), f) always; d) "quando exista". -/
def filingComplete (f : Filing) : Bool :=
  f.nameAndContacts && (!f.hasWebsite || f.websiteGiven) &&
  (!f.onBehalfOfThirdParties || f.clientsGiven) && f.officersAndCapital &&
  (!f.hasResponsible || f.responsibleGiven) && f.annualIncome && f.subsidies

/-- Source: Lei 5-A/2026 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Cancellation: a) on request,
provided the entity ceased the activity; b) as a consequence of a violation, in the cases provided. -/
def cancellable (requested ceasedActivity violationCaseProvided : Bool) : Bool :=
  (requested && ceasedActivity) || violationCaseProvided

theorem active_cannot_self_cancel : cancellable true false false = false := rfl

/-- Source: Lei 5-A/2026 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Update request within 30 days
from the fact requiring it (CC count). -/
def updateDeadline (fact : Nat) : Nat := ccEnd pt fact 30
def updateTimely (fact req : Nat) : Bool := decide (req ≤ updateDeadline fact)

/-- Sanctions of art. 11 n.º 1, each with a duration in months. -/
inductive Sanction
  | suspension (months : Nat)          -- a)
  | accessLimitation (months : Nat)    -- b)
  | consultationExclusion (months : Nat) -- c)

def Sanction.months : Sanction → Nat
  | .suspension m | .accessLimitation m | .consultationExclusion m => m

/-- Source: Lei 5-A/2026 [decreto] art. 11 n.ºs 1, 4 (vigor 1900-01-01). A sanction requires a
violation and a procedure with defence guarantees; each lasts "até 2 anos" (≤ 24 months); a) does
not apply to entities whose inscription is automatic. -/
def sanctionValid (e : Entity) (violation defenceProcedure : Bool) (s : Sanction) : Bool :=
  violation && defenceProcedure && decide (s.months ≤ 24) &&
  (match s with
   | .suspension _ => !e.autoRegistered
   | _ => true)

theorem autoReg_no_suspension (e : Entity) (h : e.autoRegistered = true) (v d : Bool) (m : Nat) :
    sanctionValid e v d (.suspension m) = false := by
  simp [sanctionValid, h]

theorem autoReg_consultation_exclusion (e : Entity) :
    sanctionValid e true true (.consultationExclusion 24) = true := by
  simp [sanctionValid, Sanction.months]

/-- Source: Lei 5-A/2026 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Former office-holders, staff
and cabinet members may not represent interests before the body where they served for three years
from cessation (CC 279 c): banned through the corresponding day). -/
def coolingOffBanned (cessation : Date) (sameBody : Bool) (day : Date) : Bool :=
  sameBody && decide (cessation.toDays < day.toDays ∧ day.toDays ≤ (addMonths cessation 36).toDays)

theorem coolingOff_last_day :
    coolingOffBanned ⟨2026, 3, 15⟩ true ⟨2029, 3, 15⟩ = true ∧
    coolingOffBanned ⟨2026, 3, 15⟩ true ⟨2029, 3, 16⟩ = false := by decide +kernel

/-- Source: Lei 5-A/2026 [decreto] art. 12 n.º 2 a)–c) (vigor 1900-01-01). Representation on behalf
of third parties is incompatible with: a) office in a sovereign body, political or senior public
office; b) office in an independent administrative entity or regulator; c) cabinet functions. -/
def incompatible (onBehalfOfThirdParties sovereignOrPolitical regulator cabinet : Bool) : Bool :=
  onBehalfOfThirdParties && (sovereignOrPolitical || regulator || cabinet)

/-! ## Portaria 260-A/2014 -/

/-- Kinds of complemento de formação superior, by the article that requires it. -/
inductive Cfs | art3 | art4 | art5
  deriving DecidableEq, Repr

/-- Source: Portaria 260-A/2014 [corpo] art. 7 n.ºs 1–3 (vigor 1900-01-01). Credits per component:
n.º 1 (art. 3): 10+10+10+10; n.º 2 (art. 4): 10+10+10; n.º 3 (art. 5): 20+10. -/
def components : Cfs → List Nat
  | .art3 => [10, 10, 10, 10]
  | .art4 => [10, 10, 10]
  | .art5 => [20, 10]

/-- Credits required by arts. 3 (i), 4 (i) and 5 n.º 1 (i). -/
def requiredCredits : Cfs → Nat
  | .art3 => 40 | .art4 => 30 | .art5 => 30

theorem art7_matches_arts3to5 (k : Cfs) : (components k).foldl (· + ·) 0 = requiredCredits k := by
  cases k <;> rfl

/-- Source: Portaria 260-A/2014 [corpo] art. 10 n.ºs 1–2 (vigor 1900-01-01). A complement may run
only after registration by the DGES; registration is refused if it does not meet the requirements
(here: the component structure of art. 7). -/
def registrable (k : Cfs) (offered : List Nat) : Bool := offered == components k
def mayOperate (registered : Bool) : Bool := registered

/-- Further qualifications. -/
structure Candidate where
  q110 : Bool
  q220 : Bool
  q330 : Bool
  masterRef7 : Bool               -- mestre em ensino de Inglês e outra LE no EB, ref. 7 DL 43/2007
  didSupervisedPractice1C : Bool  -- prática de ensino supervisionada de Inglês no 1.º ciclo
  experience1CEnglish : Bool
  cfs : Option Cfs                -- complement completed (registered, art. 10)
  celtaYL : Bool
  steadyGo : Bool                 -- módulos STEADY e GO do CiPELT

/-- Source: Portaria 260-A/2014 [corpo] art. 3 (vigor 2017-06-26). Group 110 + experience + (40-credit
complement or CELTA and YL). -/
def viaArt3 (c : Candidate) : Bool :=
  c.q110 && c.experience1CEnglish && (c.cfs == some .art3 || c.celtaYL)

/-- Source: Portaria 260-A/2014 [corpo] art. 4 (vigor 2017-06-26). Group 220 + experience + (30-credit
complement or STEADY and GO). -/
def viaArt4 (c : Candidate) : Bool :=
  c.q220 && c.experience1CEnglish && (c.cfs == some .art4 || c.steadyGo)

/-- Source: Portaria 260-A/2014 [corpo] art. 5 n.º 1 (vigor 2017-06-26). Group 330, or master ref. 7
without supervised practice of English in the 1.º ciclo, + experience + (30-credit complement or
STEADY and GO). -/
def viaArt5 (c : Candidate) : Bool :=
  (c.q330 || (c.masterRef7 && !c.didSupervisedPractice1C)) && c.experience1CEnglish &&
  (c.cfs == some .art5 || c.steadyGo)

def qualified120 (c : Candidate) : Bool := viaArt3 c || viaArt4 c || viaArt5 c

/-- Source: Portaria 260-A/2014 [corpo] art. 5 n.º 2 (vigor 2017-06-26). For master's holders
qualified under n.º 1, the professional classification for group 120 is their master's grade. -/
def classification120 (masterGrade : Nat) : Nat := masterGrade

/-- Experience in English teaching in the 1.º ciclo is necessary on every route. -/
theorem experience_necessary (c : Candidate) (h : c.experience1CEnglish = false) :
    qualified120 c = false := by
  simp [qualified120, viaArt3, viaArt4, viaArt5, h]

/-- Source: Portaria 260-A/2014 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Creditable credits:
a) degree courses without cap; b) accredited continuous training, ≤ 10; c) English training by
HEIs or credible institutions, ≤ 20. -/
def creditable (degree continuous english : Nat) : Nat :=
  degree + min continuous 10 + min english 20

theorem creditation_max (c e : Nat) : creditable 0 c e ≤ 30 := by
  unfold creditable; omega

/-- Without any degree-course training, b) + c) can cover the whole 30-credit complement of art. 4. -/
theorem art4_fully_creditable_without_degree :
    creditable 0 10 20 = requiredCredits .art4 := rfl

/-! ## Portaria 157-A/2015 (annex: concurso for conselheiro de embaixada) — CPA counting -/

/-- Working-day period of `n` days from day `s` under the CPA regime. -/
def wdays (s n : Nat) : Nat := cpaEnd pt false s n

/-- Source: Portaria 157-A/2015 [anexo] art. 7 n.º 1 (vigor 2018-03-07). Applications within 10
working days from the publication of the notice in the DR. -/
def applicationDeadline (pub : Nat) : Nat := wdays pub 10

/-- Source: Portaria 157-A/2015 [anexo] art. 9 n.º 3 (vigor 1900-01-01). The jury may ask for
written information within a period not exceeding five working days, until the end of selection. -/
def infoRequestValid (periodWorkingDays : Nat) (beforeEndOfSelection : Bool) : Bool :=
  beforeEndOfSelection && decide (periodWorkingDays ≤ 5)

/-- Source: Portaria 157-A/2015 [anexo] art. 10 n.ºs 1–5 (vigor 2018-03-07). n.º 1 provisional list
within 10 working days of the end of applications; n.º 2 observations within "10 dias" of
notification; n.º 4 appeal to the Minister within 10 working days of notification of the definitive
list, decided within 10 working days; n.º 5 corrections within 3 working days of the last decision. -/
def provisionalListDeadline (endApps : Nat) : Nat := wdays endApps 10
def observationsDeadline (notif : Nat) : Nat := cpaEnd pt false notif 10
def appealDeadline (notifDef : Nat) : Nat := wdays notifDef 10
def appealDecisionDeadline (appeal : Nat) : Nat := wdays appeal 10
def correctionsDeadline (lastDecision : Nat) : Nat := wdays lastDecision 3

/-- Under the CPA regime the plain "10 dias" of n.º 2 equal the "10 dias úteis" of n.ºs 1 and 4. -/
theorem cpa_ten_days_eq_ten_working_days (s : Nat) : observationsDeadline s = appealDeadline s := rfl

/-- Source: Portaria 157-A/2015 [anexo] art. 12 n.ºs 1, 2, 4 (vigor 2018-03-07). Provisional final
list approved within 5 working days of the end of selection, comments within 10 working days;
minutes signed within 2 working days; reclamation within 10 working days of homologation, decided
in equal period. -/
def finalListApproval (endSel : Nat) : Nat := wdays endSel 5
def finalListComments (disclosure : Nat) : Nat := wdays disclosure 10
def minutesSigned (approvalMeeting : Nat) : Nat := wdays approvalMeeting 2
def reclamationDeadline (homolog : Nat) : Nat := wdays homolog 10
def reclamationDecision (recl : Nat) : Nat := wdays recl 10

/-- Applications against a notice published on Wed 2026-12-09 close on Wed 2026-12-23
(no holiday intervenes: 8 Dec is before the start). -/
example : applicationDeadline (Date.toDays ⟨2026, 12, 9⟩) = Date.toDays ⟨2026, 12, 23⟩ := by decide +kernel

/-! ## Portaria 45/2021 (RNCCI prices) -/

/-- Source: Portaria 45/2021 [decreto] art. 5 (vigor 1900-01-01). Contracts may provide for
reservation of places when occupancy ≥ 85 %, paying the daily rate minus the charges of arts. 10,
12 and 13 (`excluded`). Occupancy given as occupied / capacity. -/
def reservationAllowed (occupied capacity : Nat) : Bool := decide (85 * capacity ≤ 100 * occupied)
def reservationPayment (daily excluded : Cents) : Cents := daily - excluded

theorem reservation_threshold_inclusive :
    reservationAllowed 85 100 = true ∧ reservationAllowed 84 100 = false := by decide +kernel

/-- Source: Portaria 45/2021 [decreto] art. 9 n.ºs 1–2 (vigor 2025-04-10). Prices of annexes I–II
are updated at the start of each year by the average CPI variation of the last 12 months (`cpi`,
milli-percent; result in 10⁻⁵ cent); n.º 2: a reasoned revision (`revised`) replaces it. -/
def updatedPrice (price : Cents) (cpi : Rate) (revised : Option Int) : Int :=
  match revised with
  | some p => p
  | none => price * 100000 + scaled price cpi

theorem update_mono (p q : Cents) (cpi : Rate) (hc : -100000 ≤ cpi) (h : p ≤ q) :
    updatedPrice p cpi none ≤ updatedPrice q cpi none := by
  unfold Cents Rate at *
  simp only [updatedPrice, scaled]
  have : p * (100000 + cpi) ≤ q * (100000 + cpi) := Int.mul_le_mul_of_nonneg_right h (by omega)
  simp only [Int.mul_add] at this
  omega

/-- Source: Portaria 45/2021 [decreto] art. 10 n.ºs 2–4 (vigor 2025-04-10). In long-term and
maintenance units the daily value per user is increased by 25 € for patients referred by hospitals
or primary care with pressure ulcers that developed before the transfer, for at most six months
after the transfer, subject to the monthly assessment and prior validation by the regional
coordinating team. -/
def ulcerSupplement (longTermUnit referredByHospitalOrPHC ulcerBeforeTransfer monthlyAssessmentOk
    ercValidated : Bool) (transfer day : Date) : Cents :=
  if longTermUnit && referredByHospitalOrPHC && ulcerBeforeTransfer && monthlyAssessmentOk &&
      ercValidated && decide (transfer.toDays ≤ day.toDays ∧ day.toDays ≤ (addMonths transfer 6).toDays)
  then 2500 else 0

def dailyValueLongTerm (annexValue : Cents) (lt ref ulc ok val : Bool) (transfer day : Date) : Cents :=
  annexValue + ulcerSupplement lt ref ulc ok val transfer day

/-- After six months the supplement stops even if every other condition holds. -/
theorem ulcer_window_closed :
    ulcerSupplement true true true true true ⟨2026, 1, 31⟩ ⟨2026, 7, 31⟩ = 2500 ∧
    ulcerSupplement true true true true true ⟨2026, 1, 31⟩ ⟨2026, 8, 1⟩ = 0 := by decide +kernel

end Law.Acts.Varios.P1858
