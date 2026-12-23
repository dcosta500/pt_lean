import Law.Common
import Law.Prazos.Counting

/-!
# Lei 81/2021, Anexo II (Código Mundial Antidopagem), Parte 3: artigos 20, 21 e 22

## Articles formalized
20 (additional duties of signatories and WADA: delegation, the ban on hiring persons who are suspended or recently
engaged in conduct that would be a violation, withholding of funding, acceptance of bids for events, automatic
investigation of support personnel, availability of non-member athletes), 21 (additional duties of athletes, support
personnel and other persons: disclosure of decisions of the last 10 years, support personnel and prohibited
substances, disclosure of support personnel, condition of membership of regional organisations), 22 (governments: the
ban on engaging persons in doping-control, performance or medical roles, and the UNESCO Convention consequence for
bids).

## Modelling choices and readings
* "Sujeito à legislação aplicável" (20.x.7/8 etc.) is the Bool `lawPermits`; "intencionalmente" is `intentional`;
  "que não esteja relacionado com programas autorizados de educação antidopagem ou de reabilitação" is the Bool
  `authorisedEducationOrRehab`, which lifts the ban.
* Hiring ban: barred when the law permits, the hiring is intentional, the role is related to
  doping control, it is not an authorised education/rehabilitation role, and either the person is
  serving a provisional suspension or a period of suspension, or (a person not subject to the
  Code) took part directly and intentionally in conduct that would be a violation "nos últimos" N
  years/months. The window is counted back from the hiring date (`Law.Prazos.mesesAntes`): the
  conduct is on or after the corresponding day N months before, or the end of a shorter month, and
  not after the hiring date. The ten years of art. 21 (`mustDiscloseDecision`) are counted back
  from the day of the disclosure in the same way.
* 20.x "e/ou" in the bid rule is read as: reject if any of the three bodies (National Olympic Committee, National
  Paralympic Committee, national anti-doping organisation) is non-compliant, and only when 24.1.9 requires it.
* 20.3.12 and 20.5.12: the automatic investigation is triggered by a violation that involves (20.3.12) or is committed
  by (20.5.12) a protected person, or by a support person who supported more than one athlete with a violation.
  Both wordings are encoded by one function; the difference "envolva" / "por" is not given an operative meaning.
* Disclosure duties 21.1.5, 21.2.4, 21.3.2: "nos últimos 10 anos" is counted back from the date `asOf` on which the
  duty is assessed; a decision of a non-signatory finding a violation made on or after `asOf - 10 years` triggers it.
* 22.4: limb (ii) is read as: the person is not under the authority of an anti-doping organisation, the suspension was
  not the subject of results management under the Code, and the person was convicted or is answering criminal,
  disciplinary or professional proceedings for conduct that would be a violation. While proceedings are pending there
  is no decision date and the person is barred. After a decision, the disqualification lasts "6 anos a partir da
  decisão ... ou pela duração da sanção ..., o que for maior", with the sanction counted in months from the decision
  date (the text does not say from when the sanction runs); the end date is exclusive.
* Withholding funding: "parte ou todo" is read as an amount strictly positive and at most the funding available.

## Findings
* `hiring_ban_window_mismatch`, `hiringBarredMonths_subset_years`: depends on the reading. 20.1.8,
  20.2.8 and 20.3.5 bar hiring a person who took part in such conduct «nos últimos seis anos»;
  20.4.9, 20.5.11, 20.6.6 and 20.7.13, otherwise the same rule, say «nos últimos seis meses».
  - the seven clauses express one rule and «meses» is a slip for «anos», which is likely but not
    certain (22.4, for governments, uses six years): the same conduct and hiring date have opposite
    results, and the six-month rule is always the weaker;
  - the clauses bind different organisations and the periods differ on purpose. No defect, though
    the text gives no reason for the difference.

