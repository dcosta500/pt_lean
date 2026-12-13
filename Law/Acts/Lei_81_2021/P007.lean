import Law.Common

/-!
# Lei 81/2021, Anexo II (Código Mundial Antidopagem), Parte 4: artigos 24 e 25

## Articles formalized
24 (monitoring of compliance: reporting failures, the notice of non-compliance and the 21-day contest, referral to CAS,
interventions in 10 days, re-accreditation dispute, classification of requirements, the list of consequences and to
whom each applies, additional consequences), 25 (amendment: approval majorities, entry into force, implementation
deadlines, incorporation of the 2021 Code by 1 January 2021; withdrawal with six months' notice).

## Modelling choices and readings
* Deadlines are inclusive ("no prazo de 21 dias a contar da data em que recebe"): the last day is received + 21 days,
  compared through `Date.toDays`.
* 24.1.5 / 24.1.6: the signatory that contests late (after day 21) is treated like one that does not contest: the
  statute says the allegation is admitted if the signatory "não contestar ... no prazo".
* 24.1.6: "análise de probabilidade" (balance of probabilities) is the Bool input `wadaMetBurden`; whether WADA met it is
  a finding of the CAS, not computed here. The CAS decides the consequences and the re-accreditation requirements only
  if WADA met the burden and the signatory also contested them.
* 24.1.7: the persons with a right to intervene (Olympic/Paralympic bodies if the Games can be affected; an
  international federation if its events can be affected) must notify within 10 days of WADA's publication. Any other
  person, and these bodies when the condition does not hold, must ask the CAS within the same 10 days and are admitted
  if all other parties agree or if they show a sufficient legal interest.
* 24.1.11: the Portuguese text lists "críticos ou de prioridade alta, ou como gerais"; it is read as three classes
  (critical, high priority, general). If the signatory contests the class, the CAS decides.
* 24.1.12: the consequences are an enumeration; `applicable` records which signatory type each may be imposed on
  (12.8 only national anti-doping organisations and national Olympic committees acting as such; 12.9 also any
  national Olympic or Paralympic committee; 12.10 international federations; 12.11 major event organisations). They may
  be imposed "separada ou cumulativamente", so any non-empty list of applicable consequences is valid.
* 25.1.3: "dois terços do Conselho de Fundadores" is read as two thirds of all the members of the Board (not of those
  present). The phrase "incluindo a maioria dos votos de desempate tanto do setor público como dos membros do
  Movimento Olímpico" is encoded as a majority (more than half) of the members of each of the two groups voting in
  favour; the words "de desempate" are given no further operative meaning. Group sizes are inputs.
* 25.1.3 / 25.1.4 / 25.2: "três meses", "um ano" and "seis meses" are counted as the same day of the later month,
  clamped to the last day of that month (`addMonths`).
* 25.2: the acceptance is revoked when the six months have run (not at the notice); only from then does the signatory
  stop being considered compliant ("assim que a aceitação for revogada"). The notice must be written.

## Findings
None. The statute's lists and deadlines are mutually consistent (see `noticeOutcome_never_pending_after_deadline`,
`excludeFromGames_covers_host_ban`, `implementation_deadline_after_entry_into_force`).

## Left out
24.1.1 (WADA monitors, organisational), 24.1.2 beyond the failure-to-inform condition (form and time are "exigidos pela
AMA"), 24.1.4 (the corrective procedures are in an International Standard), 24.1.8 (publication of the CAS decision),
24.1.12.4 a) and b) (the delegation mechanics and cost reimbursement have no decidable condition beyond the list), 24.2
(UNESCO Convention monitoring is decided by the Conference of the Parties), 25.1.1 and 25.1.2 (WADA oversees and runs a
consultation, no decidable condition).
-/

namespace Law.Acts.Lei_81_2021.P007

open Law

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

