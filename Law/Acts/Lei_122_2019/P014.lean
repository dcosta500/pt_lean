import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 122/2019 (Estatuto da Ordem dos Fisioterapeutas), batch 014 — elections, referendum, inscription,
# discipline

## Articles formalized (all from `Lei 122/2019 [anexo]`)
* 51: check of candidacies within 5 days of the close of the lists; 3 working days to cure; rejection within
  the following 48 hours.
* 52: ballots and admitted lists sent to every member with electoral capacity at least 7 days before the
  election.
* 56: complaints decided by the close of the vote; appeal to the comissão eleitoral decided within 48 hours and
  before the final count; appeal to the conselho jurisdicional within 3 working days; its decision within 10
  working days.
* 57: referendum (proposal of the bastonário, absolute majority of the conselho geral, no financial or
  disciplinary matters; binding test; mandatory for dissolution; prior legality check on pain of nullity).
* 58: annual report to the Assembleia da República and the Government by 31 March.
* 63: who may enrol; the only two grounds of refusal (no degree; expulsion less than five years ago);
  automatic cessation on a definitive interdiction; enrolment at any time.
* 66 n.ºs 2–3: identification of the associative organisation; 60 days when the fact arises after the request.
* 69: equiparação of EU/EEA associative organisations to sociedades de fisioterapeutas (majority of voting
  capital, or of voting rights when there is no share capital).
* 71 n.º 2: unpaid contributions for more than six months, after notice, bar participation and services.
* 77: prescription of the procedure (5 years or the longer criminal term; start by kind of infraction; one year
  from knowledge to open the process).
* 78: suspension (capped at 18 months) and interruption of the prescription term.
* 84: the sanction ladder, which sanction fits which case, fine of 1–10 × IAS, suspensions up to two years.
* 86: accessory sanctions (destitution; ineligibility up to 15 years) only with sanctions above repreensão.
* 88: suspension of advertência / repreensão (6–24 months) and of suspension (12–36 months); cessation.
* 91: 30-day payment period for fines; suspension of inscription on default, lifted only by payment.
* 93: prescription of sanctions (1 / 3 / 6 / 12 months from the decision becoming final).
* 98: preventive suspension (after hearing or no-show, 2/3 of the members of the organ, only for e)/f)
  infractions, at most 3 months, credited against the suspension sanction).
* 102: rehabilitation after expulsion (more than five years after trânsito em julgado, good conduct, request).

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a um ano» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than a year from the day after its last one, and not
  only when a thirteenth month is complete. The same for the six months of art. 71 n.º 2.
* Disciplinary durations in months (ℕ); calendar deadlines with `Law.Date`. "Dias" are calendar days
  (`Date.addDays`); "dias úteis" are an input date computed by the caller (no holiday calendar); "48 horas" are
  taken as two calendar days from the day the triggering period ends.
* "Cinco anos" after a date is `plusYears` (same day and month); a 29 February start gives an invalid date.
* Judgment facts (good conduct, gravity, "afete gravemente a dignidade", culpability, organ decisions) are
  `Bool` inputs. The IAS is a parameter (`ias`, cents).
* Art. 57 n.º 2 is the test of Lei 2/2013 art. 21 n.º 5 (`Ordens.binding`), with "membros da Ordem" as
  denominator.
* Art. 84 n.º 5 (suspension of rights for culpable non-payment of quotas for more than a year) is the
  exception of Lei 2/2013 art. 18 n.º 4 (`Ordens.lappQuotaSusp`); Lei 2/2013 art. 18 n.º 5 (voluntary payment
  bars or extinguishes the suspension) is not repeated in art. 84 and is added from the framework law.
* Art. 98 n.º 3 ("descontada na sanção de suspensão") is read as crediting both suspensions of art. 84 n.º 1
  d)–e); a preventive suspension followed by expulsion is not credited.