## Left out
Preamble of 20 beyond the delegation condition; the "adotar e implementar", "cooperar", "promover", "planear" duties
of 20.1 to 20.8 and 21.x (no decidable condition); 20.1.1 to 20.1.7 and equivalents (policy adoption); 20.3.2 (what
the federation must require of its members, a list of organisational conditions); 20.4.6; 20.7.x WADA functions
(accreditation, approval of standards); 20.8; 21.1.1 to 21.1.4, 21.1.6, 21.2.1 to 21.2.3, 21.2.5, 21.3.1, 21.3.3,
21.4.1, 21.4.3 to 21.4.7 (duties without a condition); 22.1 to 22.3, 22.5 to 22.9 (governments' duties to take
measures, no decidable condition).
-/

namespace Law.Acts.Lei_81_2021.P006

open Law
open Law.Prazos (mesesAntes)

/-! ## Date helper -/

/-- The same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

theorem addMonths_key_mono (t : Date) {j k : Nat} (h : j ≤ k) :
    (addMonths t j).key ≤ (addMonths t k).key := by
  by_cases hjk : j = k
  · subst hjk; exact Nat.le_refl _
  · have h1 := dim_le ((t.y * 12 + (t.m - 1) + j) / 12) ((t.y * 12 + (t.m - 1) + j) % 12 + 1)
    simp only [addMonths, Date.key]
    omega

/-! ## Artigo 20 -/

/-- Source: Lei 81/2021 [anexo2] art. 20 preâmbulo (vigor 1900-01-01). A delegation to a non-signatory third party is compliant only if the agreement requires compliance with the Code and the International Standards; the delegating organisation stays fully responsible either way. -/
def delegationAgreementOk (delegateIsSignatory agreementRequiresCompliance : Bool) : Bool :=
  delegateIsSignatory || agreementRequiresCompliance

/-- Facts about a proposed hiring for a role related to doping control. -/
structure HireCase where
  /-- "Sujeito à legislação aplicável": the applicable law allows the ban. -/
  lawPermits : Bool
  /-- "intencionalmente". -/
  intentional : Bool
  /-- The role is related to doping control. -/
  dopingControlRole : Bool
  /-- The role is related to authorised anti-doping education or rehabilitation programmes. -/
  authorisedEducationOrRehab : Bool
  /-- The person is serving a provisional suspension or a period of suspension under the Code. -/
  servingSuspension : Bool
  /-- The person is subject to the Code. -/
  subjectToCode : Bool
  /-- Date of the person's direct and intentional conduct that would have been a violation, if any. -/
  lastConduct : Option Date
  hireDate : Date

/-- Source: Lei 81/2021 [anexo2] art. 20 n.ºs 20.1.8 and 20.4.9 (vigor 1900-01-01); DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back. The conduct happened within the `n` months
before the hiring date. -/
def recentConduct (n : Nat) (c : HireCase) : Bool :=
  match c.lastConduct with
  | none => false
  | some d => decide (mesesAntes c.hireDate n ≤ d) && decide (d ≤ c.hireDate)

/-- Hired on 31 August: conduct of 28 February is within the six months, and that of the 27th is
not. -/
example :
    let caso := fun d : Date => HireCase.mk true true true false false false (some d) ⟨2026, 8, 31⟩
    recentConduct 6 (caso ⟨2026, 2, 28⟩) = true ∧
    recentConduct 6 (caso ⟨2026, 2, 27⟩) = false := by decide

/-- The hiring ban with a look-back window of `n` months. -/
def hiringBarredMonths (n : Nat) (c : HireCase) : Bool :=
  c.lawPermits && c.intentional && c.dopingControlRole && !c.authorisedEducationOrRehab &&
    (c.servingSuspension || (!c.subjectToCode && recentConduct n c))

/-- Source: Lei 81/2021 [anexo2] art. 20 n.º 20.1.8, 20.2.8 e 20.3.5 (vigor 1900-01-01). Hiring ban for the IOC, IPC and international federations: suspended persons, or persons not subject to the Code with such conduct in the last six years (72 months). -/
def hiringBarredYears (c : HireCase) : Bool := hiringBarredMonths 72 c

