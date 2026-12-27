import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei n.º 124/2015 (Estatuto da Ordem dos Médicos Dentistas, OMD) — batch 015

## Articles formalized
* `decreto` art. 3 (transitional deadlines 60 / 120 / 180 days) and art. 6 (entry into force).
* `anexo2` (Estatuto da OMD): arts. 10, 10-A, 11, 17, 23, 25-A, 26, 27, 28, 33, 34, 36, 40, 41, 42,
  46, 49, 50, 51, 52, 57.
Triaged: `anexo2` art. 48 (composition of the mesa of the conselho geral, organisational).

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a seis meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than six months from the day after the last one of
  them, and not only when one more month is complete.
* Periods in days are calendar days via `Law.Date.toDays`: `withinDays t a k` = `a` is on or after
  `t` and at most `k` days later. Years are compared with the key order of `Law.Date` (same day and
  month, `y + k`); durations of mandates and suspensions are in months (ℕ).
* Publication date 2015-09-02 is taken from the DB header of the act (DR n.º 171/2015). Art. 6:
  entry into force = publication + 30 days = 2015-10-02. Art. 3 n.ºs 1 and 3 count from
  publication, n.º 5 from entry into force (so 210 days after publication).
* Art. 10 n.ºs 8–12: the most recent criminal ground decides. A suspensão provisória / conviction for
  illegal practice "é motivo para a recusa" for 5 years after it becomes final: modelled as the
  Order *may* refuse (`mayRefuse`). After 5 years a new request is admitted unless new grounds arose
  after the first decision (n.º 12). Pending proceedings with indicia judged sufficient by the
  conselho diretivo give provisional inscription (n.º 9); an archive or acquittal makes it final
  (n.º 10). Provisional inscription gives no cédula and bars clinical direction (n.º 11).
* Art. 10-A: "dois terços dos votos de todos os membros" = 3·fav ≥ 2·members
  (`Ordens.osaeTwoThirds`). The organs it names ("conselho superior", "conselho regional") are
  checked against the closed list of organs of art. 25 n.º 1 (read from the DB, not in this batch).
* Art. 17: the capital requirement counts capital held by the professionals and by qualifying
  organisations; without share capital, the majority of voting rights decides (n.º 2).
* Art. 23 n.º 2: impediment when the full quota has been unpaid for more than 6 months after prior
  notice; it lasts while the debt persists.
* Art. 26: the sanction condition of n.º 1 is an input `worseThanWarning` (the sanction scale is in
  another article). The caps of Lei 2/2013 art. 16 n.º 2 are defined locally.
* Art. 40 n.ºs 6–7: the mandate resulting from anticipated elections is the 4-year mandate of
  art. 27 n.º 2 shortened or extended by at most 6 months (`anticipatedMandateOk`: 42–54 months).
* "Maioria simples" (arts. 42, 49 n.º 7) = more votes in favour than against. Art. 49 n.º 1
  "maioria do número legal" = more than half of the legal number; 20 % one hour later.
* Art. 51 n.º 3 c) "três quartos dos votos dos membros" = 4·fav ≥ 3·members; n.º 8 is the binding rule.

## Findings
* `incapacity_fails_with_named_organ`, `reinscription_fails_with_named_organ`,
  `expert_commission_fails_with_named_organ`: art. 10-A gives the incapacity deliberation to a
  «conselho superior» (n.ºs 5 and 7, and the appeal of n.º 9), and the nomination of two experts and
  the decision on re-inscription to a «conselho regional» (n.ºs 2 b) and 9). Neither is an organ of
  the OMD: art. 25 n.º 1 lists them all, and neither name occurs in any other article of the act.
  Only the two wrong names are claimed. That no incapacity can be declared, that the expert
  commission can never be formed and that no re-inscription can be decided is not claimed: it is the
  literal result of the wrong names. n.º 4 has the case follow the disciplinary procedure, «com as
  necessárias adaptações», and the disciplinary organ is the «conselho deontológico e de disciplina»
  (art. 25 n.º 1 f)).
* `anticipated_mandate_exceeds_lapp`, `two_mandates_exceed_lapp`: depends on the reading. Art. 40
  n.º 6 lets the mandate that results from anticipated elections be adjusted, «seja por antecipação
  ou por prolongamento do mesmo e no limite máximo de seis meses» (n.º 7 says when). By Lei 2/2013
  art. 15 n.º 5 mandates «não podem ser superiores a quatro anos, sendo renováveis apenas por uma
  vez», and that law prevails «sobre as normas legais ou estatutárias que as contrariem» (art. 52
  n.º 1).
  - The base is the 4-year mandate of art. 27 n.º 2: the mandate can reach 54 months, and with the
    one re-election of art. 27 n.º 3 a holder can serve 102 consecutive months against the 96 of the
    framework law.
  - The base is what was left of the interrupted mandate, and the extension stays within the four
    years. No defect. No theorem encodes this reading.