## Findings
* `reenrol_after_five_years_unconditional`, `reenrol_before_rehabilitation`: depends on the reading.
  Art. 63 n.º 4 says that enrolment «só pode ser recusada» for lack of a degree or, b), when the
  applicant was expelled «e ainda não tiverem decorrido cinco anos contados do trânsito em julgado
  da decisão». Art. 102 n.º 1 makes rehabilitation after expulsion depend «cumulativamente» on more
  than five years *and* on good conduct. Art. 63 n.º 6 keeps the «direito à reabilitação», but does
  not say that it is the only way back.
  - Art. 63 n.º 4 is exhaustive and covers a fresh application by an expelled former member (whose
    inscription was cancelled, art. 65 n.º 2 b)): from the fifth anniversary on, enrolment cannot be
    refused whatever the person's conduct. This route opens one day before the conditional one, so
    the good conduct of art. 102 n.º 1 b) never stands between an expelled physiotherapist and a
    return.
  - Art. 102 is the special and mandatory route for those who were expelled, and art. 63 n.º 4 b) is
    a further bar. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 63 n.º 1 c) admits EU/EEA professionals "nos termos do artigo 67.º", which regulates free provision of
  services (no enrolment); recognition for enrolment is art. 66 n.º 1. Wrong cross-reference, harmless
  (art. 66 n.º 1 governs anyway).
* Art. 93 gives no prescription term for advertência (`advertencia_no_prescription`), like OROC
  (`Ordens.oroc_prescription_gap`); the other terms are monotone in severity (`prescription_monotone`).
  Art. 93 c) cites "alíneas d) e e) do artigo 84.º" without "n.º 1": drafting slip.
* Art. 88 n.º 1 allows suspending advertência, repreensão and suspension, but not the fine, which sits
  between them (`multa_not_suspendable`).
* `proc_bound`, `proc_bound_attained`, `physio_bound_below_osae`: with both interruptions and the maximal
  18-month suspension, a procedure can run up to 196 months after the facts (OSAE: 202).
* Art. 91 n.º 2 suspends the inscription for a fine unpaid after 30 days with no culpability or 12-month
  condition (`fine_default_suspends_fast`); read as enforcement, not the sanction of art. 84 n.º 5. Likewise
  art. 71 n.º 2 (6 months, after notice, no culpability) is a non-disciplinary impediment.
* `quota_susp_matches_lapp`: art. 84 n.º 5 reproduces Lei 2/2013 art. 18 n.º 4.
* `preventive_credit_can_exceed`: a 3-month preventive suspension credited against a 1-month suspension
  sanction leaves nothing to serve; the text does not say what happens to the surplus.

## Left out
* Arts. 52 n.º 1, 58 n.ºs 2–3, 63 n.º 5 (linguistic check left to Lei 9/2009), 66 n.º 1, 71 n.º 1 (catalogue of
  rights), 84 n.ºs 8–9, 102 n.º 2 (publicity) carry no decidable condition beyond what is encoded; art. 57
  n.ºs 5–6 are references to the electoral regime and to the general principles of political referendums.
-/

namespace Law.Acts.Lei_122_2019.P014

open Law

/-- Same day and month, `k` years later (calendar-year arithmetic). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- `k` calendar days before `t`. -/
def minusDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## Art. 51 — verification and cure of candidacies -/

/-- Source: Lei 122/2019 [anexo] art. 51 n.º 1 (vigor 1900-01-01). The comissão eleitoral checks the
candidacies within the five days following the close of the period for submitting lists. -/
def verificationDeadline (listsClose : Date) : Date := listsClose.addDays 5

/-- Source: Lei 122/2019 [anexo] art. 51 n.ºs 2–3 (vigor 1900-01-01). Irregularities are notified to the first
signatory, to be cured within three working days (`cureEnd`, the end of that period, computed by the caller);
an uncured candidacy must be rejected within the following 48 hours (two days). -/
def rejectionDeadline (cureEnd : Date) : Date := cureEnd.addDays 2

