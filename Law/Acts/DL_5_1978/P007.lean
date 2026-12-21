import Law.Common

/-!
# DL 5/1978 — Statutes of the Academia das Ciências de Lisboa, batch 007

## Articles formalized ([corpo])
27 (election of effective members: > 5 years as correspondent, merit), 32 (passage to supernumerary after
> 2 consecutive years of unjustified non-compliance), 33 (two-year confirmation of elections; unjustified absence
from half the convocations voids the election), 41 (foreign correspondents: equal rights only in Portugal, not
counted for quorum), 50 (plenário da Academia: annual ordinary session, extraordinary session, quorum 1/5),
52 (plenário de efetivos: extraordinary-session triggers, quorum 1/5), 56 (president / vice-president: 2-year term,
≥ 2 years as effective member, no immediate re-election, common start and end), 66 (secretary-general and deputy:
3-year terms, re-election unlimited), 75 (five-year window to fill sections 8 and 9), 76 n.º 1 (ten-year revision
deadline; n.º 2 is a bare authorisation and is noted only).

## Modelling choices and readings
* Periods in years are calendar anniversaries (`addYears`; a 29 February start is not normalised).
* "mais de cinco anos" (art. 27) and "superior a dois anos" (art. 32) are strict; "há, pelo menos, dois anos"
  (art. 56) is inclusive.
* Art. 33 n.º 2 "ausência injustificada em metade das sessões e reuniões": read as *at least* half
  (`2 * absences ≥ convocations`) of the sessions and committee meetings the member was convened to, counted
  together, and only when there was at least one convocation.
* Art. 33: n.º 1 confirms an election by regular participation *or* collaboration in activities; n.º 2 voids it
  on half unjustified absences. A member who collaborates but is absent half the time satisfies both
  (`art33_confirm_and_void_overlap`); we let n.º 2 prevail as the specific rule (`art33_status`). A member never
  convened and not collaborating is neither confirmed nor voided (`art33_gap`): the text leaves this open.
  Both are noted, not findings (the Regulamento da Academia is to settle the procedure).
* Art. 41: foreign correspondents present are subtracted from the quorum count. Whether they count in the
  denominator "número de sócios" (arts. 50 n.º 2, 52 n.º 2) is not said; the denominator is an input.
* Art. 52 n.º 1 b): "maioria dos seus membros" = strictly more than half of the board's members.
* Art. 56 n.º 2 "nessa qualidade": the bar is office-specific, so an outgoing president may be elected
  vice-president next and vice versa (`art56_swap_allowed`). Noted as a reading.
* Arts. 75 and 76: "entrada em vigor dos presentes Estatutos" is a parameter: the DB shows the 2022 version
  (sections 8 and 9 appear in art. 10 as amended), but the text does not say whether the 1978 or the amended
  statutes are meant. Under the 1978 date both deadlines are long spent.

## Findings
* Art. 52 n.º 2: depends on the reading. The plenário de efetivos, made up only of the sócios
  efetivos (art. 47 § único), needs the presence of «um quinto do número de sócios», the same words
  as art. 50 n.º 2 for the general plenary.
  - «sócios» means all the members: the quorum can exceed the number of effective members, so the
    body cannot meet even with every effective member present (`art52_quorum_unreachable`). In
    general it is unreachable exactly when non-effective members exceed four times the effective
    ones (`art52_unreachable_iff`).
  - «sócios» means only the effective members, who make up this plenary: the quorum is always
    reachable (`art52_efetivos_reading_reachable`). No defect.

## Left out
Art. 76 n.º 2 (authorisation to apply experimental rules: no decidable condition). The procedures referred to the
Regulamento da Academia (arts. 32, 33 n.º 2) are outside the DB text of this batch.
-/

namespace Law.Acts.DL_5_1978.P007

open Law

/-- Calendar anniversary `n` years after `t` (no normalisation of 29 February). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Art. 27 — eligibility for effective member -/

/-- Source: DL 5/1978 [corpo] art. 27 (vigor 2022-01-20). A correspondent may be elected effective member only
with more than five years in that category, on scientific merit and work done as academician (judgment input). -/
def art27_eligible (isCorrespondent : Bool) (correspondentSince electionDate : Date)
    (meritAndWork : Bool) : Bool :=
  isCorrespondent && decide (addYears correspondentSince 5 < electionDate) && meritAndWork