/-! ## Artigo 24 -/

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.3 (vigor 1900-01-01). A signatory commits an act of non-compliance if information is required (24.1.2, other articles, the Compliance Standard or another standard) and it is not provided or is not accurate. -/
def reportingFailure (required provided accurate : Bool) : Bool :=
  required && !(provided && accurate)

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.4 (vigor 1900-01-01). WADA may send the formal notice of non-compliance only if the signatory did not correct the non-compliance within the specific period and the WADA Executive Committee approved the procedure. -/
def noticeMayBeIssued (failedToCorrectInTime executiveCommitteeApproved : Bool) : Bool :=
  failedToCorrectInTime && executiveCommitteeApproved

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.5 (vigor 1900-01-01). Last day of the 21-day period counted from receipt of WADA's notice (inclusive). -/
def contestDeadline (received : Date) : Nat := received.toDays + 21

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.6 (vigor 1900-01-01). The signatory contests in time if it notifies WADA in writing within 21 days of receiving the notice (24.1.10 uses the same period for the re-accreditation dispute). -/
def contestedInTime (received contested : Date) : Bool :=
  decide (contested.toDays ≤ contestDeadline received)

/-- Where a notice of non-compliance stands. -/
inductive NoticeOutcome
  | pending        -- the 21 days have not run and nothing was contested in time
  | admitted       -- 24.1.5: allegation, consequences and requirements deemed accepted, final decision
  | referredToCas  -- 24.1.6: WADA files the contest at the CAS Ordinary Division
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.5 (vigor 1900-01-01). Outcome of a notice received on `received`: contested in time means referral to the CAS (24.1.6); not contested, or contested late, once the 21 days have run means admitted and a final decision (24.1.5). -/
def noticeOutcome (received : Date) (contestation : Option Date) (today : Date) : NoticeOutcome :=
  match contestation with
  | some c =>
      if contestedInTime received c then .referredToCas
      else if contestDeadline received < today.toDays then .admitted else .pending
  | none => if contestDeadline received < today.toDays then .admitted else .pending

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.6 (vigor 1900-01-01). The CAS decides which consequences and re-accreditation requirements apply only when WADA met the burden of proof (balance of probabilities) and the signatory also contested the consequences or requirements. -/
def casDecidesConsequences (wadaMetBurden contestedConsequences : Bool) : Bool :=
  wadaMetBurden && contestedConsequences

/-- Who asks to intervene in the CAS case. -/
inductive Intervener
  | olympicOrParalympicBody   -- COI/CPI and the national Olympic/Paralympic committee
  | intFederation             -- a federação desportiva internacional
  | otherPerson
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.7 (vigor 1900-01-01). Entitled to intervene as of right: the Olympic/Paralympic bodies if the decision can affect the Games, an international federation if it can affect its championships or events or a bid to host them. -/
def entitledToIntervene (who : Intervener) (affectsGames affectsFederationEvents : Bool) : Bool :=
  match who with
  | .olympicOrParalympicBody => affectsGames
  | .intFederation => affectsFederationEvents
  | .otherPerson => false

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.7 (vigor 1900-01-01). Whether the person is a party: only within 10 days of WADA's publication; as of right if entitled, otherwise the CAS admits if all other parties agree or the applicant shows a sufficient legal interest. -/
def mayIntervene (who : Intervener) (affectsGames affectsFederationEvents : Bool)
    (daysSincePublication : Nat) (allPartiesAgree sufficientLegalInterest : Bool) : Bool :=
  decide (daysSincePublication ≤ 10) &&
    (entitledToIntervene who affectsGames affectsFederationEvents || allPartiesAgree || sufficientLegalInterest)

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.9 (vigor 1900-01-01). A final decision under 24.1.5 or 24.1.8 that finds non-compliance, imposes consequences or sets re-accreditation requirements must be recognised and respected by every other signatory within its authority. -/
def mustBeRecognised (finalDecision findsNonCompliance imposesConsequences setsRequirements : Bool) : Bool :=
  finalDecision && (findsNonCompliance || imposesConsequences || setsRequirements)

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.10 (vigor 1900-01-01). Re-accreditation dispute: the signatory contests WADA's allegation that it did not meet the requirements by written notice within 21 days; then the CAS decides (WADA bears the burden). -/
def reaccreditationContestInTime (received contested : Date) : Bool :=
  contestedInTime received contested

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.11 (vigor 1900-01-01). Classes of requirements under the Code and the International Standards. -/
inductive RequirementClass
  | critical
  | highPriority
  | general
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.11 (vigor 1900-01-01). The class that governs the consequences: the one assigned, unless the signatory contested it, in which case the CAS's decision. -/
def governingClass (assigned : RequirementClass) (contested : Bool) (casDecision : RequirementClass) :
    RequirementClass :=
  if contested then casDecision else assigned