/-- Source: Lei 122/2019 [anexo] art. 51 n.ºs 2–3 (vigor 1900-01-01). Fate of a candidacy found irregular:
cured within the period → admitted; otherwise rejected (by `rejectionDeadline`). -/
def candidacyAdmitted (irregular curedInTime : Bool) : Bool := !irregular || curedInTime

/-! ## Art. 52 — ballots -/

/-- Source: Lei 122/2019 [anexo] art. 52 n.º 2 (vigor 1900-01-01). Ballots and admitted lists are sent to all
members with electoral capacity until seven days before the election date. -/
def ballotSendDeadline (election : Date) : Date := minusDays election 7

def ballotsOnTime (election sent : Date) : Prop := sent ≤ ballotSendDeadline election

/-! ## Art. 56 — complaints and appeals -/

/-- Source: Lei 122/2019 [anexo] art. 56 n.º 2 (vigor 1900-01-01). The comissão eleitoral decides the appeal
within 48 hours (two days from lodging) and before the final count. -/
def ceAppealOk (lodged decided finalCount : Date) : Prop :=
  decided ≤ lodged.addDays 2 ∧ decided < finalCount

/-- Source: Lei 122/2019 [anexo] art. 56 n.ºs 3–4 (vigor 1900-01-01). Appeal to the conselho jurisdicional
admissible iff lodged by the end of three working days from posting and publication (`end3wd`, computed by the
caller); its decision is due by the end of ten working days (`end10wd`). -/
def cjAppealAdmissible (posted lodged end3wd : Date) : Prop := posted ≤ lodged ∧ lodged ≤ end3wd

def cjDecisionOnTime (decided end10wd : Date) : Prop := decided ≤ end10wd

/-- Source: Lei 122/2019 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Complaints to the polling station are
decided by the close of the vote (same day, hours as minutes since midnight). -/
def complaintOnTime (decidedAt closeAt : Nat) : Prop := decidedAt ≤ closeAt

/-! ## Art. 57 — referendum -/

inductive Matter | competenceCG | competenceBastonario | competenceDirecao | financial | disciplinary
  | dissolution | other
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 57 n.ºs 1, 3 (vigor 2024-03-01). A referendum may be called on a
proposal of the bastonário, by absolute majority of the conselho geral (`yes` of `members` of the organ), on
matters of the competence of that organ, the bastonário or the direção, excluding financial and disciplinary
ones; the dissolution of the Order is subject to a mandatory referendum. -/
def referendumMayBeCalled (m : Matter) (proposedByBastonario : Bool) (yes members : Nat) : Prop :=
  (m = .competenceCG ∨ m = .competenceBastonario ∨ m = .competenceDirecao ∨ m = .dissolution) ∧
  proposedByBastonario = true ∧ 2 * yes > members

/-- Source: Lei 122/2019 [anexo] art. 57 n.º 3 (vigor 2024-03-01). Dissolution only through a referendum. -/
def referendumMandatory (m : Matter) : Bool := m == .dissolution

/-- Source: Lei 122/2019 [anexo] art. 57 n.º 2 (vigor 2024-03-01). Binding if more than half of the members of
the Order vote, or the proposal gets more than 66 % of the votes with participation above 40 %. `m` members,
`v` voters, `y` yes votes. -/
def physioBinding (m v y : Nat) : Prop := 2 * v > m ∨ (100 * y > 66 * v ∧ 100 * v > 40 * m)

/-- Source: Lei 122/2019 [anexo] art. 57 n.º 4 (vigor 2024-03-01). A referendum held without the prior legality
check of the conselho jurisdicional is null (and engages disciplinary liability of whoever allowed it). -/
def referendumValid (legalityChecked : Bool) : Bool := legalityChecked

theorem referendum_matches_lapp (m v y : Nat) :
    physioBinding m v y ↔ Law.Profissoes.Ordens.binding m v y := Iff.rfl