/-- Source: Lei 81/2021 [anexo2] art. 20 n.º 20.4.9, 20.5.11, 20.6.6 e 20.7.13 (vigor 1900-01-01). The same hiring ban for national committees, national anti-doping organisations, major event organisations and WADA, with the look-back of "seis meses" as printed. -/
def hiringBarredSixMonths (c : HireCase) : Bool := hiringBarredMonths 6 c

/-- Going back more months never gives a later day. -/
theorem mesesAntes_key_anti (t : Date) {j k : Nat} (h : j ≤ k) :
    (mesesAntes t k).key ≤ (mesesAntes t j).key := by
  by_cases igual : t.y * 12 + (t.m - 1) - j = t.y * 12 + (t.m - 1) - k
  · simp only [mesesAntes, igual]
    exact Nat.le_refl _
  · have fimDoMes := dim_le ((t.y * 12 + (t.m - 1) - k) / 12) ((t.y * 12 + (t.m - 1) - k) % 12 + 1)
    simp only [mesesAntes, Date.key]
    omega

theorem recentConduct_mono {m n : Nat} (h : m ≤ n) (c : HireCase) :
    recentConduct m c = true → recentConduct n c = true := by
  unfold recentConduct
  cases hc : c.lastConduct with
  | none => simp
  | some d =>
    simp only [Bool.and_eq_true, decide_eq_true_eq, and_imp]
    intro h1 h2
    exact ⟨Nat.le_trans (mesesAntes_key_anti c.hireDate h) h1, h2⟩