/-- Exactly five years in the category is not enough ("mais de cinco anos"). -/
theorem art27_exact_five_not_enough (s : Date) (c m : Bool) :
    art27_eligible c s (addYears s 5) m = false := by
  have h : ¬ (addYears s 5 < addYears s 5) := Nat.lt_irrefl _
  simp [art27_eligible, h]

/-! ## Art. 32 — passage to supernumerary -/

/-- Source: DL 5/1978 [corpo] art. 32 (vigor 2022-01-20). An effective or correspondent member who, for more than
two consecutive years, fails without justification to perform the academician's duties becomes supernumerary.
`breachStart` is the start of the current uninterrupted unjustified breach (none if `breaching = false`). -/
def art32_becomesSupernumerary (isEfetivoOrCorrespondent breaching justified : Bool)
    (breachStart today : Date) : Bool :=
  isEfetivoOrCorrespondent && breaching && !justified && decide (addYears breachStart 2 < today)

/-- A justification always blocks the passage. -/
theorem art32_justified_blocks (c b : Bool) (s t : Date) :
    art32_becomesSupernumerary c b true s t = false := by
  simp [art32_becomesSupernumerary]

/-! ## Art. 33 — confirmation or nullity of elections -/

/-- Record of the two years following an election (art. 33). -/
structure Art33Record where
  /-- sessions and academic-committee meetings the member was convened to, in the two years -/
  convocations : Nat
  /-- unjustified absences among them -/
  unjustifiedAbsences : Nat
  /-- collaboration in Academy activities (art. 33 n.º 1, alternative ground) -/
  collaborated : Bool

/-- Source: DL 5/1978 [corpo] art. 33 n.º 2 (vigor 2022-01-20). Unjustified absence from (at least) half of the
sessions and committee meetings convened is non-regular participation and voids the election. -/
def art33_void (r : Art33Record) : Bool :=
  decide (0 < r.convocations) && decide (r.convocations ≤ 2 * r.unjustifiedAbsences)

/-- Source: DL 5/1978 [corpo] art. 33 n.º 1 (vigor 2022-01-20). The election is confirmed by regular participation
in academic acts or collaboration in Academy activities during the two years after the election. -/
def art33_confirmedByN1 (r : Art33Record) : Bool :=
  (decide (0 < r.convocations) && decide (2 * r.unjustifiedAbsences < r.convocations)) || r.collaborated

inductive Art33Status | confirmed | void | undetermined
  deriving DecidableEq, Repr

/-- Source: DL 5/1978 [corpo] art. 33 (vigor 2022-01-20). Combined status after the two-year window; the voiding
rule of n.º 2 is applied first (specific rule). -/
def art33_status (r : Art33Record) : Art33Status :=
  if art33_void r then .void
  else if art33_confirmedByN1 r then .confirmed
  else .undetermined

/-- Source: DL 5/1978 [corpo] art. 33 n.º 1 (vigor 2022-01-20). End of the two-year confirmation window. -/
def art33_windowEnd (electionDate : Date) : Date := addYears electionDate 2

/-- n.º 1 and n.º 2 both apply to a collaborating member absent from half of the convocations. -/
theorem art33_confirm_and_void_overlap :
    ∃ r : Art33Record, art33_void r = true ∧ art33_confirmedByN1 r = true :=
  ⟨⟨2, 1, true⟩, by decide, by decide⟩

/-- A member never convened who did not collaborate is neither confirmed nor voided. -/
theorem art33_gap : art33_status ⟨0, 0, false⟩ = .undetermined := by decide

/-- Without collaboration, being convened at least once, the status is never undetermined. -/
theorem art33_no_gap_when_convened (n a : Nat) (h : 0 < n) :
    art33_status ⟨n, a, false⟩ ≠ .undetermined := by
  unfold art33_status art33_void art33_confirmedByN1
  by_cases h2 : n ≤ 2 * a
  · simp [h, h2]
  · have : 2 * a < n := by omega
    simp [h, h2, this]

/-! ## Arts. 41, 50, 52 — sessions and quorum -/

/-- Source: DL 5/1978 [corpo] art. 41 (vigor 2022-01-20). Foreign correspondents have the rights of correspondents
only while in Portuguese territory. -/
def art41_hasCorrespondentRights (inPortugueseTerritory : Bool) : Bool := inPortugueseTerritory

