import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei n.º 157/2015 (Estatuto da Ordem dos Engenheiros Técnicos), batch 015

## Articles formalized
* `[decreto]` art. 5 (180-day deadline for the regulations; term limits count only organs elected after entry
  into force; sitting organs finish their mandate), art. 7 (entry into force 120 days after publication on
  2015-09-17, the date in the DRE header).
* `[anexo]` art. 7 n.ºs 2–4 (identify the professional organisation; 60-day deadline for a later fact; the
  exceptional transitory title for third-country engineers), art. 27-A (first-year accompaniment by a member with
  ≥ 5 years; the n.º 6 exemption), art. 29 (loss and suspension of membership), art. 30 (sénior 15 years,
  especialista 10 years + curricular analysis), art. 31 n.ºs 2, 3, 5–7 (4-year mandates, two consecutive at most,
  5 years for bastonário, incompatibilities), art. 32 n.º 3 (extraordinary AGN: CDN, AR or 300 members),
  art. 34 (45 voting members; ordinary meetings by 15 April / 15 December; one third for an extraordinary
  meeting), art. 36-A (supervisory council 2/2/1, co-optation by absolute majority, chair among non-members),
  art. 43 (31 March / 30 November deadlines; extraordinary meeting on 5 % or 100 members), art. 44 (five-member
  conselho diretivo de secção; report to the conselho fiscal ≥ 30 days before the session), art. 48 (congress),
  art. 52 (60-day convocation), art. 53 (cadernos 45 days before; 15-day complaint; 4-day decision), art. 55
  (ballots 10 working days before), art. 57 (mesas constituted 5 days before), art. 58 (final count in 7 days),
  art. 59 (3 days / 2 working days / 8 working days / 8 days), art. 64 (60 days, 100 subscribers, 40 % / 20 %
  gender rule), art. 65 (last quarter; early elections within 3 months unless < 1 year left; 2/3 dissolution),
  art. 66 (5 days / 3 working days / 24 hours), art. 69 n.º 3 (3 % proposals unalterable), art. 70 (binding
  referendum; dissolution by 2/3 of the cadernos).

## Modelling choices and readings
* Electoral and procedural periods use `Nat` day numbers (e.g. `Date.toDays`); a period of `n` days after `e` is
  met on a day `≤ e + n`, "com a antecedência de n dias" before `E` on a day `≤ E - n` (i.e. `d + n ≤ E`).
  Periods in working days ("dias úteis") are taken as already-counted working-day numbers, since the calendar of
  holidays is outside the text. 24 hours is taken as one day. Durations of membership/experience are years (ℕ).
* Judgment facts ("manifesto conflito de interesses", "culposo", curricular analysis, "casos excecionais") are
  `Bool` inputs.
* Art. 43 n.º 5 «número mínimo de 5 % ou de 100 membros» is read as: either threshold suffices.
* Art. 34 n.º 4 «um terço dos seus membros» counts all members (the base is a parameter, so the 45 voting
  members or the larger body including the ex officio members can be plugged in).
* Art. 27-A n.º 6 «o membro efetivo» is read as the newly inscribed member (the one who would be accompanied).
* Art. 48 «com frequência não inferior a dois anos» is read as "at least once every two years" (gap ≤ 24
  months); the literal wording (gap ≥ 24 months) is `congressGapLiteral`, and `congress_readings_meet_only_at_24`
  shows the two readings share only the 24-month gap. Recorded as a note: the intended sense is clear.
* Reused from `Law.Profissoes.Ordens` (all Lei 2/2013 provisions cited there were re-read in this session):
  `lappMandateOk` (Lei 2/2013 art. 15 n.º 5), `genderOk` / `gender_feasible_iff` (art. 15 n.º 13),
  `splitOk` (art. 15-A n.º 3), `binding` (art. 21 n.º 5).