/-- Financial and disciplinary matters can never be put to referendum. -/
theorem no_financial_or_disciplinary_referendum (p : Bool) (y n : Nat) :
    ¬ referendumMayBeCalled .financial p y n ∧ ¬ referendumMayBeCalled .disciplinary p y n := by
  unfold referendumMayBeCalled; constructor <;> intro h <;> rcases h with ⟨h, _⟩ <;>
    rcases h with h | h | h | h <;> cases h

/-! ## Art. 58 — annual report -/

/-- Source: Lei 122/2019 [anexo] art. 58 n.º 1 (vigor 1900-01-01). The annual report is presented to the
Assembleia da República and the Government by 31 March of each year. -/
def reportDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

def reportOnTime (year : Nat) (presented : Date) : Prop := presented ≤ reportDeadline year

/-! ## Art. 63 — inscription; art. 102 — rehabilitation -/

/-- Academic route to enrolment. -/
inductive Qualification
  /-- Portuguese higher degree in physiotherapy after a course of `years` curricular years -/
  | ptDegree (years : Nat)
  /-- foreign higher degree with equivalence granted (`equiv`) -/
  | foreignDegree (equiv : Bool)
  /-- EU/EEA national with qualifications obtained abroad, recognised (`recognised`) -/
  | euRecognised (recognised : Bool)
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 63 n.º 1 a)–c) (vigor 2024-03-01). Qualifications that allow enrolment:
a Portuguese degree after at least four curricular years, a foreign degree with equivalence, or recognised
EU/EEA qualifications. -/
def qualifies : Qualification → Bool
  | .ptDegree y => decide (4 ≤ y)
  | .foreignDegree e => e
  | .euRecognised r => r
  | .none => false

/-- Source: Lei 122/2019 [anexo] art. 63 n.º 4 (vigor 2024-03-01). Enrolment may be refused only for lack of
qualification or when the applicant was expelled (trânsito em julgado on `expelledFinal`) and five years have
not yet elapsed on the application date `req`. -/
def refusalAllowed (q : Qualification) (expelledFinal : Option Date) (req : Date) : Prop :=
  qualifies q = false ∨
  (match expelledFinal with
   | some t => req < plusYears t 5
   | none => False)

/-- Source: Lei 122/2019 [anexo] art. 63 n.ºs 6–7 (vigor 2024-03-01). The inscription ceases automatically on a
penalty with the effect of a definitive interdiction of practice; otherwise enrolment may occur at any time. -/
def inscriptionCeases (definitiveInterdiction : Bool) : Bool := definitiveInterdiction

/-- Source: Lei 122/2019 [anexo] art. 102 n.º 1 (vigor 2024-03-01). Rehabilitation of an expelled member, on
request, requires more than five years since the trânsito em julgado and good conduct (cumulative). -/
def rehabilitationAllowed (expelledFinal req : Date) (requested goodConduct : Bool) : Prop :=
  plusYears expelledFinal 5 < req ∧ requested = true ∧ goodConduct = true

/-- Finding that depends on the reading: if art. 63 n.º 4 also governs the return of an expelled
member, from the fifth anniversary of the expulsion on a qualified applicant cannot be refused,
whatever their conduct. If art. 102 is the only route for them, there is no defect. -/
theorem reenrol_after_five_years_unconditional (q : Qualification) (t req : Date)
    (hq : qualifies q = true) (h : plusYears t 5 ≤ req) : ¬ refusalAllowed q (some t) req := by
  unfold refusalAllowed
  intro hr
  rcases hr with hr | hr
  · rw [hq] at hr; cases hr
  · simp only at hr
    change (plusYears t 5).key ≤ req.key at h
    change req.key < (plusYears t 5).key at hr
    omega