* `past_suspension_bars_election`: depends on the reading. Art. 26 n.º 1 only allows the election of
  a member «que não tenha sido objeto de sanção disciplinar final mais grave que a advertência»,
  with no time limit. By Lei 2/2013 art. 16 n.º 1 any member with the inscription in force and «no
  pleno exercício dos seus direitos pode votar e ser eleito», and n.º 2 lets the statutes require a
  minimum time of practice.
  - art. 16 is the complete list of the conditions: a member whose suspension ended years ago is
    eligible under the framework law and ineligible for good under the statute;
  - art. 16 does not say that it is complete, and the statute, a later and special law of the same
    rank, can add another condition. No defect.

## Notes (not findings)
* Art. 26 n.ºs 2–4 respect the caps of Lei 2/2013 art. 16 n.º 2 (`omd_seniority_within_lapp`).
* Art. 51 n.º 8 reproduces Lei 2/2013 art. 21 n.º 5 exactly (`omd_binding_eq_lapp`).
* Art. 57 n.º 5 (8 suplentes for 12 effective members) exceeds the 50 % limit of art. 28 n.º 2, which
  expressly excepts it (`cd_suplentes_need_exception`).
* Art. 33 n.º 3 sends the justification of the conselho fiscal to the conselho diretivo, but n.º 4 lets
  the conselho fiscal itself decide the loss of office; harmless.
* Art. 46: the electoral assembly works at second call with any attendance, the ordinary one needs 1 %
  (`electoral_second_call_laxer`); the first-call bases differ ("inscrição ativa" vs "em vigor").
* Art. 40 n.º 3 "três quartos, ou número ímpar seguinte" has no clear arithmetic meaning; modelled as
  at least 3/4. Art. 23 n.º 2 (impediment after 6 months) is not a disciplinary suspension, so it does
  not meet Lei 2/2013 art. 18 n.º 4 (`impediment_before_suspension`).

## Left out
Art. 3 n.ºs 2, 4 only as Booleans; art. 10 n.ºs 1, 3, 7, 13, 14, 15, 18 (procedure, discretionary
ministerial titles); art. 10-A n.ºs 4, 7, 8, 11, 12; art. 11 n.ºs 1–2; art. 23 n.º 1 (list of rights);
art. 27 n.ºs 1, 5 and 7; art. 28 n.ºs 6–8; art. 41 n.ºs 2–3; art. 46 n.º 3; art. 49 n.ºs 4–5;
art. 50 n.ºs 1, 2, 3 b)–g); art. 51 n.ºs 2, 5–7, 10; art. 52 n.ºs 3–4, 6–7, 9; art. 57 n.ºs 7, 9.
-/

namespace Law.Acts.Lei_124_2015.P015

open Law
open Law.Profissoes

/-! ## Calendar helpers -/

/-- `act` happens on or after `trigger` and at most `k` calendar days later. -/
def withinDays (trigger act : Date) (k : Nat) : Prop :=
  trigger.toDays ≤ act.toDays ∧ act.toDays ≤ trigger.toDays + k

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Decreto: entry into force and transitional rules -/

/-- Publication of Lei 124/2015 (DR n.º 171/2015, Série I, 2015-09-02), from the DB header. -/
def publication : Date := ⟨2015, 9, 2⟩

/-- Source: Lei 124/2015 [decreto] art. 6 (vigor 1900-01-01). Entry into force 30 days after
publication. -/
def entryIntoForce : Date := Date.addDays publication 30

example : entryIntoForce = ⟨2015, 10, 2⟩ := by decide +kernel

/-- Source: Lei 124/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The assembleia geral approves the
electoral regulation within 60 days of publication. -/
def electoralRegulationOk (approval : Date) : Prop := withinDays publication approval 60

/-- Source: Lei 124/2015 [decreto] art. 3 n.ºs 3 e 4 (vigor 1900-01-01). Electoral regulation and the
extraordinary elections concluded within 120 days of publication; current leaders stay until the
elected holders take office. -/
def transitionalElectionsOk (regulation elections : Date) : Prop :=
  withinDays publication regulation 120 ∧ withinDays publication elections 120

/-- Source: Lei 124/2015 [decreto] art. 3 n.ºs 2 e 4 (vigor 1900-01-01). Until elections the assembleia
geral holds the powers of the conselho geral; current leaders remain until the elected take office. -/
def transitionalPowers (electionsHeld electedTookOffice : Bool) : Bool × Bool :=
  (!electionsHeld, !electedTookOffice)