## FINDINGS
* `convocation_candidacy_window_zero`, `min_notice_forces_same_day`: depends on the reading. Art. 52
  requires the convocation of elections «com a antecedência mínima de 60 dias», and art. 64 n.º 2
  requires candidacies (each with 100 subscribers, n.º 3, and acceptance statements and programmes,
  n.º 1) «com a antecedência de 60 dias em relação à data designada para as eleições». The time
  between the two equals (notice − 60) days.
  - A convocation at the legal minimum is enough, and candidacies open with it: a list can then only
    be lodged on the very day the convocation is published.
  - The 60 days of art. 52 are only a minimum: whoever convenes has to leave time for the
    candidacies, which the three months of art. 65 n.º 2 allow for early elections too, and no rule
    bars a list lodged before the convocation. No defect. No theorem encodes this reading.

## Notes (not findings)
* `mesa_lists_need_exception`: the mesas of the AGN (art. 32 n.º 2), of the AR (art. 34 n.º 2) and of the
  section assemblies (art. 43 n.º 3) have three members elected "em lista"; a list of three can never meet the
  40 % rule of art. 64 n.º 6 (one of three is 33 %). Compliance needs either suplentes counted in the list
  (art. 64 n.º 1 mentions them) or the 20 % electorate exception, so it is recorded as a note.
* `dissolution_imp_binding_same_base`, `dissolution_not_binding_small_cadernos`: art. 70 n.º 2 counts 2/3 of the
  members in the cadernos (efetivos in full rights), n.º 1 counts "membros da Ordem". With equal bases n.º 2
  implies n.º 1; with cadernos much smaller than the membership it does not.
* Art. 43 n.º 4 provides one ordinary meeting a year but n.º 2 e)–f) need two dated deliberations (31 March,
  30 November); the second can be held as an extraordinary meeting on the CD's initiative (n.º 5).
* Art. 29 n.º 2 b) reproduces the Lei 2/2013 art. 18 n.º 4 condition (culpable, > 12 months,
  `art29_quota_matches_lapp18`) but not the n.º 5 extinction on voluntary payment, which applies directly.
* `regs_deadline_after_eif`: the 180-day regulation deadline of decreto art. 5 n.º 1 falls 60 days after entry
  into force.

## Left out
Competences lists (arts. 32 n.ºs 4–6, 34 n.º 3, 36-A n.º 7, 43 n.º 2 a)–d), g)–h), 44 n.º 2 a)–d),
f)–m)), the content of the accompaniment (27-A n.ºs 2–5), art. 7 n.º 1 (pure reference to
Lei 9/2009).
-/

namespace Law.Acts.Lei_157_2015.P015

open Law
open Law.Profissoes.Ordens

/-! ## 1. Transitional provisions and entry into force (`[decreto]`) -/

/-- Publication date (DR n.º 182/2015, Série I de 2015-09-17), as given in the DRE header. -/
def publication : Date := ⟨2015, 9, 17⟩

/-- Source: Lei 157/2015 [decreto] art. 7 (vigor 1900-01-01). Entry into force 120 days after publication. -/
def entryIntoForce : Date := publication.addDays 120

/-- Source: Lei 157/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Regulations approved within 180 days of
publication. -/
def regulationsDeadline : Date := publication.addDays 180

/-- Source: Lei 157/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Approval on `d` is on time. -/
def regulationsOnTime (d : Date) : Prop := d.toDays ≤ regulationsDeadline.toDays

theorem entryIntoForce_eq : entryIntoForce = ⟨2016, 1, 15⟩ := by decide +kernel
theorem regulationsDeadline_eq : regulationsDeadline = ⟨2016, 3, 15⟩ := by decide +kernel

/-- The regulation deadline falls 60 days after entry into force. -/
theorem regs_deadline_after_eif : regulationsDeadline.toDays = entryIntoForce.toDays + 60 := by decide +kernel