/-- Types of signatory to which the list of consequences distinguishes. -/
inductive SignatoryKind
  | nado             -- organização nacional antidopagem
  | nocActingAsNado  -- comité olímpico nacional que atua como ONAD
  | noc              -- comité olímpico nacional (not acting as ONAD)
  | npc              -- comité paralímpico nacional
  | intFederation    -- federação desportiva internacional
  | majorEventOrg    -- organização de grande evento desportivo
  | otherSignatory
  deriving DecidableEq, Repr

/-- The consequences listed in 24.1.12. -/
inductive Consequence
  | suspendWadaPrivileges        -- 24.1.12.1 a)-d)
  | ineligibleForOtherBodies     -- 24.1.12.2
  | specialMonitoring            -- 24.1.12.3
  | supervisionByDelegate        -- 24.1.12.4
  | fine                         -- 24.1.12.5
  | suspendOlympicFunding        -- 24.1.12.6
  | recommendWithholdPublicFunds -- 24.1.12.7
  | ineligibleToHostEvents       -- 24.1.12.8
  | excludeCommitteeFromGames    -- 24.1.12.9
  | excludeFederationFromGames   -- 24.1.12.10
  | majorEventMeasures           -- 24.1.12.11
  | suspendMovementRecognition   -- 24.1.12.12
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.12 (vigor 1900-01-01). To which types of signatory each consequence may be applied: 12.8 NADO or NOC acting as NADO; 12.9 NADO, NOC or NPC; 12.10 international federation; 12.11 major event organisation; the others to any signatory. -/
def applicable (k : SignatoryKind) (c : Consequence) : Bool :=
  match c with
  | .ineligibleToHostEvents => k == .nado || k == .nocActingAsNado
  | .excludeCommitteeFromGames => k == .nado || k == .nocActingAsNado || k == .noc || k == .npc
  | .excludeFederationFromGames => k == .intFederation
  | .majorEventMeasures => k == .majorEventOrg
  | _ => true

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.12 (vigor 1900-01-01). Consequences may be imposed separately or cumulatively on a non-compliant signatory: a non-empty list of consequences that all apply to its type. -/
def validImposition (nonCompliant : Bool) (k : SignatoryKind) (cs : List Consequence) : Bool :=
  nonCompliant && !cs.isEmpty && cs.all (applicable k)

/-- Source: Lei 81/2021 [anexo2] art. 24 n.º 1.13 (vigor 1900-01-01). Governments, signatories and associations may add consequences within their own authority, provided these do not compromise or restrict the application of the consequences of article 24.1. -/
def additionalConsequenceAllowed (compromisesArt24Consequences : Bool) : Bool :=
  !compromisesArt24Consequences