/-- Source: Lei 124/2015 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The regulations of the Estatuto are
approved within 180 days of entry into force. -/
def regulationsOk (approval : Date) : Prop := withinDays entryIntoForce approval 180

/-- The regulations deadline falls 210 days after publication, 90 days after the election deadline. -/
theorem regulations_deadline_from_publication :
    entryIntoForce.toDays + 180 = publication.toDays + 210 := by decide +kernel

/-- With the 15-day notice of art. 41 n.º 1, the transitional elections must be convened at the
latest 105 days after publication. -/
theorem transitional_convocation_latest (reg el conv : Date)
    (h : transitionalElectionsOk reg el) (hn : conv.toDays + 15 ≤ el.toDays) :
    conv.toDays ≤ publication.toDays + 105 := by
  unfold transitionalElectionsOk withinDays at h; omega

/-! ## Art. 10 — inscription -/

/-- Grounds of n.º 2. -/
inductive Route
  | ptLicenciatura     -- a)
  | ptMestrado         -- b)
  | foreignRecognised  -- c)
  | euQualification    -- d)
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 10 n.ºs 1-2 (vigor 2024-03-01). Right to effective inscription:
Portuguese degrees a)–b) directly; foreign degrees c) and EU/EEA qualifications d) only once
recognised (art. 11 / Lei 9/2009). -/
def entitled (r : Route) (recognised : Bool) : Bool :=
  match r with
  | .ptLicenciatura | .ptMestrado => true
  | .foreignRecognised | .euQualification => recognised

/-- Source: Lei 124/2015 [anexo2] art. 10 n.º 6 (vigor 2024-03-01). The admission may be conditioned on
language competence: always for c), d) and n.º 3 candidates; for a)–b) only if the candidate is
neither Portuguese nor a national of a Portuguese-speaking country. -/
def languageCheckMayApply (r : Route) (ptOrCplpNational : Bool) : Bool :=
  match r with
  | .foreignRecognised | .euQualification => true
  | .ptLicenciatura | .ptMestrado => !ptOrCplpNational

/-- Criminal situation concerning illegal practice of the profession (most recent ground). -/
inductive Criminal
  | none
  | pending (indiciaSufficient : Bool)     -- n.º 9 (judged by the conselho diretivo)
  | finalDecision (final : Date)           -- n.º 8: suspensão provisória or conviction, final date
  | cleared                                -- n.º 10: irrevocable archive or final acquittal
  deriving Repr

inductive Outcome
  | definitive | provisional | mayRefuse
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 10 n.ºs 8-10 e 12 (vigor 2024-03-01). Outcome of an inscription
request on `today`: refusal possible for 5 years after the final decision; afterwards a new request is
admitted unless new grounds arose after the first decision (then n.ºs 8–9 apply to them, here
`newGrounds` gives provisional admission); provisional while sufficient indicia are pending. -/
def admission (c : Criminal) (today : Date) (newGrounds : Bool) : Outcome :=
  match c with
  | .none => .definitive
  | .cleared => .definitive
  | .pending s => if s then .provisional else .definitive
  | .finalDecision f =>
      if today < addYears f 5 then .mayRefuse
      else if newGrounds then .provisional else .definitive

/-- Source: Lei 124/2015 [anexo2] art. 10 n.º 11 (vigor 2024-03-01). Only a definitive inscription gives a
cédula; a provisional one bars the post of clinical director. -/
def cedulaAndClinicalDirection (o : Outcome) : Bool × Bool :=
  match o with
  | .definitive => (true, true)
  | _ => (false, false)

/-- Five-year cliff: on the anniversary the conviction no longer allows refusal. -/
theorem refusal_cliff (f : Date) :
    admission (.finalDecision f) (addYears f 5) false = .definitive := by
  have h : ¬ (addYears f 5 < addYears f 5) := Nat.lt_irrefl _
  simp [admission, h]

theorem provisional_no_cedula :
    cedulaAndClinicalDirection (admission (.pending true) ⟨2025, 1, 1⟩ false) = (false, false) := by
  decide

/-! ## Art. 10-A — incapacity -/