/-- Source: Lei 157/2015 [decreto] art. 5 n.ºs 2–3 (vigor 1900-01-01). Only mandates of organs elected after
entry into force count for the term limit (two consecutive mandates, anexo art. 31 n.º 3); sitting organs keep
their mandate to its end. `elections` are the day numbers of the consecutive elections of the holder. -/
def countedMandates (elections : List Nat) : Nat :=
  (elections.filter (fun e => decide (entryIntoForce.toDays < e))).length

/-- Source: Lei 157/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01) with [anexo] art. 31 n.º 3 (vigor
2024-03-01). May the holder be (re-)elected for a further consecutive mandate? -/
def mayRunAgain (elections : List Nat) : Prop := countedMandates elections < 2

/-- Mandates obtained before entry into force are never counted: any number of them, followed by one new
election, still leaves room for another. -/
theorem pre_eif_mandates_free (old : List Nat) (h : ∀ e ∈ old, e ≤ entryIntoForce.toDays) (e : Nat)
    (he : entryIntoForce.toDays < e) : mayRunAgain (old ++ [e]) := by
  unfold mayRunAgain countedMandates
  rw [List.filter_append, List.filter_eq_nil_iff.mpr (by intro x hx; simp; exact h x hx)]
  simp [he]

/-! ## 2. Establishment and membership (`[anexo]` arts. 7, 27-A, 29, 30) -/

/-- Source: Lei 157/2015 [anexo] art. 7 n.º 3 (vigor 2024-03-01). A fact (organisation to identify) arising
after the recognition request must be communicated within 60 days. Day numbers. -/
def orgIdentifiedOnTime (fact comm : Nat) : Prop := fact ≤ comm ∧ comm ≤ fact + 60

/-- Source: Lei 157/2015 [anexo] art. 7 n.º 2 (vigor 2024-03-01). The organisation must be identified in the
request itself when the applicant works within a professional organisation in the home State. -/
def mustIdentifyInRequest (worksInOrg factBeforeRequest : Bool) : Bool := worksInOrg && factBeforeRequest

/-- Source: Lei 157/2015 [anexo] art. 7 n.º 4 (vigor 2024-03-01). Exceptional transitory title for an engineer
trained in a third State: exceptional case, ministerial despacho, recognition by an EU Member State, Order heard. -/
def transitoryTitleAllowed (exceptional despacho thirdState recognisedByEU orderHeard : Bool) : Bool :=
  exceptional && despacho && thirdState && recognisedByEU && orderHeard

/-- Source: Lei 157/2015 [anexo] art. 27-A n.º 1 (vigor 2024-03-01). Tutor: effective member with at least five
years of engineering experience. -/
def tutorEligible (efetivo : Bool) (years : Nat) : Prop := efetivo = true ∧ 5 ≤ years

/-- Source: Lei 157/2015 [anexo] art. 27-A n.ºs 1 and 6 (vigor 2024-03-01). Accompaniment is required in the
first year (`monthsSince < 12`) unless the member has five years of proven engineering experience. -/
def accompanimentRequired (monthsSince yearsExperience : Nat) : Prop :=
  monthsSince < 12 ∧ yearsExperience < 5

/-- The n.º 6 exemption threshold is exactly the n.º 1 tutor threshold: a new effective member is exempt iff
they could themselves act as a tutor. -/
theorem exempt_iff_could_tutor (m y : Nat) (hm : m < 12) :
    ¬ accompanimentRequired m y ↔ tutorEligible true y := by
  unfold accompanimentRequired tutorEligible; simp; omega

/-- Grounds of art. 29. -/
inductive Ground
  | requestsCancellation | expelled
  | requestsSuspension | quotaArrears (months : Nat) (culpable : Bool)
  | disciplinarySuspension | preventiveSuspension

inductive Status | loses | suspended | unaffected
  deriving DecidableEq, Repr

/-- Source: Lei 157/2015 [anexo] art. 29 n.ºs 1–2 (vigor 2024-03-01). Loss (cancellation, expulsion) and
suspension (request, culpable arrears for more than 12 months, disciplinary suspension, preventive
suspension). -/
def status : Ground → Status
  | .requestsCancellation => .loses
  | .expelled => .loses
  | .requestsSuspension => .suspended
  | .quotaArrears m c => if 12 < m ∧ c = true then .suspended else .unaffected
  | .disciplinarySuspension => .suspended
  | .preventiveSuspension => .suspended