/-- Source: DL 5/1978 [corpo] art. 41 (vigor 2022-01-20). Members present who count for quorum: foreign
correspondents present are not counted. -/
def art41_countedPresent (present foreignPresent : Nat) : Nat := present - foreignPresent

/-- Source: DL 5/1978 [corpo] art. 50 n.º 2 (vigor 2022-01-20). The plenário da Academia may sit only with at
least one fifth of the number of members present (foreign correspondents not counted, art. 41). -/
def art50_quorum (totalMembers present foreignPresent : Nat) : Bool :=
  decide (totalMembers ≤ 5 * art41_countedPresent present foreignPresent)

/-- Source: DL 5/1978 [corpo] art. 50 n.º 1 (vigor 2022-01-20). Extraordinary session of the plenário da Academia:
when the president so determines after hearing the plenário de efetivos. -/
def art50_extraordinary (presidentDetermines heardEfetivos : Bool) : Bool :=
  presidentDetermines && heardEfetivos

/-- Source: DL 5/1978 [corpo] art. 50 n.º 1 (vigor 2022-01-20). Competences of the annual ordinary session:
art. 48 a), b), c) (letters as indices 0, 1, 2). -/
def art50_ordinaryAgenda : List Nat := [0, 1, 2]

/-- Foreign correspondents can never make up a quorum on their own. -/
theorem art41_foreign_alone_no_quorum (total k : Nat) (h : 0 < total) :
    art50_quorum total k k = false := by
  simp [art50_quorum, art41_countedPresent]; omega

/-- Source: DL 5/1978 [corpo] art. 52 n.º 1 (vigor 2022-01-20). Extraordinary session of the plenário de efetivos:
a) president's initiative; b) requested by a majority of the administrative board; c) requested by at least 10
effective members. -/
def art52_extraordinary (presidentInitiative : Bool) (boardMembers boardRequesting : Nat)
    (efetivosRequesting : Nat) : Bool :=
  presidentInitiative || decide (boardMembers < 2 * boardRequesting) || decide (10 ≤ efetivosRequesting)

/-- Source: DL 5/1978 [corpo] art. 52 n.º 2 (vigor 2022-01-20). Quorum of the plenário de efetivos, literal
reading: one fifth of the number of members ("número de sócios") present. -/
def art52_quorum (totalMembers presentEfetivos : Nat) : Bool :=
  decide (totalMembers ≤ 5 * presentEfetivos)

/-- Source: DL 5/1978 [corpo] art. 52 n.º 2 (vigor 2022-01-20). Alternative reading: one fifth of the effective
members. -/
def art52_quorumEfetivosReading (efetivos presentEfetivos : Nat) : Bool :=
  decide (efetivos ≤ 5 * presentEfetivos)

/-- Finding that depends on the reading: if «sócios» in art. 52 n.º 2 means all the members, with 7
effective and 14 correspondent members and 15 others (eméritos, foreign correspondents), even all 7
effective members present do not reach the quorum. If it means only the effective members, there is
no defect (`art52_efetivos_reading_reachable`). -/
theorem art52_quorum_unreachable : art52_quorum (7 + 14 + 15) 7 = false := by decide

/-- The same finding, with the same reading: the plenário de efetivos cannot meet even at full
attendance exactly when the other members outnumber the effective members more than four to one. -/
theorem art52_unreachable_iff (efetivos others : Nat) :
    (∀ p, p ≤ efetivos → art52_quorum (efetivos + others) p = false) ↔ 4 * efetivos < others := by
  constructor
  · intro h
    have := h efetivos (Nat.le_refl _)
    simp [art52_quorum] at this; omega
  · intro h p hp
    simp [art52_quorum]; omega

/-- Under the "effective members" reading, full attendance always suffices. -/
theorem art52_efetivos_reading_reachable (e : Nat) : art52_quorumEfetivosReading e e = true := by
  simp [art52_quorumEfetivosReading]; omega

/-- Ten effective members can force an extraordinary session regardless of the president and the board. -/
theorem art52_ten_suffice (b r : Nat) : art52_extraordinary false b r 10 = true := by
  simp [art52_extraordinary]

/-- Half of the board is not a majority. -/
theorem art52_half_board_insufficient (k : Nat) : art52_extraordinary false (2 * k) k 0 = false := by
  simp [art52_extraordinary]

/-! ## Art. 56 — president and vice-president -/