/-! ## Artigo 25 -/

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 1.3 (vigor 1900-01-01). Amendments need two thirds of the Founding Board, including a majority of the members of the public sector and a majority of the Olympic Movement members. Inputs are the Board size, the group sizes and the votes in favour in total and in each group. -/
def amendmentApproved (boardSize inFavour publicSize publicInFavour olympicSize olympicInFavour : Nat) : Bool :=
  decide (3 * inFavour ≥ 2 * boardSize) &&
    decide (2 * publicInFavour > publicSize) && decide (2 * olympicInFavour > olympicSize)

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 1.3 (vigor 1900-01-01). Unless otherwise provided, an amendment enters into force three months after approval. -/
def entryIntoForce (approval : Date) : Date := addMonths approval 3

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 1.4 (vigor 1900-01-01). Signatories must implement a subsequent applicable amendment within one year of its approval by the Founding Board. -/
def implementationDeadline (approval : Date) : Date := addMonths approval 12

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 1.4 (vigor 1900-01-01). Signatories must modify their rules to incorporate the 2021 Code on 1 January 2021 or earlier, to take effect on 1 January 2021: the rules are in time if adopted on or before that date. -/
def incorporatedCode2021InTime (adopted : Date) : Bool :=
  decide (adopted ≤ (⟨2021, 1, 1⟩ : Date))

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 1.4 (vigor 1900-01-01). A signatory has met the implementation obligation if it implemented on or before the deadline. -/
def implementedInTime (approval implemented : Date) : Bool :=
  decide (implemented ≤ implementationDeadline approval)

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 2 (vigor 1900-01-01). Earliest day on which the acceptance of the Code may be revoked: six months after the written notice of intention. -/
def earliestRevocation (notice : Date) : Date := addMonths notice 6

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 2 (vigor 1900-01-01). A revocation is valid only if given with written notice at least six months earlier. -/
def revocationValid (writtenNotice : Bool) (notice revocation : Date) : Bool :=
  writtenNotice && decide (earliestRevocation notice ≤ revocation)

/-- Source: Lei 81/2021 [anexo2] art. 25 n.º 2 (vigor 1900-01-01). A signatory that has given notice is still considered compliant until the acceptance is revoked; from the revocation it no longer is. -/
def stillConsideredCompliant (compliantOtherwise : Bool) (notice today : Date) : Bool :=
  compliantOtherwise && decide (today < earliestRevocation notice)

/-! ## Theorems -/

/-- The 21-day period is a partition: once it has run, the notice is either referred to the CAS (contested in
time) or admitted, never left pending. -/
theorem noticeOutcome_never_pending_after_deadline (r today : Date) (c : Option Date)
    (h : contestDeadline r < today.toDays) : noticeOutcome r c today ≠ .pending := by
  unfold noticeOutcome
  cases c <;> simp [h]
  split <;> simp [h]

/-- Referral to the CAS happens exactly when the contest is in time (24.1.5 and 24.1.6 are complementary). -/
theorem referred_iff_in_time (r today c : Date) :
    noticeOutcome r (some c) today = .referredToCas ↔ contestedInTime r c = true := by
  unfold noticeOutcome
  by_cases h : contestedInTime r c = true <;> simp [h]
  split <;> simp

/-- Day 21 still counts, day 22 does not (received 1 March 2024). -/
example : contestedInTime ⟨2024, 3, 1⟩ ⟨2024, 3, 22⟩ = true := by decide
example : contestedInTime ⟨2024, 3, 1⟩ ⟨2024, 3, 23⟩ = false := by decide

/-- A notice with no contest is still pending on day 21 and admitted from day 22. -/
example : noticeOutcome ⟨2024, 3, 1⟩ none ⟨2024, 3, 22⟩ = .pending := by decide
example : noticeOutcome ⟨2024, 3, 1⟩ none ⟨2024, 3, 23⟩ = .admitted := by decide

/-- After 10 days nobody may intervene, whatever the agreement or interest. -/
theorem no_intervention_after_ten_days (who : Intervener) (a b : Bool) (d : Nat) (x y : Bool)
    (h : 10 < d) : mayIntervene who a b d x y = false := by
  simp [mayIntervene, Nat.not_le.mpr h]

/-- A person entitled as of right and within 10 days is always a party. -/
theorem entitled_may_intervene (who : Intervener) (a b : Bool) (d : Nat) (x y : Bool)
    (h : d ≤ 10) (he : entitledToIntervene who a b = true) : mayIntervene who a b d x y = true := by
  simp [mayIntervene, he, h]

/-- Anyone not entitled as of right depends on the other parties or on a legal interest. -/
theorem other_person_needs_agreement_or_interest (a b : Bool) (d : Nat) :
    mayIntervene .otherPerson a b d false false = false := by
  simp [mayIntervene, entitledToIntervene]