/-- Source: Lei 2/2013 [corpo] art. 18 n.º 4 (vigor 2023-04-27). Suspension for unpaid fees only if culpable and
longer than 12 months. -/
def lapp18Allows (months : Nat) (culpable : Bool) : Prop := culpable = true ∧ 12 < months

theorem art29_quota_matches_lapp18 (m : Nat) (c : Bool) :
    status (.quotaArrears m c) = .suspended ↔ lapp18Allows m c := by
  unfold status lapp18Allows
  cases c <;> by_cases h : 12 < m <;> simp [h]

/-- Source: Lei 157/2015 [anexo] art. 30 n.º 2 (vigor 2024-03-01). Sénior: 15 years of engineering experience. -/
def senior (years : Nat) : Prop := 15 ≤ years

/-- Source: Lei 157/2015 [anexo] art. 30 n.º 3 (vigor 2024-03-01). Especialista: 10 years of relevant
experience and a favourable curricular analysis by the conselho da profissão. -/
def especialista (relevantYears : Nat) (curricularOk : Bool) : Prop := 10 ≤ relevantYears ∧ curricularOk = true

/-- From 10 to 14 years a member can be especialista but not yet sénior. -/
theorem especialista_before_senior (y : Nat) (h1 : 10 ≤ y) (h2 : y < 15) :
    especialista y true ∧ ¬ senior y := by
  unfold especialista senior; simp; omega

/-! ## 3. Organs (`[anexo]` arts. 31, 32, 34, 36-A, 43, 44) -/

/-- Source: Lei 157/2015 [anexo] art. 31 n.ºs 2–3 (vigor 2024-03-01). Mandates of 4 years (48 months);
re-election allowed but no more than two consecutive mandates. `c` = durations of consecutive mandates. -/
def mandateOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Compliance with Lei 2/2013 art. 15 n.º 5 ("quatro anos, renováveis apenas por uma vez"). -/
theorem mandate_complies_lapp (c : List Nat) : mandateOk c ↔ lappMandateOk c := Iff.rfl

/-- Source: Lei 157/2015 [anexo] art. 31 n.º 5 (vigor 2024-03-01). Bastonário: effective member with at least
five years of inscription. -/
def bastonarioEligible (efetivo : Bool) (yearsInscribed : Nat) : Prop := efetivo = true ∧ 5 ≤ yearsInscribed

inductive Fn | executive | disciplinary | fiscal | supervision
  deriving DecidableEq, Repr

/-- Source: Lei 157/2015 [anexo] art. 31 n.º 6 (vigor 2024-03-01). Executive, disciplinary, fiscal and
supervisory functions are mutually incompatible: a person may hold functions of one kind only. -/
def functionsOk (fs : List Fn) : Prop := ∀ a ∈ fs, ∀ b ∈ fs, a = b

/-- Source: Lei 157/2015 [anexo] art. 31 n.º 7 (vigor 2024-03-01). Holding office is incompatible with public
service management posts, a manifest conflict of interest (e.g. organs of sector unions or employers'
associations), and senior management posts in engineering higher-education institutions. -/
def officeCompatible (publicManager manifestConflict sectorAssocOrgan higherEdManager : Bool) : Bool :=
  !(publicManager || manifestConflict || sectorAssocOrgan || higherEdManager)

/-- Source: Lei 157/2015 [anexo] art. 32 n.º 3 (vigor 2024-03-01). Extraordinary AGN when requested by the CDN,
the AR or at least 300 effective members, with a proposed agenda. -/
def agnExtraordinary (byCDN byAR : Bool) (members : Nat) (agendaAttached : Bool) : Prop :=
  (byCDN = true ∨ byAR = true ∨ 300 ≤ members) ∧ agendaAttached = true