/-- Organs named anywhere in art. 10-A or listed in art. 25 n.º 1. -/
inductive OrganRef
  | assembleiaGeral | conselhoGeral | bastonario | conselhoDiretivo | conselhoFiscal
  | conselhoDeontologico | conselhoSupervisao | provedor | colegioEspecialidade
  | conselhoSuperior | conselhoRegional
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 25 n.º 1 (vigor 2024-03-01). The closed list of organs of the OMD
(read from the DB; not part of this batch's citations). -/
def isOmdOrgan : OrganRef → Bool
  | .conselhoSuperior | .conselhoRegional => false
  | _ => true

/-- Source: Lei 124/2015 [anexo2] art. 10-A n.ºs 2 b) e 3 (vigor 2024-03-01). Expert commission of five:
two named by the conselho regional, two by the interested party (or his legal representative), one
by the conselho de supervisão. It can be constituted only if the nominating organs exist. -/
def expertCommissionConstitutable : Bool :=
  isOmdOrgan .conselhoRegional && isOmdOrgan .conselhoSupervisao

/-- Source: Lei 124/2015 [anexo2] art. 10-A n.º 2 b) (vigor 2024-03-01). Composition 2 + 2 + 1. -/
def expertCommissionSize : Nat := 2 + 2 + 1

/-- Source: Lei 124/2015 [anexo2] art. 10-A n.ºs 5-6 (vigor 2024-03-01). Incapacity is declared only by
two thirds of the votes of all members of the conselho superior; the interested party's refusal to
nominate experts does not prevent it (so it is not an input). -/
def incapacityDeclared (fav members : Nat) : Prop :=
  isOmdOrgan .conselhoSuperior = true ∧ Ordens.osaeTwoThirds fav members

/-- Source: Lei 124/2015 [anexo2] art. 10-A n.ºs 9-10 (vigor 2024-03-01). Re-inscription after total
impediment: requested at least three years after the decision, decided by the conselho regional, and
granted only on proof of dignified conduct and complete recovery. -/
def reinscriptionGranted (decision request : Date) (dignity recovered : Bool) : Prop :=
  addYears decision 3 ≤ request ∧ isOmdOrgan .conselhoRegional = true ∧
    dignity = true ∧ recovered = true

/-- Finding: art. 10-A n.ºs 5 and 7 name a «conselho superior», which is not an organ of the OMD.
Only the wrong name is claimed: that no incapacity can ever be declared is its literal result. -/
theorem incapacity_fails_with_named_organ (fav members : Nat) :
    ¬ incapacityDeclared fav members := by
  simp [incapacityDeclared, isOmdOrgan]

/-- Finding: art. 10-A n.º 9 names a «conselho regional», which is not an organ of the OMD. Only the
wrong name is claimed: that no re-inscription can ever be granted is its literal result. -/
theorem reinscription_fails_with_named_organ (d r : Date) (a b : Bool) :
    ¬ reinscriptionGranted d r a b := by
  simp [reinscriptionGranted, isOmdOrgan]

/-- Finding: art. 10-A n.º 2 b) has the same wrong name, «conselho regional». That the expert
commission can never be formed is not claimed: it is the literal result of the wrong name. -/
theorem expert_commission_fails_with_named_organ :
    expertCommissionConstitutable = false := by decide

/-! ## Art. 11 and 17 — establishment and foreign organisations -/

/-- Source: Lei 124/2015 [anexo2] art. 11 n.ºs 2-3 (vigor 2024-03-01). The organisation is identified in
the request; if the fact arises after the request, the organisation identifies itself within 60 days. -/
def organisationIdentifiedOk (request fact identification : Date) : Prop :=
  if fact ≤ request then identification ≤ request else withinDays fact identification 60

/-- Source: Lei 124/2015 [anexo2] art. 17 n.ºs 1-2 (vigor 2024-03-01). A permanent representation of an
EU/EEA society is equated to a society of dentists when the professionals (directly or through
qualifying organisations) hold the majority of the voting capital, or, if it has no share capital,
the majority of the voting rights. -/
def equatedToSociety (euEea : Bool) (hasCapital : Bool) (qualifyingCapital votingCapital : Nat)
    (proVotes votes : Nat) : Prop :=
  euEea = true ∧ (if hasCapital then 2 * qualifyingCapital > votingCapital else 2 * proVotes > votes)

/-! ## Art. 23 — unpaid quotas -/

/-- Source: Lei 124/2015 [anexo2] art. 23 n.º 2 (vigor 2024-03-01). Non-payment of the full quota for more
than six months, after prior notice, bars participation and services while it lasts. -/
def quotaImpediment (priorNotice : Bool) (unpaidSince today : Date) : Prop :=
  priorNotice = true ∧ Law.Prazos.addMonths unpaidSince 6 < today

/-- Unpaid since 10 January 2026: the impediment applies from 11 July on, when only six months are
complete, without any culpability test. The suspension of Lei 2/2013 art. 18 n.º 4
(`Ordens.lappQuotaSusp`) needs a culpable default of more than 12 months. -/
theorem impediment_before_suspension :
    ¬ quotaImpediment true ⟨2026, 1, 10⟩ ⟨2026, 7, 10⟩ ∧
    quotaImpediment true ⟨2026, 1, 10⟩ ⟨2026, 7, 11⟩ ∧
    ¬ Ordens.lappQuotaSusp true ⟨2026, 1, 10⟩ ⟨2026, 7, 11⟩ := by
  unfold quotaImpediment Ordens.lappQuotaSusp
  decide