/-- Finding that depends on the reading, as above: on the fifth anniversary of the trânsito em
julgado, re-enrolment under art. 63 n.º 4 cannot be refused, while rehabilitation is not yet
available even with good conduct. -/
theorem reenrol_before_rehabilitation :
    ¬ refusalAllowed (.ptDegree 4) (some ⟨2020, 6, 1⟩) ⟨2025, 6, 1⟩ ∧
    ¬ rehabilitationAllowed ⟨2020, 6, 1⟩ ⟨2025, 6, 1⟩ true true := by
  unfold refusalAllowed rehabilitationAllowed plusYears qualifies; decide

/-- A course of three curricular years never qualifies through route a). -/
theorem three_year_degree_refusable (e : Option Date) (req : Date) :
    refusalAllowed (.ptDegree 3) e req := by
  unfold refusalAllowed qualifies; left; decide

/-! ## Art. 66 — establishment -/

/-- Source: Lei 122/2019 [anexo] art. 66 n.ºs 2–3 (vigor 2024-03-01). A professional acting within an
associative organisation must identify it in the recognition request; if that fact arises after the request
(`arose`), within 60 days. `identified` is the date of identification. -/
def organisationIdentifiedOnTime (request arose identified : Date) : Prop :=
  if arose ≤ request then identified ≤ request else identified ≤ arose.addDays 60

/-! ## Art. 69 — associative organisations from other Member States -/

/-- Source: Lei 122/2019 [anexo] art. 69 n.ºs 1–2 (vigor 2024-03-01). Equiparação to a sociedade de
fisioterapeutas: the voting capital belongs mostly to the professionals and/or to other associative
organisations controlled by them; with no share capital, the majority of voting rights. Shares in basis
points of the total (10000). -/
def equiparada (hasCapital : Bool) (votingCapitalProf votingRightsProf : Nat) : Prop :=
  if hasCapital then 2 * votingCapitalProf > 10000 else 2 * votingRightsProf > 10000

/-- An exact 50 % split never qualifies. -/
theorem half_not_equiparada (c : Bool) : ¬ equiparada c 5000 5000 := by
  unfold equiparada; cases c <;> decide

/-! ## Art. 71 n.º 2 — unpaid contributions -/

/-- Source: Lei 122/2019 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Non-payment of contributions for more than
six months, after prior notice, bars participation in the institutional life and use of the services while it
lasts. -/
def participationBarred (unpaidSince today : Date) (noticeGiven stillUnpaid : Bool) : Prop :=
  Law.Prazos.addMonths unpaidSince 6 < today ∧ noticeGiven = true ∧ stillUnpaid = true

/-- Unpaid since 10 January 2026: more than six months from 11 July on, although only six are
complete. -/
example : ¬ participationBarred ⟨2026, 1, 10⟩ ⟨2026, 7, 10⟩ true true ∧
    participationBarred ⟨2026, 1, 10⟩ ⟨2026, 7, 11⟩ true true := by
  unfold participationBarred
  decide

/-! ## Arts. 77–78 — prescription of the procedure -/

/-- Source: Lei 122/2019 [anexo] art. 77 n.ºs 1–2 (vigor 1900-01-01). Five years (60 months), or the longer
criminal prescription term when the infraction is also a crime (`crime`, months; 0 if none). -/
def procTerm (crime : Nat) : Nat := Law.Profissoes.Ordens.procTerm 60 crime

inductive InfractionKind | instantanea | continuada | permanente
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 77 n.ºs 3–4 (vigor 1900-01-01). Start of the term: the practice of an
instantaneous infraction, the last act of a continued one, the end of consummation of a permanent one. -/
def termStart (k : InfractionKind) (practice lastAct endOfConsummation : Nat) : Nat :=
  match k with
  | .instantanea => practice
  | .continuada => lastAct
  | .permanente => endOfConsummation

/-- Source: Lei 122/2019 [anexo] art. 77 n.º 5 (vigor 1900-01-01). The procedure also prescribes if the process
is not opened within one year (12 months) of knowledge by the competent organ or of the participation. -/
def prescribedForInaction (knowledge opened : Nat) : Prop := opened > knowledge + 12