/-- Source: Lei 157/2015 [anexo] art. 34 n.º 1 a) (vigor 2024-03-01). Voting members of the AR. -/
def arVotingMembers : Nat := 45

/-- Source: Lei 157/2015 [anexo] art. 34 n.º 4 (vigor 2024-03-01). Extraordinary meeting at the request of one
third of the members (or by the president's own decision). -/
def arExtraordinary (presidentDecides : Bool) (members requesters : Nat) : Prop :=
  presidentDecides = true ∨ members ≤ 3 * requesters

/-- With the 45 voting members as base, 15 requesters suffice and 14 do not. -/
theorem ar_extraordinary_15 :
    arExtraordinary false arVotingMembers 15 ∧ ¬ arExtraordinary false arVotingMembers 14 := by
  unfold arExtraordinary arVotingMembers; decide

/-- Source: Lei 157/2015 [anexo] art. 34 n.º 4 (vigor 2024-03-01). Ordinary meetings: accounts (n.º 3 b)) by 15
April, plan and budget (n.º 3 c)) by 15 December of each year. Dates as (month, day). -/
def arAccountsDeadline : Nat × Nat := (4, 15)
def arBudgetDeadline : Nat × Nat := (12, 15)

/-- Source: Lei 157/2015 [anexo] art. 43 n.º 2 e)–f) (vigor 2024-03-01). Section accounts by 31 March, section
plan and budget by 30 November. -/
def sectionAccountsDeadline : Nat × Nat := (3, 31)
def sectionBudgetDeadline : Nat × Nat := (11, 30)

/-- Each section deadline (art. 43) precedes the corresponding national one (art. 34) in the same year. -/
theorem section_before_national (y : Nat) :
    (Date.mk y 3 31).toDays + 15 = (Date.mk y 4 15).toDays ∧
    (Date.mk y 11 30).toDays + 15 = (Date.mk y 12 15).toDays := by
  simp [Date.toDays]

/-- Source: Lei 157/2015 [anexo] art. 36-A n.º 2 (vigor 2024-03-01). Supervisory council: two members inscribed,
two from higher education (not inscribed), one co-opted personality (not inscribed). -/
def supInscribed : Nat := 2
def supAcademic : Nat := 2
def supCoopted : Nat := 1

/-- The 2/2/1 composition is the exact 40/40/20 split of Lei 2/2013 art. 15-A n.º 3 (odd size 5). -/
theorem supervision_complies_lapp :
    splitOk (supInscribed + supAcademic + supCoopted) supInscribed supAcademic supCoopted := by
  unfold splitOk supInscribed supAcademic supCoopted; decide

/-- Source: Lei 157/2015 [anexo] art. 36-A n.º 2 c) (vigor 2024-03-01). Co-optation by absolute majority of the
four other members. -/
def cooptationPasses (votesFor : Nat) : Prop := 2 * votesFor > supInscribed + supAcademic

theorem cooptation_needs_three (v : Nat) : cooptationPasses v ↔ 3 ≤ v := by
  unfold cooptationPasses supInscribed supAcademic; omega

/-- Source: Lei 157/2015 [anexo] art. 36-A n.º 5 (vigor 2024-03-01). The president is chosen among the members
not inscribed in the Order. -/
def presidentEligible (inscribed : Bool) : Bool := !inscribed

/-- Source: Lei 157/2015 [anexo] art. 43 n.º 5 (vigor 2024-03-01). Extraordinary section assembly on the CD's
initiative or on request of at least 5 % or 100 effective members of the section. -/
def sectionExtraordinary (byCD : Bool) (members requesters : Nat) : Prop :=
  byCD = true ∨ 5 * members ≤ 100 * requesters ∨ 100 ≤ requesters

/-- Above 2 000 members the 100-member threshold is the operative (lower) one. -/
theorem section_100_operative (m r : Nat) (hm : 2000 < m) :
    sectionExtraordinary false m r ↔ 100 ≤ r := by
  unfold sectionExtraordinary; simp; omega