/-! ## Art. 25-A — members of organs who are employees -/

inductive MemberKind | executive | nonExecutive
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 25-A n.ºs 1 b) e 2 (vigor 1900-01-01). Yearly allowance in
half-days: executive members 24 working days (usable in half days), non-executive members 24
justified absences (taken here as whole days, 2 half-days each). -/
def yearlyHalfDays : MemberKind → Nat
  | .executive => 2 * 24
  | .nonExecutive => 2 * 24

/-- Source: Lei 124/2015 [anexo2] art. 25-A n.ºs 1 b) e 2 (vigor 1900-01-01). Both count as effective
service; only the executive credit keeps the remuneration. -/
def paid : MemberKind → Bool
  | .executive => true
  | .nonExecutive => false

/-- Source: Lei 124/2015 [anexo2] art. 25-A n.ºs 3-4 (vigor 1900-01-01). The Order notifies the employer
at least five days ahead, or, for extraordinary meetings, as soon as they are convened. -/
def employerNoticeOk (extraordinary : Bool) (convened notice absence : Date) : Prop :=
  if extraordinary then notice.toDays ≤ convened.toDays + 1
  else notice.toDays + 5 ≤ absence.toDays

/-! ## Art. 26 — eligibility -/

inductive Office | bastonario | cddPresident | cddMember | supervisionMember | otherMember
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 26 n.ºs 2-4 (vigor 2024-03-01). Minimum years of practice. -/
def minYears : Office → Nat
  | .bastonario => 10 | .cddPresident => 10 | .cddMember => 5 | .supervisionMember => 10
  | .otherMember => 0

/-- Source: Lei 124/2015 [anexo2] art. 26 n.º 1 (vigor 2024-03-01). Eligible: active inscription, full
rights, never finally sanctioned above a warning, and the seniority of n.ºs 2–4. -/
def eligible (o : Office) (active fullRights worseThanWarning : Bool) (years : Nat) : Prop :=
  active = true ∧ fullRights = true ∧ worseThanWarning = false ∧ minYears o ≤ years

/-- Source: Lei 2/2013 [corpo] art. 16 n.º 2 (vigor 2023-04-27). Maximum seniority a statute may demand:
5 years for executive organs, 10 for president, bastonário, disciplinary and supervisory organs.
The CDD is the OMD's disciplinary organ; "other" offices are treated as executive (cap 5). -/
def lappSeniorityCap : Office → Nat
  | .bastonario => 10 | .cddPresident => 10 | .cddMember => 10 | .supervisionMember => 10
  | .otherMember => 5

/-- Source: Lei 2/2013 [corpo] art. 16 n.º 1 (vigor 2023-04-27). Any member with inscription in force and
full rights may be elected (subject only to 16 n.º 2 seniority and 16 n.º 4). -/
def lappEligible (o : Office) (inForce fullRights : Bool) (years : Nat) (seniorityAllowed : Nat) :
    Prop :=
  inForce = true ∧ fullRights = true ∧ min seniorityAllowed (lappSeniorityCap o) ≤ years

theorem omd_seniority_within_lapp (o : Office) : minYears o ≤ lappSeniorityCap o := by
  cases o <;> decide

/-- Finding that depends on the reading: a member once suspended (sanction served, full rights
restored) is eligible under Lei 2/2013 art. 16 and ineligible for good under OMD art. 26 n.º 1. It
is a defect only if art. 16 is a complete list of the conditions. -/
theorem past_suspension_bars_election :
    lappEligible .otherMember true true 20 (minYears .otherMember) ∧
      ¬ eligible .otherMember true true true 20 := by
  simp [lappEligible, eligible, minYears, lappSeniorityCap]

/-! ## Art. 27 and 40 — mandates -/

/-- Source: Lei 124/2015 [anexo2] art. 27 n.ºs 2-3 (vigor 2024-03-01). Four-year mandates; no third
consecutive mandate in the same organ. A run of consecutive mandates (months) is lawful iff it has at
most two mandates and each is the statutory length. -/
def omdRunOk (run : List Nat) : Prop := run.length ≤ 2 ∧ ∀ d ∈ run, d = 48

/-- Source: Lei 124/2015 [anexo2] art. 40 n.ºs 6-7 (vigor 2024-03-01). A mandate resulting from
anticipated elections is the 4-year mandate shortened or prolonged by at most six months, to align
with the next ordinary elections. -/
def anticipatedMandateOk (months : Nat) : Prop := 42 ≤ months ∧ months ≤ 54