/-- Source: Lei 122/2019 [anexo] art. 78 n.ºs 1–2 (vigor 1900-01-01). Suspension of the term (criminal
proceedings pending; disciplinary process pending after the accusation), never beyond 18 months. -/
def effectiveSuspension (s : Nat) : Nat := min s 18

/-- Source: Lei 122/2019 [anexo] art. 78 n.ºs 3–5 (vigor 1900-01-01), with art. 77 n.º 1. Interruption by
notification of the instauração (`a`) and of the accusation (`b`), each starting a new 60-month term; the
latest moment the procedure can still be alive, months after the start of the term. -/
def procDeadline (b s : Nat) : Nat := Law.Profissoes.Ordens.plainDeadline b (effectiveSuspension s)

/-- With both interruptions and maximal suspension, a procedure is alive at most 196 months after the
facts. -/
theorem proc_bound (a b s : Nat) (h : Law.Profissoes.Ordens.schedOk 18 a b s) : procDeadline b s ≤ 196 := by
  unfold procDeadline effectiveSuspension Law.Profissoes.Ordens.plainDeadline
  unfold Law.Profissoes.Ordens.schedOk at h; omega

theorem proc_bound_attained :
    Law.Profissoes.Ordens.schedOk 18 59 118 18 ∧ procDeadline 118 18 = 196 := by
  unfold procDeadline effectiveSuspension Law.Profissoes.Ordens.plainDeadline Law.Profissoes.Ordens.schedOk
  decide

/-- The 18-month cap makes the physiotherapists' bound strictly below the OSAE one (202 months). -/
theorem physio_bound_below_osae (a b s : Nat) (h : Law.Profissoes.Ordens.schedOk 18 a b s) :
    procDeadline b s < 202 := by
  have := proc_bound a b s h; omega

/-! ## Art. 84 — sanctions -/

/-- Source: Lei 122/2019 [anexo] art. 84 n.º 1 (vigor 1900-01-01). a) advertência; b) repreensão registada;
c) multa (cents); d) suspension of rights and privileges, including electoral rights (months);
e) suspension of professional practice (months); f) expulsão. -/
inductive Sanction
  | adv | repreensao | multa (c : Int) | suspDireitos (m : Nat) | suspExercicio (m : Nat) | expulsao
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 84 n.ºs 1 d)–e), 4 (vigor 1900-01-01). Fine between 1 and 10 × IAS;
both suspensions up to two years. -/
def Sanction.valid (ias : Int) : Sanction → Prop
  | .multa c => ias ≤ c ∧ c ≤ 10 * ias
  | .suspDireitos m => 0 < m ∧ m ≤ 24
  | .suspExercicio m => 0 < m ∧ m ≤ 24
  | _ => True

def Sanction.rank : Sanction → Nat
  | .adv => 0 | .repreensao => 1 | .multa _ => 2 | .suspDireitos _ => 3 | .suspExercicio _ => 4
  | .expulsao => 5

/-- Inputs to art. 84 n.ºs 2–7 (judgment facts as `Bool`). -/
structure Case where
  culpaLeve : Bool
  /-- serious harm to a third party or to the Order resulted -/
  seriousHarm : Bool
  negligenciaGrave : Bool
  semGravidade : Bool
  /-- reincidence in an infraction of the advertência kind -/
  reincidAdv : Bool
  /-- grave infraction not deserving a more severe sanction -/
  graveNotMore : Bool
  culpableQuota : Bool
  quotaUnpaidSince : Date
  today : Date
  /-- quotas in debt paid voluntarily (Lei 2/2013 art. 18 n.º 5) -/
  voluntarilyPaid : Bool
  /-- gravely affects the dignity and prestige of the profession, or harms relevant rights of others -/
  gravelyAffects : Bool
  muitoGrave : Bool
  /-- put life or physical integrity at stake, or gravely harmful to honour or property of others -/
  lifeOrHonour : Bool