/-- Source: Lei 157/2015 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Conselho diretivo de secção: presidente,
vice-presidente, secretário, tesoureiro, vogal. -/
def cdSectionSize : Nat := 5

/-- Source: Lei 157/2015 [anexo] art. 44 n.º 2 e) (vigor 1900-01-01). The accounts must reach the conselho fiscal
at least 30 days before the ordinary session of the section assembly. Day numbers. -/
def reportOnTime (delivery session : Nat) : Prop := delivery + 30 ≤ session

/-- Combined with art. 43 n.º 2 e) (approval by 31 March), the report reaches the conselho fiscal at least 30
days before 31 March. -/
theorem report_latest (y d s : Nat) (hs : s ≤ (Date.mk y 3 31).toDays) (h : reportOnTime d s) :
    d + 30 ≤ (Date.mk y 3 31).toDays := by
  unfold reportOnTime at h; omega

/-! ## 4. Congress (`[anexo]` art. 48) -/

/-- Source: Lei 157/2015 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Intended reading: a congress at least every
two years (gap between congresses ≤ 24 months). -/
def congressGapOk (months : Nat) : Prop := months ≤ 24

/-- Literal reading of «frequência não inferior a dois anos»: gap ≥ 24 months. -/
def congressGapLiteral (months : Nat) : Prop := 24 ≤ months

theorem congress_readings_meet_only_at_24 (m : Nat) :
    (congressGapOk m ∧ congressGapLiteral m) ↔ m = 24 := by
  unfold congressGapOk congressGapLiteral; omega

/-- Source: Lei 157/2015 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Successive congresses alternate between the
regional sections: no section hosts two congresses in a row. -/
def alternates : List Nat → Prop
  | a :: b :: rest => a ≠ b ∧ alternates (b :: rest)
  | _ => True

/-! ## 5. Elections (`[anexo]` arts. 52–66) — day numbers, `E` = election day -/

/-- Source: Lei 157/2015 [anexo] art. 52 (vigor 1900-01-01). Convocation published at least 60 days before. -/
def convocationOk (conv E : Nat) : Prop := conv + 60 ≤ E

/-- Source: Lei 157/2015 [anexo] art. 64 n.º 2 (vigor 2024-03-01). Candidacies lodged at least 60 days before. -/
def candidacyOnTime (s E : Nat) : Prop := s + 60 ≤ E

/-- Days available between the convocation and the candidacy deadline. -/
def candidacyWindow (conv E : Nat) : Nat := E - 60 - conv

/-- The window is exactly the notice in excess of 60 days; at the legal minimum it is zero. Finding
that depends on the reading: if whoever convenes must give more than the minimum notice, so as to
leave time for the candidacies, there is no defect. -/
theorem convocation_candidacy_window_zero (conv E : Nat) (h : convocationOk conv E) :
    candidacyWindow conv E = (E - conv) - 60 ∧ (E = conv + 60 → candidacyWindow conv E = 0) := by
  unfold candidacyWindow convocationOk at *; omega

/-- With minimum notice, the only day from the convocation on (`hs`) on which a list can be lodged
is the convocation day itself. Same dependence on the reading as
`convocation_candidacy_window_zero`; lists lodged before the convocation are outside the statement.
-/
theorem min_notice_forces_same_day (conv s : Nat) (hs : conv ≤ s)
    (h : candidacyOnTime s (conv + 60)) : s = conv ∧ convocationOk conv (conv + 60) := by
  unfold candidacyOnTime convocationOk at *; omega

/-- Source: Lei 157/2015 [anexo] art. 53 n.º 1 (vigor 2024-03-01). Cadernos posted 45 days before. -/
def cadernosPosting (E : Nat) : Nat := E - 45

/-- Source: Lei 157/2015 [anexo] art. 53 n.º 2 (vigor 2024-03-01). Complaint within 15 days after posting;
decision within 4 days. -/
def cadernoComplaintOk (posting complaint : Nat) : Prop := posting ≤ complaint ∧ complaint ≤ posting + 15
def cadernoDecisionOk (complaint decision : Nat) : Prop := complaint ≤ decision ∧ decision ≤ complaint + 4