/-- Source: Lei 2/2013 [corpo] art. 15 n.º 5 (vigor 2023-04-27). Mandates not above four years, renewable
only once (`Ordens.lappMandateOk`). -/
def lappMandateCap : Nat := 48

/-- Finding that depends on the reading: if the base of art. 40 n.º 6 is the 4-year mandate, a
mandate of 54 months is allowed and exceeds the 4-year cap of Lei 2/2013 art. 15 n.º 5. If the base
is what was left of the interrupted mandate, there is no defect. -/
theorem anticipated_mandate_exceeds_lapp :
    anticipatedMandateOk 54 ∧ ¬ 54 ≤ lappMandateCap ∧ ¬ Ordens.lappMandateOk [54] := by
  refine ⟨by unfold anticipatedMandateOk; decide, by decide, ?_⟩
  intro h; have := h.2 54 (by simp); omega

/-- Finding that depends on the same reading: a prolonged anticipated mandate followed by one
ordinary re-election gives 102 consecutive months, above the 96 months of two 4-year mandates. -/
theorem two_mandates_exceed_lapp :
    anticipatedMandateOk 54 ∧ 54 + 48 > 2 * lappMandateCap := by
  unfold anticipatedMandateOk lappMandateCap; decide

/-- Source: Lei 124/2015 [anexo2] art. 40 n.ºs 2-3 e 5 (vigor 2024-03-01). Who may convene an
extraordinary assembleia geral: for anticipated elections, the bastonário by reasoned decision or on
request of ≥ 10 % of members in force; otherwise the bastonário on request of the conselho diretivo,
of ≥ 3/4 of the conselho geral, or of ≥ 5 % of members in force. -/
def extraordinaryAGConvenable (anticipatedElections : Bool) (bastonarioDecision cdRequest : Bool)
    (cgRequesters cgMembers memberRequesters membersInForce : Nat) : Prop :=
  if anticipatedElections then
    bastonarioDecision = true ∨ 10 * memberRequesters ≥ membersInForce
  else
    cdRequest = true ∨ 4 * cgRequesters ≥ 3 * cgMembers ∨ 100 * memberRequesters ≥ 5 * membersInForce

/-- A 7 % members' request convenes an ordinary extraordinary assembly but not one for anticipated
elections. -/
theorem five_percent_not_for_elections :
    extraordinaryAGConvenable false false false 0 40 7 100 ∧
      ¬ extraordinaryAGConvenable true false false 0 40 7 100 := by
  unfold extraordinaryAGConvenable; decide

/-! ## Art. 28 — lists -/

/-- Source: Lei 124/2015 [anexo2] art. 28 n.ºs 2-4 (vigor 2024-03-01) with art. 57 n.º 5. A list for an
organ: suplentes at most 50 % of effective candidates (conselho diretivo: exactly eight), gender rule
40 % unless the less represented sex is under 20 % of the electorate, ≥ 150 subscribers, filed by
1 May of the election year unless the election is extraordinary. -/
def listOk (isCD : Bool) (effective suplentes women : Nat) (minorityInElectorate electorate : Nat)
    (subscribers : Nat) (extraordinary : Bool) (filed : Date) (electionYear : Nat) : Prop :=
  (if isCD then suplentes = 8 else 2 * suplentes ≤ effective) ∧
  (100 * minorityInElectorate < 20 * electorate ∨ Ordens.genderOk effective women) ∧
  subscribers ≥ 150 ∧
  (extraordinary = true ∨ filed ≤ ⟨electionYear, 5, 1⟩)

/-! ## Art. 33, 34, 36 — loss of office, substitution, vacancy -/

/-- Source: Lei 124/2015 [anexo2] art. 33 n.ºs 2 e 4 (vigor 2024-03-01). Loss of office for unjustified
failure to perform or lapse of inscription, decided by two thirds of the votes of the members of the
organ (conselho diretivo for the bastonário). -/
def lossOfOffice (unjustifiedAbsence inscriptionLapsed : Bool) (fav members : Nat) : Prop :=
  (unjustifiedAbsence = true ∨ inscriptionLapsed = true) ∧ Ordens.osaeTwoThirds fav members

inductive Event | suspension | lossRenunciationDeath
  deriving DecidableEq, Repr

inductive Interim | vicePresidentUntilSuspensionEnds | vicePresidentUntilElections
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 34 n.ºs 1-2 (vigor 2024-03-01). The vice-president of the conselho
diretivo replaces the bastonário: until the suspension ends, or until anticipated elections. -/
def bastonarioInterim : Event → Interim
  | .suspension => .vicePresidentUntilSuspensionEnds
  | .lossRenunciationDeath => .vicePresidentUntilElections