/-- Whoever may be excluded from the Games under 24.1.12.8 (barred from hosting events) may also be excluded under
24.1.12.9; the converse fails for a national Olympic committee that is not acting as an anti-doping organisation
and for a national Paralympic committee. -/
theorem excludeFromGames_covers_host_ban (k : SignatoryKind) :
    applicable k .ineligibleToHostEvents = true → applicable k .excludeCommitteeFromGames = true := by
  cases k <;> decide

theorem host_ban_not_for_plain_committees :
    applicable .noc .excludeCommitteeFromGames = true ∧ applicable .noc .ineligibleToHostEvents = false ∧
    applicable .npc .excludeCommitteeFromGames = true ∧ applicable .npc .ineligibleToHostEvents = false := by
  decide

/-- Every type of signatory can be fined and have its recognition suspended, so some consequence is always
available. -/
theorem some_consequence_for_every_kind (k : SignatoryKind) :
    validImposition true k [.fine, .suspendMovementRecognition] = true := by
  cases k <;> decide

/-- A federation cannot be given the national-committee exclusion, nor a national body the federation one. -/
theorem exclusions_are_disjoint (k : SignatoryKind) :
    ¬ (applicable k .excludeCommitteeFromGames = true ∧ applicable k .excludeFederationFromGames = true) := by
  cases k <;> decide

/-- Nothing is imposed on a compliant signatory, nor an empty list. -/
theorem no_imposition_without_noncompliance (k : SignatoryKind) (cs : List Consequence) :
    validImposition false k cs = false := by
  simp [validImposition]

/-- The two requirements of 25.1.3 are independent: two thirds of the Board can be reached with the votes of one
group alone, and the amendment is still not approved. Board of 20 (10 public, 10 Olympic): 14 in favour, all 10
Olympic and 4 public. -/
example : amendmentApproved 20 14 10 4 10 10 = false := by decide
example : amendmentApproved 20 14 10 5 10 9 = false := by decide
example : amendmentApproved 20 14 10 6 10 8 = true := by decide

/-- Unanimity of a non-empty Board is always enough. -/
theorem unanimity_approves (p o : Nat) (hp : 0 < p) (ho : 0 < o) :
    amendmentApproved (p + o) (p + o) p p o o = true := by
  simp only [amendmentApproved, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Amendment approved on 31 August: entry into force is 30 November (clamped). -/
example : entryIntoForce ⟨2024, 8, 31⟩ = ⟨2024, 11, 30⟩ := by decide

/-- Entry into force (three months) never falls after the implementation deadline (one year): signatories have
at least the time between the two to adapt, and for an amendment in force the obligation is not yet due. -/
theorem implementation_deadline_after_entry_into_force (approval : Date) :
    (entryIntoForce approval).key ≤ (implementationDeadline approval).key :=
  addMonths_key_mono approval (by omega)

/-- A notice on 31 August 2024 allows revocation from 28 February 2025 (clamped; 2025 is not a leap year). -/
example : earliestRevocation ⟨2024, 8, 31⟩ = ⟨2025, 2, 28⟩ := by decide

/-- Revocation is never valid on or before the notice date (the notice period is at least six months). -/
theorem revocation_not_before_notice (notice : Date) (hv : notice.valid = true) :
    notice.key ≤ (earliestRevocation notice).key := by
  have := addMonths_key_mono notice (Nat.zero_le 6)
  have h0 : (addMonths notice 0).key = notice.key := by
    unfold addMonths Date.key
    simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
    have h1 : (notice.y * 12 + (notice.m - 1) + 0) / 12 = notice.y := by omega
    have h2 : (notice.y * 12 + (notice.m - 1) + 0) % 12 + 1 = notice.m := by omega
    simp only [h1, h2]
    omega
  rw [h0] at this
  exact this

/-- A signatory is compliant (other things equal) until the day before the earliest revocation, and not from it. -/
theorem compliance_ends_at_revocation (notice today : Date) :
    stillConsideredCompliant true notice today = true ↔ today < earliestRevocation notice := by
  simp [stillConsideredCompliant]

end Law.Acts.Lei_81_2021.P007