/-- Every caderno complaint is decided at least 26 days before the election. -/
theorem caderno_decided_26_before (E c d : Nat) (hE : 45 ≤ E)
    (hc : cadernoComplaintOk (cadernosPosting E) c) (hd : cadernoDecisionOk c d) : d + 26 ≤ E := by
  unfold cadernoComplaintOk cadernoDecisionOk cadernosPosting at *; omega

/-- The cadernos are posted 15 days after the candidacy deadline (art. 64 n.º 2): candidates and the 100
subscribers are lodged before the electoral roll is public. -/
theorem cadernos_after_candidacies (E s : Nat) (hE : 60 ≤ E) (h : candidacyOnTime s E) :
    s + 15 ≤ cadernosPosting E := by
  unfold candidacyOnTime cadernosPosting at *; omega

/-- Source: Lei 157/2015 [anexo] art. 55 n.º 2 (vigor 1900-01-01). Ballots and lists sent to members up to 10
working days before the election (`wdBefore` = working days between sending and the election). -/
def ballotsOnTime (wdBefore : Nat) : Prop := 10 ≤ wdBefore

/-- Source: Lei 157/2015 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Mesas constituted up to five days before the
election or referendum. -/
def mesasOnTime (constituted E : Nat) : Prop := constituted + 5 ≤ E

/-- Source: Lei 157/2015 [anexo] art. 58 n.º 2 (vigor 1900-01-01). Final count at the seat within seven days. -/
def finalCountOnTime (E count : Nat) : Prop := E ≤ count ∧ count ≤ E + 7

/-- Source: Lei 157/2015 [anexo] art. 59 n.ºs 1–4 (vigor 2024-03-01). Complaint to the mesa up to 3 days after
the vote; mesa decides in 2 working days; appeal to the electoral commission within 8 working days of
notification; commission convened within the following 8 days. Day numbers `d`, working-day counts `wd`. -/
structure Challenge where
  complaintDays : Nat      -- days after the end of voting
  decisionWd : Nat         -- working days taken by the mesa
  appealWd : Nat           -- working days after notification
  convocationDays : Nat    -- days after the appeal

def challengeOk (c : Challenge) : Prop :=
  c.complaintDays ≤ 3 ∧ c.decisionWd ≤ 2 ∧ c.appealWd ≤ 8 ∧ c.convocationDays ≤ 8

/-- Source: Lei 157/2015 [anexo] art. 64 n.º 3 (vigor 2024-03-01). At least 100 effective-member subscribers. -/
def enoughSubscribers (n : Nat) : Prop := 100 ≤ n

/-- Source: Lei 157/2015 [anexo] art. 64 n.º 6 (vigor 2024-03-01). Each sex ≥ 40 % of a list of `n` with `w` of
one sex, unless the less-represented sex is below 20 % of the electorate (`elecMinor` of `elecTotal`). -/
def genderRule (n w elecTotal elecMinor : Nat) : Prop :=
  5 * elecMinor < elecTotal ∨ genderOk n w

/-- Size of the mesas of the AGN (art. 32 n.º 2), of the AR (art. 34 n.º 2) and of the section assemblies
(art. 43 n.º 3): president + two (vice-president and secretary, or two secretaries). -/
def mesaSize : Nat := 3

/-- Note: a three-name mesa list complies only through the 20 % exception; the five-member CD of a section can
always comply. -/
theorem mesa_lists_need_exception (w T M : Nat) :
    genderRule mesaSize w T M ↔ 5 * M < T := by
  have : ¬ genderFeasible mesaSize := fun h => by
    have := (gender_feasible_iff mesaSize).mp h; unfold mesaSize at this; omega
  unfold genderRule
  constructor
  · rintro (h | h)
    · exact h
    · exact absurd ⟨w, h⟩ this
  · exact Or.inl