inductive Office | president | vicePresident
  deriving DecidableEq, Repr

/-- Source: DL 5/1978 [corpo] art. 56 n.º 1 (vigor 2022-01-20). Mandate length of president and vice-president, in
years. -/
def art56_termYears : Nat := 2

/-- Source: DL 5/1978 [corpo] art. 56 n.º 1-2 (vigor 2022-01-20). Eligibility for `office`: an effective
academician for at least two years, and not the outgoing holder of that same office (no immediate re-election). -/
def art56_eligible (office : Office) (isEfetivo : Bool) (efetivoSince electionDate : Date)
    (outgoingOffice : Option Office) : Bool :=
  isEfetivo && decide (addYears efetivoSince 2 ≤ electionDate) && outgoingOffice != some office

/-- Source: DL 5/1978 [corpo] art. 56 n.º 1, 3 (vigor 2022-01-20). End of the common mandate of president and
vice-president (both start and end on the same date). -/
def art56_mandateEnd (start : Date) : Date := addYears start art56_termYears

/-- An outgoing president is never eligible for the next presidential mandate. -/
theorem art56_no_immediate_reelection (s t : Date) (e : Bool) :
    art56_eligible .president e s t (some .president) = false := by
  simp [art56_eligible]

/-- Reading "nessa qualidade": outgoing president and vice-president may swap offices. -/
theorem art56_swap_allowed (s t : Date) (h : addYears s 2 ≤ t) :
    art56_eligible .vicePresident true s t (some .president) = true ∧
    art56_eligible .president true s t (some .vicePresident) = true := by
  simp [art56_eligible, h]

/-! ## Art. 66 — secretary-general -/

/-- Source: DL 5/1978 [corpo] art. 66 (vigor 1900-01-01). Secretary-general and deputy: elected by secret ballot in
the plenário de efetivos for three years, re-eligible any number of times; eligibility for re-election does not
depend on prior mandates. -/
def art66_termYears : Nat := 3

/-- Source: DL 5/1978 [corpo] art. 66 (vigor 1900-01-01). Validity of an election of the secretary-general or
deputy: by the plenário de efetivos and by secret ballot (no limit on previous mandates). -/
def art66_validElection (byPlenarioEfetivos secretBallot : Bool) (_previousMandates : Nat) : Bool :=
  byPlenarioEfetivos && secretBallot

/-- Source: DL 5/1978 [corpo] art. 66 (vigor 1900-01-01). End of a mandate starting at `start`. -/
def art66_mandateEnd (start : Date) : Date := addYears start art66_termYears

/-- Contrast with art. 56: re-election is never barred by the number of previous mandates. -/
theorem art66_unlimited_reelection (n : Nat) : art66_validElection true true n = true := rfl

/-! ## Arts. 75, 76 — transitional and final -/

/-- Source: DL 5/1978 [corpo] art. 75 (vigor 2022-01-20). Sections 8 and 9 of each class are filled within five
years of the entry into force of the Statutes (parameter); transfers from other sections need consent and keep
acquired rights. -/
def art75_deadline (statutesInForce : Date) : Date := addYears statutesInForce 5

/-- Source: DL 5/1978 [corpo] art. 75 (vigor 2022-01-20). A transfer into section 8 or 9 for the initial filling is
admissible only with the academician's consent and within the five-year window. -/
def art75_transferAdmissible (statutesInForce transferDate : Date) (consent : Bool) : Bool :=
  consent && decide (transferDate ≤ art75_deadline statutesInForce)

/-- Source: DL 5/1978 [corpo] art. 76 n.º 1 (vigor 2022-01-20). The Statutes must be revised within 10 years of
their entry into force (parameter). -/
def art76_revisionDeadline (statutesInForce : Date) : Date := addYears statutesInForce 10

/-- Source: DL 5/1978 [corpo] art. 76 n.º 1 (vigor 2022-01-20). Whether the revision duty is overdue at `today`
(not revised and deadline passed). -/
def art76_overdue (statutesInForce today : Date) (revised : Bool) : Bool :=
  !revised && decide (art76_revisionDeadline statutesInForce < today)

/-- No transfer without consent. -/
theorem art75_consent_needed (s t : Date) : art75_transferAdmissible s t false = false := by
  simp [art75_transferAdmissible]

end Law.Acts.DL_5_1978.P007