/-- The six-month ban always bans fewer cases than the six-year ban. -/
theorem hiringBarredMonths_subset_years (c : HireCase) :
    hiringBarredSixMonths c = true → hiringBarredYears c = true := by
  unfold hiringBarredSixMonths hiringBarredYears hiringBarredMonths
  intro h
  simp only [Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at h ⊢
  obtain ⟨⟨⟨⟨a, b⟩, d⟩, e⟩, f | ⟨g, i⟩⟩ := h
  · exact ⟨⟨⟨⟨a, b⟩, d⟩, e⟩, Or.inl f⟩
  · exact ⟨⟨⟨⟨a, b⟩, d⟩, e⟩, Or.inr ⟨g, recentConduct_mono (by omega) c i⟩⟩

/-- Finding that depends on the reading. A person not subject to the Code whose conduct was on
2018-03-01, hired on 2024-01-01 for a doping control role (law permits, intentional, not
education/rehabilitation): barred by 20.1.8, 20.2.8 and 20.3.5 («seis anos») but not by 20.4.9,
20.5.11, 20.6.6 and 20.7.13 («seis meses»). No defect if the periods differ on purpose, as the
clauses bind different organisations. -/
theorem hiring_ban_window_mismatch :
    ∃ c : HireCase, hiringBarredYears c = true ∧ hiringBarredSixMonths c = false :=
  ⟨⟨true, true, true, false, false, false, some ⟨2018, 3, 1⟩, ⟨2024, 1, 1⟩⟩, by decide, by decide⟩

/-- A person serving a suspension is barred under either window, whatever the conduct date. -/
theorem suspended_always_barred (c : HireCase) (h1 : c.lawPermits = true) (h2 : c.intentional = true)
    (h3 : c.dopingControlRole = true) (h4 : c.authorisedEducationOrRehab = false)
    (h5 : c.servingSuspension = true) (n : Nat) : hiringBarredMonths n c = true := by
  simp [hiringBarredMonths, h1, h2, h3, h4, h5]

/-- Authorised education or rehabilitation roles are never barred. -/
theorem education_role_not_barred (c : HireCase) (h : c.authorisedEducationOrRehab = true) (n : Nat) :
    hiringBarredMonths n c = false := by
  simp [hiringBarredMonths, h]

/-- Source: Lei 81/2021 [anexo2] art. 20 n.º 20.4.10 e 20.5.6 (vigor 1900-01-01). Funding must be withheld, in part or in whole, from an athlete or support person during the suspension for an anti-doping rule violation (20.5.6: when there is funding). -/
def mustWithholdDuringSuspension (hasFunding violated inSuspensionPeriod : Bool) : Bool :=
  hasFunding && violated && inSuspensionPeriod

/-- Source: Lei 81/2021 [anexo2] art. 20 n.º 20.1.3, 20.2.3, 20.3.11 e 20.4.11 (vigor 1900-01-01). Withholding duty towards a non-compliant entity: some funding (more than zero, at most all of it) must be withheld; 20.1.3 and 20.2.3 apply as required by art. 24.1 (`required`). -/
def withholdingMet (required nonCompliant : Bool) (funding withheld : Cents) : Bool :=
  !(required && nonCompliant) || funding ≤ 0 || (0 < withheld && withheld ≤ funding)

/-- Source: Lei 81/2021 [anexo2] art. 20 n.º 20.1.11, 20.3.14 e 20.6.9 (vigor 1900-01-01). Bids for the Olympic Games, world championships and other events are accepted only from countries whose government has ratified the UNESCO Convention and, when art. 24.1.9 requires it, whose National Olympic Committee, National Paralympic Committee and anti-doping organisation are all compliant. -/
def bidAcceptable (governmentRatified required nocOk npcOk nadoOk : Bool) : Bool :=
  governmentRatified && (!required || (nocOk && npcOk && nadoOk))

/-- Source: Lei 81/2021 [anexo2] art. 20 n.º 20.3.12 e 20.5.12 (vigor 1900-01-01). Automatic investigation of athlete support personnel: when a violation involves a protected person, or for a support person who supported more than one athlete who committed a violation. -/
def automaticInvestigation (violationInvolvesProtected : Bool) (athletesSupportedWithViolation : Nat) : Bool :=
  violationInvolvesProtected || decide (1 < athletesSupportedWithViolation)

/-- Source: Lei 81/2021 [anexo2] art. 20 n.º 20.4.5 e 20.3.6 (vigor 1900-01-01). Condition of participation for athletes who are not regular members of a national (or international) federation: availability for sample collection and whereabouts information, from the moment they appear on the long list or the later entry document. -/
def nonMemberParticipationOk (regularMember onLongList available whereaboutsGiven : Bool) : Bool :=
  regularMember || !onLongList || (available && whereaboutsGiven)

/-! ## Artigo 21 -/

/-- An athlete, support person or other person must disclose to the national anti-doping
organisation and the international federation any decision of a non-signatory finding a violation
made in the last 10 years (120 months before `asOf`).

Source: Lei 81/2021 [anexo2] art. 21 n.º 21.1.5, 21.2.4 e 21.3.2 (vigor 1900-01-01); DL 47344/1966
[anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def mustDiscloseDecision (decisionByNonSignatory findsViolation : Bool) (decision asOf : Date) :
    Bool :=
  decisionByNonSignatory && findsViolation && decide (mesesAntes asOf 120 ≤ decision) &&
    decide (decision ≤ asOf)

/-- On 29 February 2028 the ten years start on 28 February 2018. -/
example :
    mustDiscloseDecision true true ⟨2018, 2, 28⟩ ⟨2028, 2, 29⟩ = true ∧
    mustDiscloseDecision true true ⟨2018, 2, 27⟩ ⟨2028, 2, 29⟩ = false := by decide

/-- Source: Lei 81/2021 [anexo2] art. 21 n.º 21.1.5, 21.2.4 e 21.3.2 (vigor 1900-01-01). The disclosure is complete only when made to both the national anti-doping organisation and the international federation. -/
def disclosureComplete (duty toNado toIF : Bool) : Bool := !duty || (toNado && toIF)

/-- Source: Lei 81/2021 [anexo2] art. 21 n.º 21.1.7 (vigor 1900-01-01). An athlete must disclose the identity of support personnel when an anti-doping organisation with authority over the athlete asks. -/
def mustDiscloseSupportPersonnel (requestedByAdo adoHasAuthority : Bool) : Bool :=
  requestedByAdo && adoHasAuthority

/-- Source: Lei 81/2021 [anexo2] art. 21 n.º 21.2.6 (vigor 1900-01-01). Support personnel breach the rule if they use or possess a prohibited substance or method without valid justification. -/
def supportPersonnelBreach (usesOrPossesses validJustification : Bool) : Bool :=
  usesOrPossesses && !validJustification

/-- Source: Lei 81/2021 [anexo2] art. 21 n.º 21.4.2 (vigor 1900-01-01). A regional anti-doping organisation admits a member country only if it has signed the official membership form that clearly defines the delegation of anti-doping responsibilities. -/
def regionalMembershipAdmissible (signedOfficialForm formDefinesDelegation : Bool) : Bool :=
  signedOfficialForm && formDefinesDelegation

/-! ## Artigo 22 -/

/-- Facts about a person a government might engage in a doping-control, sports-performance or medical role. -/
structure Engagement where
  /-- (i) serving a suspension for a violation under the Code. -/
  servingSuspension : Bool
  /-- Under the authority of an anti-doping organisation. -/
  underAdoAuthority : Bool
  /-- The suspension period was the subject of results management under the Code. -/
  suspensionInResultsManagement : Bool
  /-- Convicted, or answering criminal, disciplinary or professional proceedings, for conduct that would be a violation. -/
  convictedOrPending : Bool
  /-- Date of the criminal, professional or disciplinary decision; none while proceedings are pending. -/
  decision : Option Date
  /-- Duration of the criminal, disciplinary or professional sanction, in months from the decision. -/
  sanctionMonths : Nat

/-- Limb (ii) of 22.4 applies. -/
def limbII (p : Engagement) : Bool :=
  !p.underAdoAuthority && !p.suspensionInResultsManagement && p.convictedOrPending

/-- Source: Lei 81/2021 [anexo2] art. 22 n.º 22.4 (vigor 1900-01-01). A government must not allow the person to hold the role on `today` if (i) serving a suspension, or (ii) limb (ii) holds and either proceedings are pending or `today` is before the decision date plus the longer of 6 years and the sanction. -/
def governmentMustNotEngage (p : Engagement) (today : Date) : Bool :=
  p.servingSuspension ||
    (limbII p &&
      match p.decision with
      | none => true
      | some d => decide (today < addMonths d (max 72 p.sanctionMonths)))

/-- A longer sanction never shortens the disqualification. -/
theorem disqualification_mono_sanction (p : Engagement) (d today : Date) (hd : p.decision = some d)
    {s : Nat} (h : p.sanctionMonths ≤ s) :
    governmentMustNotEngage p today = true →
    governmentMustNotEngage { p with sanctionMonths := s } today = true := by
  unfold governmentMustNotEngage
  simp only [hd, limbII, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true']
  rintro (h1 | ⟨h2, h3⟩)
  · exact Or.inl h1
  · refine Or.inr ⟨h2, ?_⟩
    have := addMonths_key_mono d (show max 72 p.sanctionMonths ≤ max 72 s by omega)
    show today.key < (addMonths d (max 72 s)).key
    have h3' : today.key < (addMonths d (max 72 p.sanctionMonths)).key := h3
    omega

/-- A sanction of at most six years does not extend the disqualification beyond six years from the decision. -/
theorem short_sanction_is_six_years (p : Engagement) (h : p.sanctionMonths ≤ 72) :
    max 72 p.sanctionMonths = 72 := by omega

/-- Source: Lei 81/2021 [anexo2] art. 22 n.º 22.10 (vigor 1900-01-01). A government that has not ratified, accepted, approved or acceded to the UNESCO Convention may be suspended from proposing or hosting events (20.1.11, 20.3.14, 20.6.9); this is the condition under which the suspension is available. -/
def mayBeSuspendedFromBidding (governmentRatified : Bool) : Bool := !governmentRatified

/-- If the suspension is available, no bid from that country can be accepted, whatever the compliance of its bodies. -/
theorem no_bid_when_suspendable (g required n p a : Bool) (h : mayBeSuspendedFromBidding g = true) :
    bidAcceptable g required n p a = false := by
  cases g <;> simp_all [mayBeSuspendedFromBidding, bidAcceptable]

end Law.Acts.Lei_81_2021.P006