theorem cd_section_feasible : genderFeasible cdSectionSize :=
  (gender_feasible_iff _).mpr (by unfold cdSectionSize; decide)

/-- Source: Lei 157/2015 [anexo] art. 65 n.º 1 (vigor 2024-03-01). Ordinary elections in the last quarter of the
year in which the mandate ends. -/
def ordinaryElectionOk (mandateEndYear : Nat) (e : Date) : Prop := e.y = mandateEndYear ∧ 10 ≤ e.m ∧ e.m ≤ 12

/-- Source: Lei 157/2015 [anexo] art. 65 n.º 2 (vigor 2024-03-01). Dissolution of an elected organ by the AR
requires a two-thirds majority (of the votes cast, `votes`). -/
def dissolutionByAR (fav votes : Nat) : Prop := 2 * votes ≤ 3 * fav

/-- Source: Lei 157/2015 [anexo] art. 65 n.º 2 (vigor 2024-03-01). After loss of quorum (once suplentes are
exhausted) or dissolution at month `t`, elections must be held within three months, unless less than one year
remains to the new mandate (`newMandate`, months). Returns the latest month, or `none` if no early election is
required. -/
def earlyElectionDeadline (t newMandate : Nat) : Option Nat :=
  if newMandate < t + 12 then none else some (t + 3)

/-- The early election always takes place before the new mandate would have started. -/
theorem early_before_new_mandate (t n d : Nat) (h : earlyElectionDeadline t n = some d) : d < n := by
  unfold earlyElectionDeadline at h; split at h <;> simp at h; omega

/-- Source: Lei 157/2015 [anexo] art. 66 (vigor 1900-01-01). Regularity checked within 5 days of the close of
candidacies; cure within 3 working days; rejection within the following 24 hours (one day). -/
def verificationOnTime (close check : Nat) : Prop := close ≤ check ∧ check ≤ close + 5
def cureOnTime (cureWd : Nat) : Prop := cureWd ≤ 3
def rejectionOnTime (cureEnd rejection : Nat) : Prop := cureEnd ≤ rejection ∧ rejection ≤ cureEnd + 1

/-! ## 6. Internal referendum (`[anexo]` arts. 69–70) -/

/-- Source: Lei 157/2015 [anexo] art. 69 n.º 3 (vigor 1900-01-01). A proposal subscribed by at least 3 % of the
effective members in full rights cannot be altered by the CDN. -/
def proposalUnalterable (members subscribers : Nat) : Prop := 3 * members ≤ 100 * subscribers

/-- Source: Lei 157/2015 [anexo] art. 70 n.º 1 (vigor 2024-03-01). Binding if more than half of the members
vote, or if the proposal gets more than 66 % with participation above 40 %: the Lei 2/2013 art. 21 n.º 5 rule. -/
def referendumBinding (members voters yes : Nat) : Prop := binding members voters yes

/-- Source: Lei 157/2015 [anexo] art. 70 n.º 2 (vigor 2024-03-01). Dissolution needs the yes vote of two thirds
of the members inscribed in the cadernos. -/
def dissolutionApproved (registered yes : Nat) : Prop := 2 * registered ≤ 3 * yes

/-- With the same base (cadernos = membership), n.º 2 implies n.º 1. -/
theorem dissolution_imp_binding_same_base (m v y : Nat) (hm : 0 < m) (hy : y ≤ v)
    (h : dissolutionApproved m y) : referendumBinding m v y := by
  unfold dissolutionApproved referendumBinding binding at *; omega

/-- With cadernos much smaller than the membership (e.g. many members suspended or not effective), the 2/3
dissolution threshold is met while the n.º 1 binding test is not. -/
theorem dissolution_not_binding_small_cadernos :
    dissolutionApproved 300 200 ∧ ¬ referendumBinding 1000 200 200 := by
  unfold dissolutionApproved referendumBinding binding; decide

end Law.Acts.Lei_157_2015.P015