/-- Source: Lei 122/2019 [anexo] art. 84 n.ºs 2–7 (vigor 1900-01-01). Which kind of sanction the facts call
for. For d) the voluntary-payment bar of Lei 2/2013 art. 18 n.º 5 is added. -/
def fits (k : Case) : Sanction → Prop
  | .adv => k.culpaLeve = true ∧ k.seriousHarm = false
  | .repreensao => k.negligenciaGrave = true ∨ k.semGravidade = true ∨ k.reincidAdv = true
  | .multa _ => k.graveNotMore = true
  | .suspDireitos _ => k.culpableQuota = true ∧
      Law.Prazos.addMonths k.quotaUnpaidSince 12 < k.today ∧ k.voluntarilyPaid = false
  | .suspExercicio _ => k.gravelyAffects = true
  | .expulsao => k.muitoGrave = true ∧ k.lifeOrHonour = true

/-- Art. 84 n.º 5 reproduces the exception of Lei 2/2013 art. 18 n.º 4. -/
theorem quota_susp_matches_lapp (k : Case) (m : Nat) (h : k.voluntarilyPaid = false) :
    fits k (.suspDireitos m) ↔
      Law.Profissoes.Ordens.lappQuotaSusp k.culpableQuota k.quotaUnpaidSince k.today := by
  simp [fits, Law.Profissoes.Ordens.lappQuotaSusp, h]

/-- On the last day of the first year of culpable non-payment, sanction d) does not fit yet. -/
theorem one_year_quota_not_enough (k : Case) (m : Nat)
    (h : ¬ Law.Prazos.addMonths k.quotaUnpaidSince 12 < k.today) :
    ¬ fits k (.suspDireitos m) :=
  fun hf => h hf.2.1

/-! ## Art. 86 — accessory sanctions -/

/-- Source: Lei 122/2019 [anexo] art. 86 (vigor 1900-01-01). Accessory sanctions only with a sanction more
severe than repreensão registada: a) destitution, if the member holds office in an organ of the Order;
b) ineligibility for candidate lists for at most 15 years (180 months). -/
def destitutionAllowed (s : Sanction) (holdsOffice : Bool) : Prop := s.rank > 1 ∧ holdsOffice = true

def ineligibilityAllowed (s : Sanction) (months : Nat) : Prop := s.rank > 1 ∧ months ≤ 180

/-- The fine is the lightest sanction that can carry an accessory sanction. -/
theorem accessory_threshold (s : Sanction) :
    ineligibilityAllowed s 180 ↔ (s ≠ .adv ∧ s ≠ .repreensao) := by
  cases s <;> simp [ineligibilityAllowed, Sanction.rank]

/-! ## Art. 88 — suspension of sanctions -/

/-- Source: Lei 122/2019 [anexo] art. 88 n.ºs 1–2 (vigor 1900-01-01). Advertência, repreensão and suspension
may be suspended (when the judgment test of n.º 1 holds, `favourable`); the period is 6–24 months for the first
two and 12–36 months for suspension. Fine and expulsion cannot be suspended. -/
def suspensionPeriodOk (s : Sanction) (favourable : Bool) (p : Nat) : Prop :=
  favourable = true ∧
  match s with
  | .adv | .repreensao => 6 ≤ p ∧ p ≤ 24
  | .suspDireitos _ | .suspExercicio _ => 12 ≤ p ∧ p ≤ 36
  | _ => False

/-- Source: Lei 122/2019 [anexo] art. 88 n.º 3 (vigor 1900-01-01). The suspension ends when the member is
convicted in a new disciplinary process. -/
def suspensionCeases (newConviction : Bool) : Bool := newConviction

theorem multa_not_suspendable (c : Int) (f : Bool) (p : Nat) : ¬ suspensionPeriodOk (.multa c) f p := by
  simp [suspensionPeriodOk]