/-- Source: Lei 124/2015 [anexo2] art. 34 n.º 3 (vigor 2024-03-01). In case of loss, renunciation or
death, general anticipated elections for all organs are convened within 60 days. -/
def anticipatedElectionsConvenedOk (event convocation : Date) : Prop :=
  withinDays event convocation 60

/-- Source: Lei 124/2015 [anexo2] art. 36 n.º 1 (vigor 2024-03-01). A collegial organ is vacant when a
majority of its voting members are simultaneously out (renunciation, loss, suspension, lapse, death). -/
def vacant (votingMembers out : Nat) : Prop := 2 * out > votingMembers

inductive VacancyRemedy | coopt | electOrgan | generalElection
  deriving DecidableEq, Repr

/-- Source: Lei 124/2015 [anexo2] art. 36 n.ºs 2, 5-7 (vigor 2024-03-01). Remedy: co-optation among the
remaining effective and substitute members (until the end of the term); otherwise election of the organ
within 60 days; if conselho diretivo and conselho geral are both vacant, general election within 60 days. -/
def vacancyRemedy (cdAndCgVacant cooptPossible : Bool) : VacancyRemedy :=
  if cdAndCgVacant then .generalElection else if cooptPossible then .coopt else .electOrgan

/-- Source: Lei 124/2015 [anexo2] art. 57 n.ºs 1-4 (vigor 1900-01-01). The conselho diretivo: the
bastonário as president, six vogais and five regional representatives, all voting. -/
def cdVoting : Nat := 1 + 6 + 5

/-- The conselho diretivo becomes vacant exactly when 7 of its 12 voting members are out. -/
theorem cd_vacant_iff (out : Nat) : vacant cdVoting out ↔ 7 ≤ out := by
  unfold vacant cdVoting; omega

/-! ## Art. 41, 42, 46 — assembleia geral -/

/-- Source: Lei 124/2015 [anexo2] art. 41 n.º 1 (vigor 2024-03-01). Notice to all active members at least
15 days before the assembly. -/
def agNoticeOk (sent meeting : Date) : Prop := sent.toDays + 15 ≤ meeting.toDays

/-- Source: Lei 124/2015 [anexo2] art. 42 (vigor 1900-01-01). A resolution of the assembleia geral is
valid if convened according to art. 41, within its competence, and carried by simple majority (unless
another majority is required). -/
def agResolutionValid (noticeOk competent : Bool) (fav against : Nat) : Prop :=
  noticeOk = true ∧ competent = true ∧ fav > against

/-- Source: Lei 124/2015 [anexo2] art. 46 n.ºs 1-2 (vigor 1900-01-01). Quorum: one third (of active
members; of members in force for elections); one hour later 1 % of members in force, or any
attendance for an electoral assembly. -/
def agQuorum (electoral secondCall : Bool) (active inForce present : Nat) : Prop :=
  if electoral then 3 * present ≥ inForce ∨ secondCall = true
  else 3 * present ≥ active ∨ (secondCall = true ∧ 100 * present ≥ inForce)

theorem electoral_second_call_laxer :
    agQuorum true true 5000 5000 1 ∧ ¬ agQuorum false true 5000 5000 1 := by
  unfold agQuorum; decide

/-! ## Art. 49, 50, 51, 52 — conselho geral -/

/-- Source: Lei 124/2015 [anexo2] art. 49 n.ºs 1-2 (vigor 2024-03-01). Quorum: majority of the legal
number of members present (no proxies), or 20 % one hour later. -/
def cgQuorum (legal present : Nat) (secondCall : Bool) : Prop :=
  2 * present > legal ∨ (secondCall = true ∧ 5 * present ≥ legal)

/-- Source: Lei 124/2015 [anexo2] art. 49 n.ºs 3, 6-7 (vigor 2024-03-01). Meetings convened on proposal
of the bastonário, at the request of ≥ 20 % of effective members or by the mesa; at least two
ordinary meetings a year; simple majority of those present. -/
def cgMeetingConvenable (bastonarioProposal mesa : Bool) (requesters members : Nat) : Prop :=
  bastonarioProposal = true ∨ mesa = true ∨ 5 * requesters ≥ members

/-- Source: Lei 124/2015 [anexo2] art. 49 n.ºs 6-7 (vigor 2024-03-01). Yearly ordinary meetings ≥ 2;
simple majority of members present. -/
def cgYearOk (ordinaryMeetings : Nat) : Prop := ordinaryMeetings ≥ 2

/-- Source: Lei 124/2015 [anexo2] art. 50 n.º 3 a) (vigor 2024-03-01). Amendments to the Estatuto need two
thirds of the votes. -/
def statuteAmendmentApproved (fav votes : Nat) : Prop := Ordens.oaTwoThirds fav votes

/-- Source: Lei 124/2015 [anexo2] art. 51 n.ºs 1 e 3 (vigor 2024-03-01). Dissolution proposals always go
to referendum (after a conformity check by the conselho de supervisão) and may come from the
bastonário, ≥ 25 % of active members, or a conselho geral deliberation by 3/4 of its members' votes. -/
def dissolutionInitiativeOk (bastonario : Bool) (requesters active cgFav cgMembers : Nat) : Prop :=
  bastonario = true ∨ 4 * requesters ≥ active ∨ 4 * cgFav ≥ 3 * cgMembers

/-- Source: Lei 124/2015 [anexo2] art. 51 n.º 4 (vigor 2024-03-01). A non-mandatory referendum may be
granted only at the request of the bastonário or conselho diretivo, of ≥ 3/4 of the conselho geral, or
of ≥ 10 % of members in force. -/
def optionalReferendumOk (bastonarioOrCD : Bool) (cgRequesters cgMembers requesters inForce : Nat) :
    Prop :=
  bastonarioOrCD = true ∨ 4 * cgRequesters ≥ 3 * cgMembers ∨ 10 * requesters ≥ inForce

/-- Source: Lei 124/2015 [anexo2] art. 51 n.º 8 (vigor 2024-03-01). Binding referendum: participation
above 50 % of members in force, or more than 66 % yes and participation above 40 %. -/
def omdBinding (members voters yes : Nat) : Prop :=
  2 * voters > members ∨ (100 * yes > 66 * voters ∧ 100 * voters > 40 * members)

/-- Source: Lei 2/2013 [corpo] art. 21 n.º 5 (vigor 2023-04-27). The framework binding rule, as encoded in
`Ordens.binding`. -/
theorem omd_binding_eq_lapp (m v y : Nat) : omdBinding m v y ↔ Ordens.binding m v y := Iff.rfl

/-- Source: Lei 124/2015 [anexo2] art. 52 n.ºs 1-2 (vigor 2024-03-01). The budget meeting is held in
December of the year before the financial year; the accounts meeting in March of the year after
(unless adapted under n.º 3). -/
def budgetMeetingOk (fy : Nat) (meeting : Date) (adapted : Bool) : Prop :=
  adapted = true ∨ (meeting.y + 1 = fy ∧ meeting.m = 12)

/-- Source: Lei 124/2015 [anexo2] art. 52 n.º 2 (vigor 2024-03-01). Accounts meeting in March of the year
after the financial year (unless adapted under n.º 3). -/
def accountsMeetingOk (fy : Nat) (meeting : Date) (adapted : Bool) : Prop :=
  adapted = true ∨ (meeting.y = fy + 1 ∧ meeting.m = 3)

/-- Source: Lei 124/2015 [anexo2] art. 52 n.ºs 5 e 8 (vigor 2024-03-01). Documents and notice sent at least
10 days before the meeting; budget / accounts made available to members within 10 days of approval. -/
def budgetProcedureOk (sent meeting approval published : Date) : Prop :=
  sent.toDays + 10 ≤ meeting.toDays ∧ withinDays approval published 10

/-! ## Art. 57 — conselho diretivo -/

/-- Source: Lei 124/2015 [anexo2] art. 57 n.ºs 5-6 e 8 (vigor 1900-01-01). Each list has eight suplentes,
five of them regional; a member's suspension is accepted only for at least six months; at the first
session of each year a vice-president, two secretaries and a treasurer are appointed. -/
structure CDList where
  suplentes : Nat
  regionalSuplentes : Nat

def cdListOk (l : CDList) : Prop := l.suplentes = 8 ∧ l.regionalSuplentes = 5

/-- Source: Lei 124/2015 [anexo2] art. 57 n.º 6 (vigor 1900-01-01). A suspension of a member of the
conselho diretivo is accepted only for at least six months. -/
def cdSuspensionAcceptable (months : Nat) : Prop := months ≥ 6

/-- Eight suplentes for twelve effective members break the 50 % rule of art. 28 n.º 2, hence its
express exception. -/
theorem cd_suplentes_need_exception : ¬ 2 * 8 ≤ cdVoting := by decide

/-- The gender rule is satisfiable for the 12 effective members of the conselho diretivo. -/
theorem cd_gender_feasible : Ordens.genderOk cdVoting 5 := by
  unfold Ordens.genderOk cdVoting; decide

end Law.Acts.Lei_124_2015.P015