/-! ## Art. 91 — payment of fines -/

/-- Source: Lei 122/2019 [anexo] art. 91 n.º 1 (vigor 1900-01-01). Fines are paid within 30 days of the start
of effects of the sanction. -/
def fineDeadline (effects : Date) : Date := effects.addDays 30

/-- Source: Lei 122/2019 [anexo] art. 91 n.ºs 2–3 (vigor 1900-01-01). Unpaid by the deadline → inscription
suspended (by decision of the disciplinary organ); the suspension is lifted only after payment. -/
def inscriptionSuspendedForFine (effects : Date) (paid : Option Date) (today : Date) : Prop :=
  fineDeadline effects < today ∧
  match paid with
  | some p => fineDeadline effects < p ∧ today < p
  | none => True

/-- A fine unpaid on day 31 already exposes the member to suspension, with no culpability test and long before
the 12 months that unpaid quotas require. -/
theorem fine_default_suspends_fast :
    inscriptionSuspendedForFine ⟨2026, 1, 1⟩ none ⟨2026, 2, 1⟩ ∧
    ¬ Law.Profissoes.Ordens.lappQuotaSusp false ⟨2026, 1, 1⟩ ⟨2026, 2, 1⟩ := by
  unfold inscriptionSuspendedForFine fineDeadline Law.Profissoes.Ordens.lappQuotaSusp
  refine ⟨⟨by decide, trivial⟩, ?_⟩
  simp

/-! ## Art. 93 — prescription of sanctions -/

/-- Source: Lei 122/2019 [anexo] art. 93 (vigor 1900-01-01). Months from the decision becoming final:
repreensão 1, multa 3, both suspensions 6, expulsão 12. No term for advertência (`none`). -/
def sanctionPrescription : Sanction → Option Nat
  | .adv => none
  | .repreensao => some 1
  | .multa _ => some 3
  | .suspDireitos _ | .suspExercicio _ => some 6
  | .expulsao => some 12

theorem advertencia_no_prescription : sanctionPrescription .adv = none := rfl

theorem prescription_monotone (s t : Sanction) (p q : Nat) (h : s.rank ≤ t.rank)
    (hs : sanctionPrescription s = some p) (ht : sanctionPrescription t = some q) : p ≤ q := by
  cases s <;> cases t <;> simp [sanctionPrescription, Sanction.rank] at * <;> omega

/-! ## Art. 98 — preventive suspension -/

/-- Source: Lei 122/2019 [anexo] art. 98 n.ºs 1–3 (vigor 1900-01-01). After hearing the accused (or his
no-show), by two thirds of the members of the competent organ (`fav` of `members`), only on indications of an
infraction punishable with e) or f); at most three months. -/
def preventiveAllowed (heardOrNoShow : Bool) (fav members : Nat) (indicated : Sanction) (months : Nat) : Prop :=
  heardOrNoShow = true ∧ 3 * fav ≥ 2 * members ∧ indicated.rank ≥ 4 ∧ months ≤ 3

/-- Source: Lei 122/2019 [anexo] art. 98 n.º 3 (vigor 1900-01-01). The preventive suspension is always
credited against a suspension sanction: months still to serve. Not credited against other sanctions. -/
def remainingAfterCredit (final : Sanction) (preventive : Nat) : Option Nat :=
  match final with
  | .suspDireitos m | .suspExercicio m => some (m - preventive)
  | _ => none

theorem preventive_same_majority_as_osae (fav members : Nat) :
    (3 * fav ≥ 2 * members) ↔ Law.Profissoes.Ordens.osaeTwoThirds fav members := Iff.rfl

theorem preventive_credit_can_exceed :
    preventiveAllowed true 2 3 (.suspExercicio 1) 3 ∧ remainingAfterCredit (.suspExercicio 1) 3 = some 0 := by
  unfold preventiveAllowed remainingAfterCredit Sanction.rank; decide

end Law.Acts.Lei_122_2019.P014
